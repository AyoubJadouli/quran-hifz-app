package com.quranahifz.playback

import android.content.Context
import android.net.Uri
import android.util.Log
import androidx.media3.common.AudioAttributes
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackParameters
import androidx.media3.exoplayer.ExoPlayer
import java.io.File

class PlaybackController(private val context: Context) {

    private var player: ExoPlayer? = null

    private fun ensurePlayer(): ExoPlayer {
        val existing = player
        if (existing != null) return existing

        val audioAttributes = AudioAttributes.Builder()
            .setContentType(androidx.media3.common.C.AUDIO_CONTENT_TYPE_MUSIC)
            .setUsage(androidx.media3.common.C.USAGE_MEDIA)
            .build()

        val p = ExoPlayer.Builder(context)
            .setAudioAttributes(audioAttributes, true /* handle audio focus */)
            .build()

        player = p
        return p
    }

    fun play(filePath: String, speed: Double) {
        try {
            val p = ensurePlayer()
            val uri = if (filePath.startsWith("content://") || filePath.startsWith("file://")) {
                Uri.parse(filePath)
            } else {
                Uri.fromFile(File(filePath))
            }
            val item = MediaItem.fromUri(uri)

            p.setMediaItem(item, /* startPositionMs = */ 0)
            p.setPlaybackParameters(PlaybackParameters(speed.toFloat()))
            p.prepare()
            p.playWhenReady = true

            Log.i("PlaybackController", "Playing: $filePath @ speed=$speed")
        } catch (e: Exception) {
            Log.e("PlaybackController", "Failed to play: $filePath", e)
        }
    }

    fun pause() {
        try {
            player?.playWhenReady = false
            Log.i("PlaybackController", "pause")
        } catch (_: Exception) { }
    }

    fun resume() {
        try {
            player?.playWhenReady = true
            Log.i("PlaybackController", "resume")
        } catch (_: Exception) { }
    }

    fun stop() {
        try {
            player?.stop()
            player?.clearMediaItems()
            Log.i("PlaybackController", "stop")
        } catch (_: Exception) { }
    }
}
