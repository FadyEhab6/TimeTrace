package com.example.timetrace2.assistant.tools

sealed interface CategoryCreateOutcome {
    data class Created(val id: Long) : CategoryCreateOutcome
    data object AlreadyExists : CategoryCreateOutcome
    data object NoUser : CategoryCreateOutcome
}

sealed interface TimeEntryCreateOutcome {
    data class Created(val id: Long, val categoryName: String) : TimeEntryCreateOutcome
    data object CategoryNotFound : TimeEntryCreateOutcome
    data object NoUser : TimeEntryCreateOutcome
}

interface AssistantToolRepository {
    suspend fun createCategory(
        name: String,
        colorHex: String,
        description: String?,
        createdAt: Long,
    ): CategoryCreateOutcome

    suspend fun createTimeEntry(
        categoryName: String,
        title: String,
        startTimeMillis: Long,
        endTimeMillis: Long,
        durationSeconds: Long,
        createdAt: Long,
    ): TimeEntryCreateOutcome
}
