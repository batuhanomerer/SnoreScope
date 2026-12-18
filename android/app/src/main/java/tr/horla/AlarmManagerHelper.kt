package tr.horla

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.VibrationEffect
import android.os.Vibrator

class AlarmManagerHelper(private val context: Context) {
    private var player: MediaPlayer? = null
    private val vibrator = context.getSystemService(Vibrator::class.java)
    fun start(): Boolean {
        stop()
        // Respect the alarm volume set on the phone.
        val ok = runCatching {
            val p = MediaPlayer()
            player = p
            p.setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
            context.resources.openRawResourceFd(R.raw.alarm).use {
                p.setDataSource(it.fileDescriptor,it.startOffset,it.length)
            }
            p.isLooping = true
            p.prepare()
            p.start()
        }.isSuccess
        runCatching { vibrator?.vibrate(VibrationEffect.createWaveform(longArrayOf(0,420,260,420,900),0)) }
        return ok
    }

    fun stop() {
        player?.release()
        player = null
        vibrator?.cancel()
    }
}
