package com.quranahifz

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import com.quranahifz.playback.PlaybackController
import com.quranahifz.recording.AudioRecorder

class AudioEnginePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var context: Context? = null
    private lateinit var playback: PlaybackController
    private lateinit var recorder: AudioRecorder
    private var eventsSink: EventChannel.EventSink? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        methodChannel = MethodChannel(binding.binaryMessenger, "com.quranahifz.audio")
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, "com.quranahifz.audio/events")
        eventChannel.setStreamHandler(this)

        playback = PlaybackController(context!!)
        recorder = AudioRecorder(context!!)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startPlayback" -> {
                val filePath = call.argument<String>("filePath") ?: run {
                    result.error("ARG_ERROR", "Missing filePath", null); return
                }
                val speed = call.argument<Double>("speed") ?: 1.0
                playback.play(filePath, speed)
                result.success(null)
            }
            "pause" -> { playback.pause(); result.success(null) }
            "resume" -> { playback.resume(); result.success(null) }
            "stop" -> { playback.stop(); result.success(null) }
            "startRecording" -> {
                val filePath = call.argument<String>("filePath") ?: run {
                    result.error("ARG_ERROR", "Missing filePath", null); return
                }
                recorder.start(filePath)
                result.success(null)
            }
            "stopRecording" -> {
                recorder.stop()
                result.success(null)
            }
            "pauseRecording" -> {
                recorder.pause()
                result.success(null)
            }
            "resumeRecording" -> {
                recorder.resume()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventsSink = events
        events?.success(mapOf("isPlaying" to false, "positionMs" to 0))
    }

    override fun onCancel(arguments: Any?) {
        eventsSink = null
    }
}
