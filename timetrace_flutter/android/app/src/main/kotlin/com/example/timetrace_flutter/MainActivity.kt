
package com.example.timetrace_flutter

import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val channelName = "com.timetrace/data"

    private val activitiesUri =
        Uri.parse("content://com.example.timetrace2.provider/activities")

    private val categoriesUri =
        Uri.parse("content://com.example.timetrace2.provider/categories")

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->

            try {
                when (call.method) {
                    "getActivities" -> {
                        result.success(getActivities())
                    }

                    "getCategories" -> {
                        result.success(getCategories())
                    }

                    else -> {
                        result.notImplemented()
                    }
                }
            } catch (exception: Exception) {
                result.error(
                    "DATA_ERROR",
                    exception.message,
                    null
                )
            }
        }
    }

    private fun getActivities(): List<Map<String, Any?>> {
        val activities = mutableListOf<Map<String, Any?>>()

        val cursor = contentResolver.query(
            activitiesUri,
            null,
            null,
            null,
            null
        )

        cursor?.use {
            while (it.moveToNext()) {
                val activity = AnalyticsRow.read(it)
                activities.add(activity)
            }
        }

        return activities
    }

    private fun getCategories(): List<Map<String, Any?>> {
        val categories = mutableListOf<Map<String, Any?>>()

        val cursor = contentResolver.query(
            categoriesUri,
            null,
            null,
            null,
            null
        )

        cursor?.use {
            while (it.moveToNext()) {
                val category = mapOf(
                    "_id" to it.getLong(
                        it.getColumnIndexOrThrow("_id")
                    ).toInt(),

                    "name" to it.getString(
                        it.getColumnIndexOrThrow("name")
                    )
                )

                categories.add(category)
            }
        }

        return categories
    }
}
