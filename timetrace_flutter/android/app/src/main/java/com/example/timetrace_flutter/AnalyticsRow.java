
package com.example.timetrace_flutter;

import android.database.Cursor;
import java.util.HashMap;
import java.util.Map;

public final class AnalyticsRow {
    private AnalyticsRow() {}

    public static Map<String, Object> read(Cursor cursor) {
        Map<String, Object> row = new HashMap<>();

        row.put("_id", cursor.getInt(cursor.getColumnIndexOrThrow("_id")));
        row.put("title", cursor.getString(cursor.getColumnIndexOrThrow("title")));
        row.put("start_time", cursor.getLong(cursor.getColumnIndexOrThrow("start_time")));

        int end = cursor.getColumnIndexOrThrow("end_time");
        int category = cursor.getColumnIndexOrThrow("category_id");

        row.put("end_time", cursor.isNull(end) ? null : cursor.getLong(end));
        row.put("category_id", cursor.isNull(category) ? null : cursor.getInt(category));

        int seconds = cursor.getColumnIndexOrThrow("duration_seconds");
        row.put("duration_seconds", cursor.getLong(seconds));

        return row;
    }
}
