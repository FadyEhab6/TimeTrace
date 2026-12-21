package com.example.timetrace2.data.provider

import android.content.ContentResolver
import android.net.Uri
import android.provider.BaseColumns

/**
 * Public ContentProvider contract for TimeTrace data.
 *
 * Exposes read-only access to tracked activities (`time_entry`) and categories (`category`)
 * for external consumers such as the Flutter companion/module.
 */
object TimeTraceContract {

    const val AUTHORITY: String = "com.example.timetrace2.provider"

    val BASE_CONTENT_URI: Uri = Uri.parse("content://$AUTHORITY")

    const val PATH_ACTIVITIES: String = "activities"
    const val PATH_CATEGORIES: String = "categories"

    /**
     * Custom permission required to read from [TimeTraceContentProvider].
     */
    const val PERMISSION_READ: String = "com.example.timetrace2.permission.READ_TIMETRACE"

    object Activities : BaseColumns {
        val CONTENT_URI: Uri = BASE_CONTENT_URI.buildUpon()
            .appendPath(PATH_ACTIVITIES)
            .build()

        const val CONTENT_TYPE: String =
            "${ContentResolver.CURSOR_DIR_BASE_TYPE}/vnd.com.example.timetrace2.activity"
        const val CONTENT_ITEM_TYPE: String =
            "${ContentResolver.CURSOR_ITEM_BASE_TYPE}/vnd.com.example.timetrace2.activity"

        const val COLUMN_ID: String = BaseColumns._ID
        const val COLUMN_USER_ID: String = "user_id"
        const val COLUMN_CATEGORY_ID: String = "category_id"
        const val COLUMN_TITLE: String = "title"
        const val COLUMN_START_TIME: String = "start_time"
        const val COLUMN_END_TIME: String = "end_time"
        const val COLUMN_DURATION_SECONDS: String = "duration_seconds"
        const val COLUMN_SOURCE: String = "source"
        const val COLUMN_CREATED_AT: String = "created_at"
        const val COLUMN_UPDATED_AT: String = "updated_at"

        val DEFAULT_PROJECTION: Array<String> = arrayOf(
            COLUMN_ID,
            COLUMN_USER_ID,
            COLUMN_CATEGORY_ID,
            COLUMN_TITLE,
            COLUMN_START_TIME,
            COLUMN_END_TIME,
            COLUMN_DURATION_SECONDS,
            COLUMN_SOURCE,
            COLUMN_CREATED_AT,
            COLUMN_UPDATED_AT,
        )

        fun buildUri(id: Long): Uri = CONTENT_URI.buildUpon()
            .appendPath(id.toString())
            .build()
    }

    object Categories : BaseColumns {
        val CONTENT_URI: Uri = BASE_CONTENT_URI.buildUpon()
            .appendPath(PATH_CATEGORIES)
            .build()

        const val CONTENT_TYPE: String =
            "${ContentResolver.CURSOR_DIR_BASE_TYPE}/vnd.com.example.timetrace2.category"
        const val CONTENT_ITEM_TYPE: String =
            "${ContentResolver.CURSOR_ITEM_BASE_TYPE}/vnd.com.example.timetrace2.category"

        const val COLUMN_ID: String = BaseColumns._ID
        const val COLUMN_USER_ID: String = "user_id"
        const val COLUMN_NAME: String = "name"
        const val COLUMN_COLOR: String = "color"
        const val COLUMN_DESCRIPTION: String = "description"
        const val COLUMN_IS_DEFAULT: String = "is_default"
        const val COLUMN_CREATED_AT: String = "created_at"

        val DEFAULT_PROJECTION: Array<String> = arrayOf(
            COLUMN_ID,
            COLUMN_USER_ID,
            COLUMN_NAME,
            COLUMN_COLOR,
            COLUMN_DESCRIPTION,
            COLUMN_IS_DEFAULT,
            COLUMN_CREATED_AT,
        )

        fun buildUri(id: Long): Uri = CONTENT_URI.buildUpon()
            .appendPath(id.toString())
            .build()
    }
}
