// APP · Root
// Holds the theme, provides `Style` to the whole tree and builds the main
// navigation. It is the only place that knows all the screens; screens do
// not know each other.

package com.mcfactory.mangareader

import android.app.UiModeManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import androidx.activity.compose.LocalActivity
import androidx.compose.foundation.background
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.coerceIn
import androidx.compose.ui.unit.dp
import androidx.core.view.WindowCompat
import com.mcfactory.mangareader.native.Engine
import com.mcfactory.mangareader.ui.base.AccentPreset
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.StyleData
import com.mcfactory.mangareader.ui.blocks.FloatingTabBar
import com.mcfactory.mangareader.ui.blocks.TabItem
import com.mcfactory.mangareader.ui.screens.PlaceholderScreen
import com.mcfactory.mangareader.ui.screens.SettingsScreen
import com.mcfactory.mangareader.ui.screens.ThemeMode

/** Preferences that change live and are kept on the phone. */
private class AppSettings(private val prefs: SharedPreferences) {
    private var mode by mutableStateOf(
        ThemeMode.entries.find { it.name == prefs.getString("theme", null) } ?: ThemeMode.System,
    )

    var themeMode: ThemeMode
        get() = mode
        set(value) {
            mode = value
            prefs.edit().putString("theme", value.name).apply()
        }
}

private val tabs = listOf(
    TabItem(R.drawable.ic_library, "Library"),
    TabItem(R.drawable.ic_home, "Home"),
    TabItem(R.drawable.ic_create, "Create"),
    TabItem(R.drawable.ic_settings, "Settings"),
)

@Composable
fun App() {
    val context = LocalContext.current
    val settings = remember { AppSettings(context.getSharedPreferences("settings", Context.MODE_PRIVATE)) }
    var tab by rememberSaveable { mutableIntStateOf(0) }

    val dark = when (settings.themeMode) {
        ThemeMode.System -> isSystemInDarkTheme()
        ThemeMode.Light -> false
        ThemeMode.Dark -> true
    }
    val highContrast = Build.VERSION.SDK_INT >= 34 &&
        context.getSystemService(UiModeManager::class.java).contrast >= 0.5f
    val accent = AccentPreset.Blue.resolve(dark)
    val style = if (dark) StyleData.dark(accent, highContrast) else StyleData.light(accent, highContrast)

    SystemBars(dark)

    val version = remember { context.packageManager.getPackageInfo(context.packageName, 0).versionName.orEmpty() }
    val bottom = WindowInsets.safeDrawing.asPaddingValues().calculateBottomPadding()

    CompositionLocalProvider(LocalStyle provides style) {
        Box(Modifier.fillMaxSize().background(style.bg)) {
            when (tab) {
                0 -> PlaceholderScreen("Library", "Your mangas will appear here.")
                1 -> PlaceholderScreen("Home", "Continue reading and recents will appear here.")
                2 -> PlaceholderScreen("Create", "Here you will create mangas and add chapters.")
                3 -> SettingsScreen(
                    themeMode = settings.themeMode,
                    onThemeMode = { settings.themeMode = it },
                    engine = remember { Engine.version()?.let { "Rust $it" } ?: "Not available" },
                    version = version,
                )
            }
            FloatingTabBar(
                items = tabs,
                index = tab,
                onChanged = { tab = it },
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = (bottom - 4.dp).coerceIn(12.dp, 60.dp)),
            )
        }
    }
}

/** Dark icons in the system bars on the light theme, light ones on the dark theme. */
@Composable
private fun SystemBars(dark: Boolean) {
    val window = LocalActivity.current?.window ?: return
    SideEffect {
        if (Build.VERSION.SDK_INT >= 29) window.isNavigationBarContrastEnforced = false
        WindowCompat.getInsetsController(window, window.decorView).apply {
            isAppearanceLightStatusBars = !dark
            isAppearanceLightNavigationBars = !dark
        }
    }
}
