package com.example.timetrace2.assistant.tools

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class AssistantToolValidationTest {
    @Test
    fun categoryNameMustBePresentAndWithinLimit() {
        assertEquals("Category name is required.", AssistantToolValidation.categoryNameError(" "))
        assertNull(AssistantToolValidation.categoryNameError("Study"))
        assertEquals(
            "Category name must be 50 characters or fewer.",
            AssistantToolValidation.categoryNameError("x".repeat(51)),
        )
    }

    @Test
    fun colorAndEntryTimesMustBeValid() {
        assertNull(AssistantToolValidation.colorError("#4F86F7"))
        assertEquals(
            "Color must be a six-digit hex value such as #4F86F7.",
            AssistantToolValidation.colorError("blue"),
        )
        assertEquals(
            "End time must be after start time.",
            AssistantToolValidation.intervalError(2_000L, 2_000L),
        )
        assertEquals(
            "Time entry must be at least one second long.",
            AssistantToolValidation.intervalError(2_000L, 2_999L),
        )
        assertNull(AssistantToolValidation.intervalError(2_000L, 3_000L))
    }

    @Test
    fun durationMustBePositive() {
        assertEquals(
            "Duration must be greater than zero.",
            AssistantToolValidation.durationError(0L),
        )
        assertNull(AssistantToolValidation.durationError(60L))
    }
}
