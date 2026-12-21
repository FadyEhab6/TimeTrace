package com.example.timetrace2.assistant.tools

sealed interface AssistantToolResult<out T> {
    data class Success<T>(val value: T) : AssistantToolResult<T>
    data class Failure(val message: String) : AssistantToolResult<Nothing>
}

data class CreatedCategory(val id: Long, val name: String)

data class CreatedTimeEntry(
    val id: Long,
    val category: String,
    val title: String,
    val startTimeMillis: Long,
    val endTimeMillis: Long,
    val durationSeconds: Long,
)

/**
 * AI-facing functions. `trackTime` records an elapsed duration ending now;
 * `createTimeEntry` records an explicit interval.
 */
class AssistantTools(
    private val repository: AssistantToolRepository,
    private val clockMillis: () -> Long = System::currentTimeMillis,
) {
    suspend fun createCategory(
        name: String,
        colorHex: String = DEFAULT_CATEGORY_COLOR,
        description: String? = null,
    ): AssistantToolResult<CreatedCategory> {
        val cleanName = name.trim()
        AssistantToolValidation.categoryNameError(cleanName)?.let { return failure(it) }
        AssistantToolValidation.colorError(colorHex)?.let { return failure(it) }
        val cleanDescription = description?.trim()?.takeIf(String::isNotEmpty)
        AssistantToolValidation.descriptionError(cleanDescription)?.let { return failure(it) }

        return when (
            val outcome = repository.createCategory(
                name = cleanName,
                colorHex = colorHex.trim().uppercase(),
                description = cleanDescription,
                createdAt = clockMillis(),
            )
        ) {
            is CategoryCreateOutcome.Created ->
                AssistantToolResult.Success(CreatedCategory(outcome.id, cleanName))
            CategoryCreateOutcome.AlreadyExists ->
                failure("A category named \"$cleanName\" already exists.")
            CategoryCreateOutcome.NoUser ->
                failure("No user is available to create a category.")
        }
    }

    suspend fun trackTime(
        category: String,
        durationSeconds: Long,
        title: String = "Tracked time",
    ): AssistantToolResult<CreatedTimeEntry> {
        AssistantToolValidation.durationError(durationSeconds)?.let { return failure(it) }
        val now = clockMillis()
        if (durationSeconds > Long.MAX_VALUE / MILLIS_PER_SECOND) {
            return failure("Duration is too large.")
        }
        val start = now - durationSeconds * MILLIS_PER_SECOND
        if (start <= 0L) return failure("Duration is outside the supported time range.")
        return createTimeEntry(category, title, start, now)
    }

    suspend fun createTimeEntry(
        category: String,
        title: String,
        startTimeMillis: Long,
        endTimeMillis: Long,
    ): AssistantToolResult<CreatedTimeEntry> {
        val cleanCategory = category.trim()
        AssistantToolValidation.categoryNameError(cleanCategory)?.let { return failure(it) }
        val cleanTitle = title.trim()
        AssistantToolValidation.titleError(cleanTitle)?.let { return failure(it) }
        AssistantToolValidation.intervalError(startTimeMillis, endTimeMillis)?.let { return failure(it) }

        val durationSeconds = (endTimeMillis - startTimeMillis) / MILLIS_PER_SECOND
        return when (
            val outcome = repository.createTimeEntry(
                categoryName = cleanCategory,
                title = cleanTitle,
                startTimeMillis = startTimeMillis,
                endTimeMillis = endTimeMillis,
                durationSeconds = durationSeconds,
                createdAt = clockMillis(),
            )
        ) {
            is TimeEntryCreateOutcome.Created -> AssistantToolResult.Success(
                CreatedTimeEntry(
                    id = outcome.id,
                    category = outcome.categoryName,
                    title = cleanTitle,
                    startTimeMillis = startTimeMillis,
                    endTimeMillis = endTimeMillis,
                    durationSeconds = durationSeconds,
                )
            )
            TimeEntryCreateOutcome.CategoryNotFound ->
                failure("Category \"$cleanCategory\" was not found.")
            TimeEntryCreateOutcome.NoUser ->
                failure("No user is available to create a time entry.")
        }
    }

    private fun failure(message: String) = AssistantToolResult.Failure(message)

    companion object {
        const val DEFAULT_CATEGORY_COLOR = "#4F86F7"
        private const val MILLIS_PER_SECOND = 1_000L
    }
}

//SOME ERRORS TO BE CHECKED

internal object AssistantToolValidation {
    private const val MAX_CATEGORY_NAME_LENGTH = 50
    private const val MAX_DESCRIPTION_LENGTH = 500
    private const val MAX_TITLE_LENGTH = 100

    fun categoryNameError(name: String): String? = when {
        name.isBlank() -> "Category name is required."
        name.length > MAX_CATEGORY_NAME_LENGTH ->
            "Category name must be $MAX_CATEGORY_NAME_LENGTH characters or fewer."
        else -> null
    }

    fun colorError(colorHex: String): String? =
        if (colorHex.trim().matches(Regex("#[0-9A-Fa-f]{6}"))) {
            null
        } else {
            "Color must be a six-digit hex value such as #4F86F7."
        }

    fun descriptionError(description: String?): String? =
        if (description != null && description.length > MAX_DESCRIPTION_LENGTH) {
            "Description must be $MAX_DESCRIPTION_LENGTH characters or fewer."
        } else {
            null
        }

    fun titleError(title: String): String? = when {
        title.isBlank() -> "Time entry title is required."
        title.length > MAX_TITLE_LENGTH ->
            "Time entry title must be $MAX_TITLE_LENGTH characters or fewer."
        else -> null
    }

    fun durationError(durationSeconds: Long): String? =
        if (durationSeconds <= 0L) "Duration must be greater than zero." else null

    fun intervalError(startTimeMillis: Long, endTimeMillis: Long): String? = when {
        startTimeMillis <= 0L || endTimeMillis <= 0L -> "Start and end times must be valid timestamps."
        endTimeMillis <= startTimeMillis -> "End time must be after start time."
        endTimeMillis - startTimeMillis < 1_000L -> "Time entry must be at least one second long."
        else -> null
    }
}
