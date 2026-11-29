package com.medblocks.medblockseu

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private val cameraRequestCode = 7041
    private val reportPhotoRequestCode = 7042
    private val reportPhotoMaxBytes = 5 * 1024 * 1024
    private var pendingCameraRequest: MethodChannel.Result? = null
    private var pendingReportPhoto: MethodChannel.Result? = null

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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "medblocks/report_photo")
            .setMethodCallHandler { call, result ->
                if (call.method == "pick") {
                    openReportPhotoPicker(result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun openReportPhotoPicker(result: MethodChannel.Result) {
        if (pendingReportPhoto != null) {
            result.error("request_in_progress", "Photo selection is already in progress.", null)
            return
        }

        val picker = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "image/*"
            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/jpeg", "image/png", "image/webp"))
        }
        pendingReportPhoto = result
        try {
            startActivityForResult(picker, reportPhotoRequestCode)
        } catch (_: ActivityNotFoundException) {
            pendingReportPhoto = null
            result.error("photo_picker_unavailable", "The photo picker is unavailable.", null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != reportPhotoRequestCode) return
        val reply = pendingReportPhoto ?: return
        if (resultCode != Activity.RESULT_OK) {
            pendingReportPhoto = null
            reply.success(null)
            return
        }
        val selected = data?.data
        if (selected == null || selected.scheme != "content") {
            pendingReportPhoto = null
            reply.error("photo_read_failed", "The selected photo could not be read.", null)
            return
        }

        thread {
            val photo = runCatching { readReportPhoto(selected) }
            runOnUiThread {
                pendingReportPhoto = null
                photo.fold(onSuccess = reply::success, onFailure = { error ->
                    when (error) {
                        is ReportPhotoTooLarge ->
                            reply.error("photo_too_large", "The photo must be 5 MB or less.", null)
                        is UnsupportedReportPhoto ->
                            reply.error("photo_unsupported", "Choose a JPEG, PNG or WebP image.", null)
                        else ->
                            reply.error("photo_read_failed", "The selected photo could not be read.", null)
                    }
                })
            }
        }
    }

    private fun readReportPhoto(uri: Uri): Map<String, Any> {
        val bytes = contentResolver.openInputStream(uri)?.use { input ->
            val content = ByteArrayOutputStream()
            val chunk = ByteArray(16 * 1024)
            while (true) {
                val count = input.read(chunk)
                if (count <= 0) break
                if (content.size() + count > reportPhotoMaxBytes) throw ReportPhotoTooLarge()
                content.write(chunk, 0, count)
            }
            content.toByteArray()
        } ?: throw IOException()

        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        val extension = when (bounds.outMimeType) {
            "image/jpeg" -> "jpg"
            "image/png" -> "png"
            "image/webp" -> "webp"
            else -> throw UnsupportedReportPhoto()
        }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) throw UnsupportedReportPhoto()
        return mapOf("name" to "report-photo.$extension", "bytes" to bytes)
    }

    private class ReportPhotoTooLarge : IOException()
    private class UnsupportedReportPhoto : IOException()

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
