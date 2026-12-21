package com.example.timetrace2.ui.components

import android.app.Activity
import android.content.Intent
import android.speech.RecognizerIntent
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.Send
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import com.example.timetrace2.assistant.LlmAssistantClient
import kotlinx.coroutines.launch
import java.util.Locale

data class AssistantMessage(val isUser: Boolean, val text: String)

@Composable
fun AssistantBubbleOverlay(
    client: LlmAssistantClient,
    modifier: Modifier = Modifier,
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()

    var isOpen by remember { mutableStateOf(false) }
    var promptText by remember { mutableStateOf("") }
    var isLoading by remember { mutableStateOf(false) }
    var messages by remember {
        mutableStateOf(
            listOf(
                AssistantMessage(
                    isUser = false,
                    text = "Hi! Ask me to create a category or track your time by typing or using the mic."
                )
            )
        )
    }

    fun sendPrompt(text: String) {
        val clean = text.trim()
        if (clean.isEmpty() || isLoading) return
        promptText = ""
        isLoading = true
        messages = messages + AssistantMessage(isUser = true, text = clean)

        client.getResponse(clean) { rawReply ->
            scope.launch {
                val finalReply = client.processReplyAndExecuteTool(rawReply)
                messages = messages + AssistantMessage(isUser = false, text = finalReply)
                isLoading = false
            }
        }
    }

    // Speech-to-Text launcher
    val speechLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            val spoken = result.data
                ?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
                ?.firstOrNull()
            if (!spoken.isNullOrBlank()) {
                promptText = spoken
                sendPrompt(spoken) // Auto-send to LLM after speaking
            }
        }
    }

    fun startVoiceInput() {
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.getDefault())
            putExtra(RecognizerIntent.EXTRA_PROMPT, "Speak your TimeTrace command...")
        }
        try {
            speechLauncher.launch(intent)
        } catch (e: Exception) {
            Toast.makeText(context, "Speech recognition not available on this device", Toast.LENGTH_SHORT).show()
        }
    }

    // Floating AI Bubble
    Box(modifier = modifier.fillMaxSize()) {
        FloatingActionButton(
            onClick = { isOpen = true },
            shape = CircleShape,
            modifier = Modifier
                .align(Alignment.BottomEnd)
                .padding(16.dp)
        ) {
            Icon(Icons.Default.AutoAwesome, contentDescription = "Open AI Assistant")
        }
    }

    if (isOpen) {
        Dialog(onDismissRequest = { isOpen = false }) {
            Surface(
                shape = RoundedCornerShape(20.dp),
                tonalElevation = 6.dp,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(480.dp)
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(16.dp)
                ) {
                    // Header
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text("TimeTrace AI", style = MaterialTheme.typography.titleMedium)
                        Row {
                            IconButton(onClick = {
                                client.clearHistory()
                                messages = listOf(
                                    AssistantMessage(false, "History cleared. How can I help?")
                                )
                            }) {
                                Icon(Icons.Default.Delete, contentDescription = "Clear history")
                            }
                            IconButton(onClick = { isOpen = false }) {
                                Icon(Icons.Default.Close, contentDescription = "Close")
                            }
                        }
                    }

                    HorizontalDivider(modifier = Modifier.padding(vertical = 8.dp))

                    // Messages
                    LazyColumn(
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxWidth(),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        items(messages) { msg ->
                            val align = if (msg.isUser) Alignment.End else Alignment.Start
                            val bg = if (msg.isUser) {
                                MaterialTheme.colorScheme.primaryContainer
                            } else {
                                MaterialTheme.colorScheme.secondaryContainer
                            }
                            Column(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalAlignment = align
                            ) {
                                Surface(color = bg, shape = RoundedCornerShape(12.dp)) {
                                    Text(
                                        text = msg.text,
                                        modifier = Modifier.padding(10.dp),
                                        style = MaterialTheme.typography.bodyMedium
                                    )
                                }
                            }
                        }
                        if (isLoading) {
                            item {
                                Text(
                                    "Thinking...",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.outline
                                )
                            }
                        }
                    }

                    Spacer(modifier = Modifier.height(8.dp))

                    // Input bar (Mic + Text + Send)
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        IconButton(
                            onClick = { startVoiceInput() },
                            enabled = !isLoading
                        ) {
                            Icon(Icons.Default.Mic, contentDescription = "Speak prompt")
                        }
                        OutlinedTextField(
                            value = promptText,
                            onValueChange = { promptText = it },
                            placeholder = { Text("Ask or speak...") },
                            singleLine = true,
                            modifier = Modifier.weight(1f)
                        )
                        IconButton(
                            onClick = { sendPrompt(promptText) },
                            enabled = !isLoading && promptText.isNotBlank()
                        ) {
                            Icon(Icons.Default.Send, contentDescription = "Send")
                        }
                    }
                }
            }
        }
    }
}