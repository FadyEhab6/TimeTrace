
package com.example.timetrace_flutter

import android.database.Cursor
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
                val activity = mapOf(
                    "_id" to it.getLong(
                        it.getColumnIndexOrThrow("_id")
                    ).toInt(),

                    "title" to it.getString(
                        it.getColumnIndexOrThrow("title")
                    ),

                    "category_id" to getNullableInt(
                        it,
                        "category_id"
                    ),

                    "start_time" to it.getLong(
                        it.getColumnIndexOrThrow("start_time")
                    ),

                    "end_time" to getNullableLong(
                        it,
                        "end_time"
                    ),

                    "duration_seconds" to it.getLong(
                        it.getColumnIndexOrThrow("duration_seconds")
                    )
                )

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

    private fun getNullableInt(
        cursor: Cursor,
        columnName: String
    ): Int? {
        val columnIndex =
            cursor.getColumnIndexOrThrow(columnName)

        return if (cursor.isNull(columnIndex)) {
            null
        } else {
            cursor.getLong(columnIndex).toInt()
        }
    }

    private fun getNullableLong(
        cursor: Cursor,
        columnName: String
    ): Long? {
        val columnIndex =
            cursor.getColumnIndexOrThrow(columnName)

        return if (cursor.isNull(columnIndex)) {
            null
        } else {
            cursor.getLong(columnIndex)
        }
    }
}
