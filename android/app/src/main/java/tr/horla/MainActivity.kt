package tr.horla

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Bundle
import android.view.View
import android.view.WindowManager
import android.view.inputmethod.InputMethodManager
import android.widget.*

class MainActivity : Activity() {
    private lateinit var ip: EditText
    private lateinit var port: EditText
    private lateinit var connect: Button
    private lateinit var toggle: Button
    private lateinit var mute: Button
    private lateinit var status: TextView
    private lateinit var detail: TextView
    private lateinit var level: TextView
    private lateinit var meter: ProgressBar
    private lateinit var alarm: AlarmManagerHelper
    private var connection: SocketClient? = null
    private var online = false
    private var listening = false
    private var ringing = false
    private var cooling = false
    private val blue = "#8CD7FF"
    private val grey = "#C2CCDC"

    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        setContentView(R.layout.activity_main)
        if (android.os.Build.VERSION.SDK_INT >= 30) window.setDecorFitsSystemWindows(false)
        findViewById<ScrollView>(R.id.page).setOnApplyWindowInsetsListener { v, insets ->
            @Suppress("DEPRECATION")
            if (android.os.Build.VERSION.SDK_INT >= 30) v.setPadding(insets.systemWindowInsetLeft,insets.systemWindowInsetTop,
                insets.systemWindowInsetRight,insets.systemWindowInsetBottom)
            insets
        }
        alarm=AlarmManagerHelper(this)
        ip=findViewById(R.id.ip); port=findViewById(R.id.port)
        connect=findViewById(R.id.connect); toggle=findViewById(R.id.toggle)
        mute=findViewById(R.id.mute); status=findViewById(R.id.status)
        detail=findViewById(R.id.detail); level=findViewById(R.id.level); meter=findViewById(R.id.meter)
        ip.setText(getPreferences(0).getString("host",""))
        port.setText(getPreferences(0).getString("port","5050"))
        connect.setOnClickListener { if (connection==null) openConnection() else disconnect() }
        toggle.setOnClickListener {
            if (listening) stopListening()
            else if (checkSelfPermission(Manifest.permission.RECORD_AUDIO)==PackageManager.PERMISSION_GRANTED) begin()
            else requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO),10)
        }
        mute.setOnClickListener {
            alarm.stop()
            ringing=false; cooling=true
            connection?.mute()
            show("Alarm silenced","Listening resumes in 4 seconds.",blue)
        }
        disconnect()
    }

    private fun show(title: String, note: String, color: String) {
        status.text=title
        status.setTextColor(Color.parseColor(color))
        detail.text=note
        mute.visibility=if(ringing) View.VISIBLE else View.GONE
        ip.isEnabled=connection==null
        port.isEnabled=connection==null
        connect.text=if(connection==null) "Connect" else if(online) "Disconnect" else "Cancel"
        toggle.isEnabled=online || listening
        toggle.alpha=if(toggle.isEnabled) 1f else 0.4f
        toggle.text=if(listening) "Stop listening" else "Start listening"
        if (!online || !listening || ringing || cooling) {
            meter.progress=0
            level.setText(R.string.mic_off)
        }
    }

    private fun openConnection() {
        val host=ip.text.toString().trim()
        val pieces=host.split('.')
        if(pieces.size!=4 || pieces.any { (it.toIntOrNull() ?: -1) !in 0..255 }) {
            ip.error="Enter a valid IPv4 address"; return
        }
        val number=port.text.toString().toIntOrNull() ?: 0
        if (number !in 1..65535) { port.error="Enter a port from 1 to 65535"; return }
        getPreferences(0).edit().putString("host",host).putString("port",number.toString()).apply()
        getSystemService(InputMethodManager::class.java)?.hideSoftInputFromWindow(ip.windowToken,0)
        lateinit var link: SocketClient
        link=SocketClient(host,number) { kind,value ->
            runOnUiThread { if(connection===link) receive(kind,value) }
        }
        connection=link
        show("Connecting","Waiting for MATLAB…",grey)
        link.connect()
    }

    private fun receive(kind: String, value: Int) {
        when(kind) {
            "offline" -> {
                online=false
                if(!ringing) show("Connection lost","Check the IP address and port. Retrying…",grey)
            }
            "online" -> {
                online=true
                if(!ringing) show("Connected to MATLAB",if(listening) "Resuming…" else "Ready to listen.",blue)
            }
            "micError" -> {
                stopListening()
                show("Microphone unavailable","Check permissions and close other apps using the microphone.",grey)
            }
            "listening" -> if(listening && !ringing) {
                cooling=false
                show("Listening","Waiting for the first audio window…",blue)
            }
            "level" -> if(listening && !ringing && !cooling) {
                meter.progress=(70+value).coerceIn(0,70)
                level.text=getString(R.string.mic_level,value)
            }
            "score" -> if(listening && !ringing && !cooling) {
                show("No snoring detected","Listening   •   Score $value / 100","#70DEBE")
            }
            "alarm" -> if(listening && !ringing && !cooling) {
                ringing=true
                val ok=alarm.start()
                show("Snoring detected",if(ok) "Alarm active   •   Score $value / 100" else "Could not play the alarm.","#FF9199")
                findViewById<ScrollView>(R.id.page).smoothScrollTo(0,0)
            }
        }
    }
    private fun begin() {
        if(!online || listening) return
        listening=true
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        show("Listening","Starting microphone…",blue)
        connection?.listen()
    }
    private fun stopListening() {
        connection?.stop()
        alarm.stop()
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        listening=false; ringing=false; cooling=false
        if(online) show("Connected to MATLAB","Listening stopped.",blue)
        else show("Disconnected","Start the MATLAB server on your computer.",grey)
    }
    private fun disconnect() {
        connection?.close()
        connection=null; online=false
        stopListening()
    }
    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code,permissions,results)
        if(code==10 && results.firstOrNull()==PackageManager.PERMISSION_GRANTED) begin()
        else show("Microphone permission required","Allow microphone access in Settings.",grey)
    }
    override fun onStop() {
        // Stop streaming when the activity leaves the foreground.
        disconnect()
        super.onStop()
    }
}
