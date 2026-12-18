package tr.horla

import java.io.DataOutputStream
import java.net.InetSocketAddress
import java.net.Socket
import android.os.SystemClock
import kotlin.concurrent.thread

class SocketClient(private val host: String, private val port: Int, private val event: (String,Int)->Unit) {
    @Volatile private var live = true
    @Volatile private var socket: Socket? = null
    @Volatile private var wanted = false
    @Volatile private var ringing = false
    @Volatile private var resumeAt = 0L
    @Volatile private var epoch = 0
    @Volatile private var deadline = Long.MAX_VALUE
    private fun now() = SystemClock.elapsedRealtime()

    fun listen() { epoch++; wanted = true }
    fun stop() { wanted = false; ringing = false; resumeAt = 0; epoch++ }
    fun mute() { resumeAt = now()+4000; ringing = false; epoch++ }
    fun close() {
        live = false
        stop()
        thread { runCatching { socket?.close() } }
    }

    fun connect() {
        // Unblock socket writes if the server stops responding.
        thread(isDaemon=true) {
            while (live) {
                if (now() > deadline) runCatching { socket?.close() }
                Thread.sleep(500)
            }
        }
        thread(isDaemon=true) {
            while (live) {
                try {
                    Socket().use { s ->
                        socket = s
                        if (!live) return@use
                        s.tcpNoDelay = true
                        s.connect(InetSocketAddress(host,port),4000)
                        s.soTimeout = 6000
                        session(s)
                    }
                } catch (_: Exception) {
                    if (live) event("offline",0)
                } finally {
                    deadline = Long.MAX_VALUE
                    socket = null
                }
                if (live) Thread.sleep(2000)
            }
        }
    }

    private fun session(s: Socket) {
        val input = s.getInputStream().bufferedReader(Charsets.US_ASCII)
        val out = DataOutputStream(s.getOutputStream())
        fun send(type: Int, id: Int=0, bytes: ByteArray?=null) {
            out.writeByte(type)
            out.writeInt(id)
            if (bytes != null) out.write(bytes)
            out.flush()
        }
        send(1)
        check(input.readLine()=="HORLA1")
        deadline = now()+8000
        event("online",0)
        var active = -1
        var lastPing = 0L
        var wasRinging = false
        AudioRecorder().use { rec ->
            while (live) {
                val id = epoch
                val canRecord = wanted && !ringing && now()>=resumeAt
                if (active >= 0 && (!canRecord || id!=active)) {
                    rec.close()
                    send(4,active)
                    active = -1
                }
                if (ringing && !wasRinging) send(5)
                if (!ringing && wasRinging) send(7)
                wasRinging = ringing
                if (canRecord && active<0) {
                    try { rec.open() } catch (_: Exception) {
                        rec.close(); stop(); event("micError",0); continue
                    }
                    active = id
                    send(2,id)
                    event("listening",0)
                }
                if (active>=0) {
                    val level = try { rec.capture() } catch (_: Exception) {
                        stop(); event("micError",0); continue
                    }
                    if (wanted && active==epoch && live) {
                        send(3,active,rec.pcm)
                        event("level",level)
                    }
                } else Thread.sleep(60)
                if (now()-lastPing>1800) {
                    send(6); lastPing=now()
                }
                while (input.ready()) {
                    val fields=(input.readLine() ?: error("EOF")).split(" ")
                    deadline=now()+8000
                    if (fields.size==3 && fields[1].toInt()==active && active==epoch && wanted) {
                        val score=fields[2].toInt()
                        when (fields[0]) {
                            "SCORE" -> event("score",score)
                            "ALARM" -> {
                                rec.close()
                                if (active!=epoch || !wanted || !live) continue
                                active=-1
                                ringing=true
                                send(5)
                                wasRinging=true
                                event("alarm",score)
                            }
                        }
                    }
                }
            }
        }
    }
}
