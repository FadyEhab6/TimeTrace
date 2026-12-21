package com.example.timetrace2.ui.navigation

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Scaffold
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavHostController
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.example.timetrace2.BuildConfig
import com.example.timetrace2.assistant.LlmAssistantClient
import com.example.timetrace2.assistant.tools.AssistantTools
import com.example.timetrace2.data.assistant.RoomAssistantToolRepository
import com.example.timetrace2.data.local.AppDatabase
import com.example.timetrace2.ui.components.AssistantBubbleOverlay
import com.example.timetrace2.ui.components.BottomNavBar
import com.example.timetrace2.ui.components.NavTab
import com.example.timetrace2.ui.theme.ScreenBackground

/**
 * The "shell" of the app: it owns the bottom bar and the NavHost.
 * Screens never create their own Scaffold/bottom bar - they only draw their content.
 */
@OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)
@Composable
fun MainScreen() {
    val navController = rememberNavController()
    val context = LocalContext.current

    // Shared provider-agnostic LLM client wired to Room & AssistantTools
    val assistantClient = remember {
        val database = AppDatabase.getInstance(context)
        val toolRepository = RoomAssistantToolRepository(database)
        val assistantTools = AssistantTools(toolRepository)
        LlmAssistantClient(
            context = context,
            apiKey = BuildConfig.LLM_API_KEY,
            baseUrl = BuildConfig.LLM_BASE_URL,
            model = BuildConfig.LLM_MODEL,
            assistantTools = assistantTools,
        )
    }

    val backStackEntry by navController.currentBackStackEntryAsState()
    val currentRoute = backStackEntry?.destination?.route
    val currentTab = NavTab.entries.firstOrNull { it.name == currentRoute }
        ?: NavTab.Home

    Scaffold(
        containerColor = ScreenBackground,
        bottomBar = {
            BottomNavBar(
                selected = currentTab,
                onSelect = { tab -> navController.navigateToTab(tab) },
            )
        },
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding),
        ) {
            AppNavHost(
                navController = navController,
                modifier = Modifier.fillMaxSize(),
            )

            // Show floating AI bubble on all main tabs (hidden on the active timer screen)
            if (currentRoute != "timer") {
                AssistantBubbleOverlay(client = assistantClient)
            }
        }
    }
}

/** One shared way to switch tabs, used by the bottom bar and by buttons inside screens. */
fun NavHostController.navigateToTab(tab: NavTab) {
    navigate(tab.name) {
        popUpTo(graph.findStartDestination().id) { saveState = true }
        launchSingleTop = true
        restoreState = true
    }
}