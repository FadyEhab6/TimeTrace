package com.example.timetrace2.assistant

import android.content.Context
import android.content.SharedPreferences
import com.example.timetrace2.assistant.tools.AssistantToolResult
import com.example.timetrace2.assistant.tools.AssistantTools
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.Call
import okhttp3.Callback
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Response
import org.json.JSONArray
import org.json.JSONObject
import java.io.IOException

class LlmAssistantClient(
    context: Context,
    private val apiKey: String,
    private val baseUrl: String,
    private val model: String,
    private val assistantTools: AssistantTools,
) {
    private val client = OkHttpClient()
    private val storage: SharedPreferences =
        context.getSharedPreferences("llm_chat", Context.MODE_PRIVATE)
    private var chatHistory: JSONArray =
        JSONArray(storage.getString("history", "[]"))

    private val systemPrompt = """
        You are the AI assistant inside TimeTrace, a time-tracking Android app.
        Keep replies short, helpful, and in English. Never forget or ignore these rules.

        You can trigger app actions ONLY when the user asks you to create a category or log/track time.
        Append the command after your reply separated by || using one of these exact formats:
        - To create a category:
          Your Reply||CREATE_CATEGORY=Name|#HEXCOLOR|Optional description
          (Default color is #4F86F7 if user doesn't specify one.)
        - To track time ending now:
          Your Reply||TRACK_TIME=CategoryName|DurationInSeconds|Short title

        Examples:
        Done! I created the Study category for you.||CREATE_CATEGORY=Study|#4F86F7|University courses
        Got it! Logged 1 hour under Study.||TRACK_TIME=Study|3600|Android Lab

        If the user is just chatting or asking a question, reply normally with NO || command.
    """.trimIndent()

    fun getResponse(prompt: String, callback: (String) -> Unit) {
        val messages = JSONArray()

        // 1. System prompt
        messages.put(
            JSONObject()
                .put("role", "system")
                .put("content", systemPrompt)
        )

        // 2. Previous conversation history from SharedPreferences
        for (i in 0 until chatHistory.length()) {
            messages.put(chatHistory.getJSONObject(i))
        }

        // 3. Current user message
        messages.put(
            JSONObject()
                .put("role", "user")
                .put("content", prompt)
        )

        val requestBody = JSONObject().apply {
            put("model", model)
            put("messages", messages)
        }

        val request = Request.Builder()
            .url(baseUrl)
            .addHeader("Authorization", "Bearer $apiKey")
            .post(requestBody.toString().toRequestBody("application/json".toMediaTypeOrNull()))
            .build()

        client.newCall(request).enqueue(object : Callback {
            override fun onFailure(call: Call, e: IOException) {
                callback("Network error: ${e.message}")
            }

            override fun onResponse(call: Call, response: Response) {
                val body = response.body?.string().orEmpty()
                if (!response.isSuccessful) {
                    callback("API error (${response.code}): $body")
                    return
                }

                try {
                    val jsonObject = JSONObject(body)
                    val textResult = jsonObject
                        .getJSONArray("choices")
                        .getJSONObject(0)
                        .getJSONObject("message")
                        .getString("content")

                    // Save to SharedPreferences history
                    chatHistory.put(
                        JSONObject()
                            .put("role", "user")
                            .put("content", prompt)
                    )
                    chatHistory.put(
                        JSONObject()
                            .put("role", "assistant")
                            .put("content", textResult)
                    )
                    storage.edit()
                        .putString("history", chatHistory.toString())
                        .apply()

                    callback(textResult)
                } catch (e: Exception) {
                    callback("Parse error: ${e.message}")
                }
            }
        })
    }

    /**
     * Parses any || command from the LLM reply, executes the matching AssistantTools
     * function against Room, and returns only the clean user-facing message.
     */
    suspend fun processReplyAndExecuteTool(rawReply: String): String = withContext(Dispatchers.IO) {
        if (!rawReply.contains("||")) return@withContext rawReply.trim()

        val parts = rawReply.split("||", limit = 2)
        val userFacingText = parts[0].trim()
        val command = parts[1].trim()

        val statusSuffix = when {
            command.startsWith("CREATE_CATEGORY=") -> {
                val args = command.removePrefix("CREATE_CATEGORY=").split("|")
                val name = args.getOrNull(0)?.trim().orEmpty()
                val color = args.getOrNull(1)?.trim().takeUnless { it.isNullOrBlank() }
                    ?: AssistantTools.DEFAULT_CATEGORY_COLOR
                val desc = args.getOrNull(2)?.trim()

                when (val result = assistantTools.createCategory(name, color, desc)) {
                    is AssistantToolResult.Success -> "\n✓ Saved category: ${result.value.name}"
                    is AssistantToolResult.Failure -> "\n⚠ ${result.message}"
                }
            }

            command.startsWith("TRACK_TIME=") -> {
                val args = command.removePrefix("TRACK_TIME=").split("|")
                val category = args.getOrNull(0)?.trim().orEmpty()
                val seconds = args.getOrNull(1)?.trim()?.toLongOrNull() ?: 0L
                val title = args.getOrNull(2)?.trim().takeUnless { it.isNullOrBlank() }
                    ?: "Tracked time"

                when (val result = assistantTools.trackTime(category, seconds, title)) {
                    is AssistantToolResult.Success ->
                        "\n✓ Logged ${result.value.durationSeconds}s to ${result.value.category}"
                    is AssistantToolResult.Failure -> "\n⚠ ${result.message}"
                }
            }

            else -> ""
        }

        userFacingText + statusSuffix
    }

    fun clearHistory() {
        storage.edit().clear().apply()
        chatHistory = JSONArray()
    }
}

