// SCREEN · Settings
// Composes blocks: LargeTitle, SectionLabel, Surface, Segmented, GroupedList.
// Changes the theme via a callback.

package com.mcfactory.mangareader.ui.screens

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.GroupRow
import com.mcfactory.mangareader.ui.blocks.GroupedList
import com.mcfactory.mangareader.ui.blocks.LargeTitle
import com.mcfactory.mangareader.ui.blocks.SectionLabel
import com.mcfactory.mangareader.ui.blocks.SegmentOption
import com.mcfactory.mangareader.ui.blocks.Segmented
import com.mcfactory.mangareader.ui.blocks.Surface

enum class ThemeMode { System, Light, Dark }

@Composable
fun SettingsScreen(themeMode: ThemeMode, onThemeMode: (ThemeMode) -> Unit, engine: String, version: String) {
    val s = LocalStyle.current
    Column(
        Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .safeDrawingPadding()
            .padding(start = s.s4, top = s.s4, end = s.s4, bottom = 100.dp),
    ) {
        LargeTitle("Settings")
        SectionLabel("Appearance")
        Surface(padding = PaddingValues(6.dp)) {
            Segmented(
                options = ThemeMode.entries.map { SegmentOption(it, it.name) },
                value = themeMode,
                onChanged = onThemeMode,
                track = false,
            )
        }
        Spacer(Modifier.height(s.s5))
        SectionLabel("Information")
        GroupedList(listOf(GroupRow("Engine", engine), GroupRow("Version", version)))
    }
}
