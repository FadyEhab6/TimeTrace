package com.example.timetrace2.data.assistant

import com.example.timetrace2.assistant.tools.AssistantToolRepository
import com.example.timetrace2.assistant.tools.CategoryCreateOutcome
import com.example.timetrace2.assistant.tools.TimeEntryCreateOutcome
import com.example.timetrace2.data.local.AppDatabase
import com.example.timetrace2.data.local.CategoryEntity
import com.example.timetrace2.data.local.TimeEntryEntity


//AI TOOLS BUT WHAT'S ABSTRACTED TO DATABASE ONLY
class RoomAssistantToolRepository(
    private val database: AppDatabase,
) : AssistantToolRepository {
    override suspend fun createCategory(
        name: String,
        colorHex: String,
        description: String?,
        createdAt: Long,
    ): CategoryCreateOutcome {
        val userId = database.reportDao().firstUserIdOrNull()
            ?: return CategoryCreateOutcome.NoUser
        val categoryDao = database.categoryDao()
        if (categoryDao.findCategoryByName(userId, name) != null) {
            return CategoryCreateOutcome.AlreadyExists
        }

        val id = categoryDao.insertCategory(
            CategoryEntity(
                userId = userId,
                name = name,
                color = colorHex,
                description = description,
                isDefault = false,
                createdAt = createdAt,
            )
        )
        return CategoryCreateOutcome.Created(id)
    }

    override suspend fun createTimeEntry(
        categoryName: String,
        title: String,
        startTimeMillis: Long,
        endTimeMillis: Long,
        durationSeconds: Long,
        createdAt: Long,
    ): TimeEntryCreateOutcome {
        val userId = database.reportDao().firstUserIdOrNull()
            ?: return TimeEntryCreateOutcome.NoUser
        val category = database.categoryDao().findCategoryByName(userId, categoryName)
            ?: return TimeEntryCreateOutcome.CategoryNotFound
        val id = database.reportDao().insertTimeEntry(
            TimeEntryEntity(
                userId = userId,
                categoryId = category.id,
                title = title,
                startTime = startTimeMillis,
                endTime = endTimeMillis,
                durationSeconds = durationSeconds,
                source = ASSISTANT_SOURCE,
                createdAt = createdAt,
                updatedAt = createdAt,
            )
        )
        return TimeEntryCreateOutcome.Created(id, category.name)
    }

    private companion object {
        const val ASSISTANT_SOURCE = "assistant"
    }
}
