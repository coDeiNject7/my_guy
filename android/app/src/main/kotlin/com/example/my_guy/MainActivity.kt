package com.example.my_guy

import android.Manifest
import android.app.AlertDialog
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "app.permissions"
    private val REQ_RECORD_AUDIO = 2001
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestMicPermission" -> {
                    requestMicPermission(result)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun requestMicPermission(result: MethodChannel.Result) {
        val context = this
        val granted = ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            result.success(true)
            return
        }
        // Show an in-app dialog explaining why
        val builder = AlertDialog.Builder(context)
            .setTitle("Microphone Access")
            .setMessage("We need microphone access to enable voice input. Do you want to allow it?")
            .setCancelable(true)
            .setNegativeButton("Not now") { dialog, _ ->
                dialog.dismiss()
                result.success(false)
            }
            .setPositiveButton("Allow") { dialog, _ ->
                dialog.dismiss()
                pendingResult = result
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.RECORD_AUDIO),
                    REQ_RECORD_AUDIO
                )
            }
        val dialog = builder.create()
        if (!isFinishing) {
            dialog.show()
        } else {
            result.success(false)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_RECORD_AUDIO) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingResult?.success(granted)
            pendingResult = null
        }
    }
}
