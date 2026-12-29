package com.example.pilinara

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle

/**
 * 零白名单双层实时活动通知桥接（Layer B）：
 * - Android 16+（API 36+）：使用官方标准 Notification.ProgressStyle +
 *   POST_PROMOTED_NOTIFICATIONS 请求系统提升为实时更新（Live Updates）胶囊，
 *   原生覆盖 Pixel、Samsung One UI 8+ 及支持 Android 16 Live Updates 的 OEM 系统；
 * - Android 7.0–15（API 24–35）：自动无损回退为标准常驻进度通知。
 *
 * 注意：绝不调用 setColorized(true) 或自定义 RemoteViews，符合 Android 16 提升规范。
 */
object LiveUpdateHelper {
    private const val CHANNEL_ID = "com.example.pilibabel.live_updates"
    private const val CHANNEL_NAME = "Live Progress"
    private const val ID_DOWNLOAD = 41001
    private const val ID_SUBTITLE = 41002
    private const val API_LEVEL_ANDROID_16 = 36

    private fun idFor(taskKey: String): Int = when (taskKey) {
        "download" -> ID_DOWNLOAD
        "subtitle" -> ID_SUBTITLE
        else -> 41000 + (taskKey.hashCode() and 0x0FFF)
    }

    private fun notificationManager(context: Context): NotificationManager? =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager

    private fun ensureChannel(nm: NotificationManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                // Android 16 Live Updates 要求通道重要性不得为 IMPORTANCE_MIN
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply {
                setSound(null, null)
                enableVibration(false)
                setShowBadge(false)
            }
            nm.createNotificationChannel(channel)
        }
    }

    private fun canPost(context: Context, nm: NotificationManager): Boolean {
        if (!nm.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = context.checkSelfPermission(
                android.Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) return false
        }
        return true
    }

    fun getCapabilities(context: Context): Map<String, Any> {
        val nm = notificationManager(context)
        val sdkInt = Build.VERSION.SDK_INT
        val supportsLiveUpdates = sdkInt >= API_LEVEL_ANDROID_16
        val canPostPromoted = if (supportsLiveUpdates && nm != null) {
            try {
                nm.canPostPromotedNotifications()
            } catch (_: Throwable) {
                false
            }
        } else {
            false
        }
        val notificationsEnabled = try {
            nm?.areNotificationsEnabled() ?: false
        } catch (_: Throwable) {
            false
        }
        return mapOf(
            "sdkInt" to sdkInt,
            "supportsLiveUpdates" to supportsLiveUpdates,
            "canPostPromoted" to canPostPromoted,
            "notificationsEnabled" to notificationsEnabled,
        )
    }

    private fun createLaunchPendingIntent(
        context: Context,
        requestCode: Int,
    ): PendingIntent? {
        return try {
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
        } catch (_: Throwable) {
            null
        }
    }

    private fun createBuilder(context: Context): Notification.Builder {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
    }

    fun updateProgress(
        context: Context,
        taskKey: String,
        title: String,
        subtitle: String,
        shortText: String,
        progress: Int,
        indeterminate: Boolean,
        accentColor: Int,
    ) {
        try {
            val nm = notificationManager(context) ?: return
            if (!canPost(context, nm)) return
            ensureChannel(nm)

            val id = idFor(taskKey)
            val clamped = progress.coerceIn(0, 100)
            val safeTitle = title.ifBlank { "PiliBabel" }
            val safeShort = shortText.take(12)
            val launchPi = createLaunchPendingIntent(context, id)

            val builder = createBuilder(context)
                .setSmallIcon(R.drawable.ic_notification_icon)
                .setContentTitle(safeTitle)
                .setContentText(subtitle)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setColor(accentColor)
                .setCategory(Notification.CATEGORY_PROGRESS)

            if (launchPi != null) {
                builder.setContentIntent(launchPi)
            }

            if (Build.VERSION.SDK_INT >= API_LEVEL_ANDROID_16) {
                val progressStyle = Notification.ProgressStyle()
                    .setStyledByProgress(true)
                    .setProgress(clamped)
                    .addProgressSegment(
                        Notification.ProgressStyle.Segment(100).setColor(accentColor),
                    )
                builder.setStyle(progressStyle)
                if (safeShort.isNotEmpty()) {
                    builder.setShortCriticalText(safeShort)
                }
                builder.addExtras(
                    Bundle().apply {
                        putBoolean(Notification.EXTRA_REQUEST_PROMOTED_ONGOING, true)
                    },
                )
            } else {
                builder.setProgress(100, clamped, indeterminate)
                if (safeShort.isNotEmpty()) {
                    builder.setSubText(safeShort)
                }
            }

            nm.notify(id, builder.build())
        } catch (_: Throwable) {
            // 通知权限/OEM 系统异常绝不应影响主业务流程
        }
    }

    fun complete(
        context: Context,
        taskKey: String,
        title: String,
        subtitle: String,
        autoCancelMs: Long,
    ) {
        try {
            val nm = notificationManager(context) ?: return
            if (!canPost(context, nm) || title.isBlank()) {
                cancel(context, taskKey)
                return
            }
            ensureChannel(nm)

            val id = idFor(taskKey)
            val launchPi = createLaunchPendingIntent(context, id)
            val builder = createBuilder(context)
                .setSmallIcon(R.drawable.ic_notification_icon)
                .setContentTitle(title)
                .setContentText(subtitle)
                .setOngoing(false)
                .setAutoCancel(true)
                .setOnlyAlertOnce(true)

            if (launchPi != null) {
                builder.setContentIntent(launchPi)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                builder.setTimeoutAfter(autoCancelMs.coerceIn(2000L, 15000L))
            }

            nm.notify(id, builder.build())
        } catch (_: Throwable) {
            // 忽略异常
        }
    }

    fun cancel(context: Context, taskKey: String) {
        try {
            notificationManager(context)?.cancel(idFor(taskKey))
        } catch (_: Throwable) {}
    }

    fun cancelAll(context: Context) {
        try {
            val nm = notificationManager(context) ?: return
            nm.cancel(ID_DOWNLOAD)
            nm.cancel(ID_SUBTITLE)
        } catch (_: Throwable) {}
    }
}
