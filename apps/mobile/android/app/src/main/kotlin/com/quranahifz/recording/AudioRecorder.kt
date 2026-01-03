package com.quranahifz.recording

import android.content.Context
import android.media.MediaRecorder
import android.os.Build
import android.util.Log

class AudioRecorder(private val context: Context) {
    private var recorder: MediaRecorder? = null

    fun start(outputPath: String) {
        stop() // ensure previous release
        try {
            val r = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                MediaRecorder(context)
            } else {
                MediaRecorder()
            }

            // Configure basic AAC/M4A recording
            r.setAudioSource(MediaRecorder.AudioSource.MIC)
            r.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            r.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            r.setAudioSamplingRate(44100)
            r.setAudioEncodingBitRate(96000)
            r.setOutputFile(outputPath)

            r.prepare()
            r.start()
            recorder = r
            Log.i("AudioRecorder", "Recording started: $outputPath")
        } catch (e: Exception) {
            Log.e("AudioRecorder", "Failed to start recording", e)
            stop()
            throw e
        }
    }

    fun stop() {
        try {
            recorder?.stop()
        } catch (_: Exception) {
            // ignore stop errors (e.g., if not started)
        } finally {
            recorder?.release()
            recorder = null
        }
    }

    fun pause() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                recorder?.pause()
                Log.i("AudioRecorder", "Recording paused")
            } else {
                Log.w("AudioRecorder", "pause() not supported on this SDK")
            }
        } catch (e: Exception) {
            Log.e("AudioRecorder", "Failed to pause recording", e)
        }
    }

    fun resume() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                recorder?.resume()
                Log.i("AudioRecorder", "Recording resumed")
            } else {
                Log.w("AudioRecorder", "resume() not supported on this SDK")
            }
        } catch (e: Exception) {
            Log.e("AudioRecorder", "Failed to resume recording", e)
        }
    }
}
