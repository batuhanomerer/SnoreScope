package tr.horla

import android.annotation.SuppressLint
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import kotlin.math.log10
import kotlin.math.sqrt

class AudioRecorder : AutoCloseable {
    private var source: AudioRecord? = null
    private val samples = ShortArray(1600)
    val pcm = ByteArray(3200)

    // The activity checks permission before recording.
    @SuppressLint("MissingPermission")
    fun open() {
        val channel = AudioFormat.CHANNEL_IN_MONO
        val encoding = AudioFormat.ENCODING_PCM_16BIT
        val min = AudioRecord.getMinBufferSize(16000, channel, encoding)
        check(min > 0)
        val rec = AudioRecord(MediaRecorder.AudioSource.MIC, 16000, channel, encoding, maxOf(min * 2, 12800))
        source = rec
        check(rec.state == AudioRecord.STATE_INITIALIZED)
        rec.startRecording()
        check(rec.recordingState == AudioRecord.RECORDSTATE_RECORDING)
    }

    // Each packet holds 100 ms of signed little-endian PCM.
    fun capture(): Int {
        var count = 0
        while (count < samples.size) {
            val n = source!!.read(samples, count, samples.size - count)
            check(n > 0)
            count += n
        }
        var sum = 0.0
        for (i in samples.indices) {
            val v = samples[i].toInt()
            pcm[2*i] = v.toByte()
            pcm[2*i+1] = (v shr 8).toByte()
            sum += v.toDouble()*v
        }
        val rms = sqrt(sum/samples.size)/32768.0
        return (20*log10(maxOf(rms, 1e-5))).toInt()
    }

    override fun close() {
        source?.let { runCatching { it.stop() }; it.release() }
        source = null
    }
}
