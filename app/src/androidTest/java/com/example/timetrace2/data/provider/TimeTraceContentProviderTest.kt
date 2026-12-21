package com.example.timetrace2.data.provider

import android.content.ContentValues
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertThrows
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class TimeTraceContentProviderTest {

    private val resolver by lazy {
        InstrumentationRegistry.getInstrumentation().targetContext.contentResolver
    }

    @Test
    fun getType_returnsExpectedMimeTypes() {
        assertEquals(
            TimeTraceContract.Activities.CONTENT_TYPE,
            resolver.getType(TimeTraceContract.Activities.CONTENT_URI),
        )
        assertEquals(
            TimeTraceContract.Activities.CONTENT_ITEM_TYPE,
            resolver.getType(TimeTraceContract.Activities.buildUri(1L)),
        )
        assertEquals(
            TimeTraceContract.Categories.CONTENT_TYPE,
            resolver.getType(TimeTraceContract.Categories.CONTENT_URI),
        )
        assertEquals(
            TimeTraceContract.Categories.CONTENT_ITEM_TYPE,
            resolver.getType(TimeTraceContract.Categories.buildUri(1L)),
        )
    }

    @Test
    fun query_activitiesAndCategories_returnsNonNullCursors() {
        resolver.query(
            TimeTraceContract.Activities.CONTENT_URI,
            TimeTraceContract.Activities.DEFAULT_PROJECTION,
            null,
            null,
            null,
        ).use { cursor ->
            assertNotNull(cursor)
        }

        resolver.query(
            TimeTraceContract.Categories.CONTENT_URI,
            TimeTraceContract.Categories.DEFAULT_PROJECTION,
            null,
            null,
            null,
        ).use { cursor ->
            assertNotNull(cursor)
        }
    }

    @Test
    fun mutations_areReadOnly() {
        assertThrows(UnsupportedOperationException::class.java) {
            resolver.insert(TimeTraceContract.Activities.CONTENT_URI, ContentValues())
        }
        assertThrows(UnsupportedOperationException::class.java) {
            resolver.update(TimeTraceContract.Categories.CONTENT_URI, ContentValues(), null, null)
        }
        assertThrows(UnsupportedOperationException::class.java) {
            resolver.delete(TimeTraceContract.Activities.CONTENT_URI, null, null)
        }
    }
}
