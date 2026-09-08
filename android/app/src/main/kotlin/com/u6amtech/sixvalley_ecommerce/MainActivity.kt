package com.medblocks.medblockseu

import android.Manifest
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val cameraRequestCode = 7041
    private var pendingCameraRequest: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "medblocks/camera_permission")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isGranted" -> result.success(hasCameraPermission())
                    "request" -> when {
                        hasCameraPermission() -> result.success(true)
                        pendingCameraRequest != null ->
                            result.error("request_in_progress", "Camera permission request is active.", null)
                        else -> {
                            pendingCameraRequest = result
                            requestPermissions(arrayOf(Manifest.permission.CAMERA), cameraRequestCode)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasCameraPermission(): Boolean =
        checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == cameraRequestCode) {
            val result = pendingCameraRequest
            pendingCameraRequest = null
            result?.success(hasCameraPermission())
        }
    }
}
