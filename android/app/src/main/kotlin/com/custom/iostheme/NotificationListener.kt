package com.custom.iostheme

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

class NotificationListener : NotificationListenerService() {
    companion object {
        val activeNotificationsList = mutableListOf>()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        sbn ?: return
        val extras = sbn.notification.extras
        val title = extras.getString("android.title") ?: ""
        val text = extras.getCharSequence("android.text")?.toString() ?: ""
        val pkg = sbn.packageName ?: ""

        if (title.isNotEmpty() || text.isNotEmpty()) {
            activeNotificationsList.add(
                0,
                mapOf(
                    "package" to pkg,
                    "title" to title,
                    "text" to text
                )
            )
            if (activeNotificationsList.size > 25) {
                activeNotificationsList.removeAt(activeNotificationsList.size - 1)
            }
        }
    }
}
