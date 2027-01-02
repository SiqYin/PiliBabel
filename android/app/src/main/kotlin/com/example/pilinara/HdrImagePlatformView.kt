package com.example.pilinara

import android.content.Context
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.ImageView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.io.File
import java.util.concurrent.Executors

class HdrImageViewFactory(
    private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        @Suppress("UNCHECKED_CAST")
        val creationParams = args as? Map<String, Any?>
        return HdrImagePlatformView(context, viewId, messenger, creationParams)
    }
}

private class HdrImagePlatformView(
    context: Context,
    viewId: Int,
    messenger: BinaryMessenger,
    creationParams: Map<String, Any?>?,
) : PlatformView, MethodChannel.MethodCallHandler {
    private val imageView = ImageView(context).apply {
        scaleType = ImageView.ScaleType.FIT_CENTER
        adjustViewBounds = true
    }
    private val channel = MethodChannel(messenger, "pilibabel/hdr_image_view_$viewId")
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private var filePath: String = creationParams?.get("filePath") as? String ?: ""
    private var hdrEnabled: Boolean = creationParams?.get("hdrEnabled") as? Boolean ?: true
    private var currentBitmap: Bitmap? = null
    @Volatile
    private var disposed = false

    init {
        channel.setMethodCallHandler(this)
        decodeAndDisplay()
    }

    override fun getView(): View = imageView

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setHdrEnabled" -> {
                val enabled = call.argument<Boolean>("enabled") ?: true
                if (enabled != hdrEnabled) {
                    hdrEnabled = enabled
                    decodeAndDisplay()
                }
                result.success(true)
            }

            "setFilePath" -> {
                val newPath = call.argument<String>("filePath") ?: ""
                if (newPath != filePath) {
                    filePath = newPath
                    decodeAndDisplay()
                }
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    private fun decodeAndDisplay() {
        val path = filePath
        val wantHdr = hdrEnabled
        if (path.isEmpty()) return
        executor.execute {
            if (disposed) return@execute
            try {
                val file = File(path)
                if (!file.exists()) return@execute
                val decoded = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    val source = ImageDecoder.createSource(file)
                    ImageDecoder.decodeBitmap(source) { decoder, _, _ ->
                        if (wantHdr && Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                            decoder.allocator = ImageDecoder.ALLOCATOR_HARDWARE
                        } else {
                            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                            decoder.isMutableRequired = false
                        }
                    }
                } else {
                    android.graphics.BitmapFactory.decodeFile(path)
                }
                val finalBitmap = if (
                    !wantHdr &&
                    decoded != null &&
                    Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE &&
                    decoded.hasGainmap()
                ) {
                    // Android 14+ copy() 默认保留 gainmap，必须显式置空才能还原 SDR 基图亮度。
                    val copy = decoded.copy(Bitmap.Config.ARGB_8888, true)
                    copy.gainmap = null
                    decoded.recycle()
                    copy
                } else {
                    decoded
                }
                if (finalBitmap == null || disposed) {
                    finalBitmap?.recycle()
                    return@execute
                }
                mainHandler.post {
                    if (disposed) {
                        finalBitmap.recycle()
                        return@post
                    }
                    val previous = currentBitmap
                    currentBitmap = finalBitmap
                    imageView.setImageBitmap(finalBitmap)
                    if (previous != null && previous !== finalBitmap && !previous.isRecycled) {
                        previous.recycle()
                    }
                }
            } catch (_: Throwable) {
                // 解码失败时保持静默，由上层 Flutter 回退显示普通图片。
            }
        }
    }

    override fun dispose() {
        disposed = true
        channel.setMethodCallHandler(null)
        executor.shutdownNow()
        val prev = currentBitmap
        currentBitmap = null
        imageView.setImageDrawable(null)
        if (prev != null && !prev.isRecycled) {
            prev.recycle()
        }
    }
}
