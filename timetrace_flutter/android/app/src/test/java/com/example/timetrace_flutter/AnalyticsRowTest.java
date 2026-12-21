
package com.example.timetrace_flutter;

import android.database.Cursor;
import java.util.Map;
import org.junit.Before;
import org.junit.Test;
import static org.junit.Assert.*;
import static org.mockito.Mockito.*;

public class AnalyticsRowTest {
    private Cursor cursor;

    @Before
    public void setup() {
        cursor = mock(Cursor.class);
        String[] names = {
            "_id", "title", "start_time", "end_time",
            "category_id", "duration_seconds"
        };
        for (int i = 0; i < names.length; i++) {
            when(cursor.getColumnIndexOrThrow(names[i])).thenReturn(i);
        }
        when(cursor.getInt(0)).thenReturn(9);
        when(cursor.getString(1)).thenReturn("Study");
        when(cursor.getLong(2)).thenReturn(1800000000000L);
        when(cursor.getLong(3)).thenReturn(1800000059000L);
        when(cursor.getInt(4)).thenReturn(3);
        when(cursor.getLong(5)).thenReturn(59L);
    }

    @Test
    public void keepsSecondsAndEpochMillis() {
        Map<String, Object> row = AnalyticsRow.read(cursor);
        assertEquals(59L, row.get("duration_seconds"));
        assertEquals(1800000000000L, row.get("start_time"));
        assertEquals(1800000059000L, row.get("end_time"));
    }

    @Test
    public void keepsActivityAndCategory() {
        Map<String, Object> row = AnalyticsRow.read(cursor);
        assertEquals(9, row.get("_id"));
        assertEquals("Study", row.get("title"));
        assertEquals(3, row.get("category_id"));
    }

    @Test
    public void missingFieldsStayNull() {
        when(cursor.isNull(3)).thenReturn(true);
        when(cursor.isNull(4)).thenReturn(true);
        Map<String, Object> row = AnalyticsRow.read(cursor);
        assertNull(row.get("end_time"));
        assertNull(row.get("category_id"));
    }

    @Test(expected = IllegalArgumentException.class)
    public void missingColumnThrows() {
        when(cursor.getColumnIndexOrThrow("duration_seconds"))
            .thenThrow(new IllegalArgumentException());
        AnalyticsRow.read(cursor);
    }
}
