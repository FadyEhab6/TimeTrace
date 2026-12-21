package com.example.timetrace2.data.provider

import android.content.ContentProvider
import android.content.ContentUris
import android.content.ContentValues
import android.content.UriMatcher
import android.database.Cursor
import android.net.Uri
import androidx.sqlite.db.SupportSQLiteQueryBuilder
import com.example.timetrace2.data.local.AppDatabase

/**
 * Read-only [ContentProvider] exposing TimeTrace activities and categories backed by Room.
 */
class TimeTraceContentProvider : ContentProvider() {

    override fun onCreate(): Boolean = true

    override fun getType(uri: Uri): String = when (uriMatcher.match(uri)) {
        CODE_ACTIVITIES -> TimeTraceContract.Activities.CONTENT_TYPE
        CODE_ACTIVITY_ID -> TimeTraceContract.Activities.CONTENT_ITEM_TYPE
        CODE_CATEGORIES -> TimeTraceContract.Categories.CONTENT_TYPE
        CODE_CATEGORY_ID -> TimeTraceContract.Categories.CONTENT_ITEM_TYPE
        else -> throw IllegalArgumentException("Unknown URI: $uri")
    }

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor {
        val ctx = context ?: throw IllegalStateException("ContentProvider context is null")
        val db = AppDatabase.getInstance(ctx).openHelper.readableDatabase

        val match = uriMatcher.match(uri)
        val table: String
        val columnMap: Map<String, String>
        val defaultProjection: Array<String>
        val defaultSort: String
        var finalSelection = selection
        var finalArgs: Array<out String>? = selectionArgs

        when (match) {
            CODE_ACTIVITIES, CODE_ACTIVITY_ID -> {
                table = "time_entry"
                columnMap = ACTIVITY_COLUMN_MAP
                defaultProjection = TimeTraceContract.Activities.DEFAULT_PROJECTION
                defaultSort = "${TimeTraceContract.Activities.COLUMN_START_TIME} ASC"
                if (match == CODE_ACTIVITY_ID) {
                    val id = ContentUris.parseId(uri).toString()
                    finalSelection = prependIdSelection(selection)
                    finalArgs = prependArg(id, selectionArgs)
                }
            }

            CODE_CATEGORIES, CODE_CATEGORY_ID -> {
                table = "category"
                columnMap = CATEGORY_COLUMN_MAP
                defaultProjection = TimeTraceContract.Categories.DEFAULT_PROJECTION
                defaultSort = "${TimeTraceContract.Categories.COLUMN_ID} ASC"
                if (match == CODE_CATEGORY_ID) {
                    val id = ContentUris.parseId(uri).toString()
                    finalSelection = prependIdSelection(selection)
                    finalArgs = prependArg(id, selectionArgs)
                }
            }

            else -> throw IllegalArgumentException("Unknown URI: $uri")
        }

        val mappedColumns = mapProjection(projection, defaultProjection, columnMap)
        val query = SupportSQLiteQueryBuilder.builder(table)
            .columns(mappedColumns)
            .selection(finalSelection, finalArgs)
            .orderBy(sortOrder?.takeIf { it.isNotBlank() } ?: defaultSort)
            .create()

        val cursor = db.query(query)
        cursor.setNotificationUri(ctx.contentResolver, uri)
        return cursor
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? {
        throw UnsupportedOperationException("TimeTraceContentProvider is read-only")
    }

    override fun update(
        uri: Uri,
        values: ContentValues?,
        selection: String?,
        selectionArgs: Array<out String>?,
    ): Int {
        throw UnsupportedOperationException("TimeTraceContentProvider is read-only")
    }

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int {
        throw UnsupportedOperationException("TimeTraceContentProvider is read-only")
    }

    private fun mapProjection(
        requested: Array<out String>?,
        defaultProjection: Array<String>,
        columnMap: Map<String, String>,
    ): Array<String> {
        val cols = if (requested.isNullOrEmpty()) defaultProjection else requested
        return cols.map { col ->
            columnMap[col]
                ?: throw IllegalArgumentException("Invalid column in projection: $col")
        }.toTypedArray()
    }

    private fun prependIdSelection(selection: String?): String =
        if (selection.isNullOrBlank()) "id = ?" else "id = ? AND ($selection)"

    private fun prependArg(id: String, selectionArgs: Array<out String>?): Array<String> =
        if (selectionArgs == null) arrayOf(id) else arrayOf(id, *selectionArgs)

    companion object {
        private const val CODE_ACTIVITIES = 100
        private const val CODE_ACTIVITY_ID = 101
        private const val CODE_CATEGORIES = 200
        private const val CODE_CATEGORY_ID = 201

        private val uriMatcher = UriMatcher(UriMatcher.NO_MATCH).apply {
            addURI(TimeTraceContract.AUTHORITY, TimeTraceContract.PATH_ACTIVITIES, CODE_ACTIVITIES)
            addURI(
                TimeTraceContract.AUTHORITY,
                "${TimeTraceContract.PATH_ACTIVITIES}/#",
                CODE_ACTIVITY_ID,
            )
            addURI(TimeTraceContract.AUTHORITY, TimeTraceContract.PATH_CATEGORIES, CODE_CATEGORIES)
            addURI(
                TimeTraceContract.AUTHORITY,
                "${TimeTraceContract.PATH_CATEGORIES}/#",
                CODE_CATEGORY_ID,
            )
        }

        private val ACTIVITY_COLUMN_MAP = mapOf(
            TimeTraceContract.Activities.COLUMN_ID to "id AS ${TimeTraceContract.Activities.COLUMN_ID}",
            TimeTraceContract.Activities.COLUMN_USER_ID to "userId AS ${TimeTraceContract.Activities.COLUMN_USER_ID}",
            TimeTraceContract.Activities.COLUMN_CATEGORY_ID to "categoryId AS ${TimeTraceContract.Activities.COLUMN_CATEGORY_ID}",
            TimeTraceContract.Activities.COLUMN_TITLE to "title AS ${TimeTraceContract.Activities.COLUMN_TITLE}",
            TimeTraceContract.Activities.COLUMN_START_TIME to "startTime AS ${TimeTraceContract.Activities.COLUMN_START_TIME}",
            TimeTraceContract.Activities.COLUMN_END_TIME to "endTime AS ${TimeTraceContract.Activities.COLUMN_END_TIME}",
            TimeTraceContract.Activities.COLUMN_DURATION_SECONDS to "durationSeconds AS ${TimeTraceContract.Activities.COLUMN_DURATION_SECONDS}",
            TimeTraceContract.Activities.COLUMN_SOURCE to "source AS ${TimeTraceContract.Activities.COLUMN_SOURCE}",
            TimeTraceContract.Activities.COLUMN_CREATED_AT to "createdAt AS ${TimeTraceContract.Activities.COLUMN_CREATED_AT}",
            TimeTraceContract.Activities.COLUMN_UPDATED_AT to "updatedAt AS ${TimeTraceContract.Activities.COLUMN_UPDATED_AT}",
        )

        private val CATEGORY_COLUMN_MAP = mapOf(
            TimeTraceContract.Categories.COLUMN_ID to "id AS ${TimeTraceContract.Categories.COLUMN_ID}",
            TimeTraceContract.Categories.COLUMN_USER_ID to "userId AS ${TimeTraceContract.Categories.COLUMN_USER_ID}",
            TimeTraceContract.Categories.COLUMN_NAME to "name AS ${TimeTraceContract.Categories.COLUMN_NAME}",
            TimeTraceContract.Categories.COLUMN_COLOR to "color AS ${TimeTraceContract.Categories.COLUMN_COLOR}",
            TimeTraceContract.Categories.COLUMN_DESCRIPTION to "description AS ${TimeTraceContract.Categories.COLUMN_DESCRIPTION}",
            TimeTraceContract.Categories.COLUMN_IS_DEFAULT to "isDefault AS ${TimeTraceContract.Categories.COLUMN_IS_DEFAULT}",
            TimeTraceContract.Categories.COLUMN_CREATED_AT to "createdAt AS ${TimeTraceContract.Categories.COLUMN_CREATED_AT}",
        )
    }
}
