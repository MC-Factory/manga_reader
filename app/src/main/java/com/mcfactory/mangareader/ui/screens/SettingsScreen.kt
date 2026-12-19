// SCREEN · Settings
// Composes blocks: LargeTitle, SectionLabel, Surface, Segmented,
// SwatchPicker, ColorPicker, GroupedList. Changes theme and accent color
// via callbacks.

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
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.ui.base.AccentPreset
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.ColorPicker
import com.mcfactory.mangareader.ui.blocks.GroupRow
import com.mcfactory.mangareader.ui.blocks.GroupedList
import com.mcfactory.mangareader.ui.blocks.LargeTitle
import com.mcfactory.mangareader.ui.blocks.SectionLabel
import com.mcfactory.mangareader.ui.blocks.SegmentOption
import com.mcfactory.mangareader.ui.blocks.Segmented
import com.mcfactory.mangareader.ui.blocks.Surface
import com.mcfactory.mangareader.ui.blocks.Swatch
import com.mcfactory.mangareader.ui.blocks.SwatchPicker

enum class ThemeMode { System, Light, Dark }

private val rainbow = Brush.sweepGradient(
    listOf(
        Color(0xFFFF3B30),
        Color(0xFFFF9500),
        Color(0xFFFFCC00),
        Color(0xFF34C759),
        Color(0xFF00C7BE),
        Color(0xFF007AFF),
        Color(0xFFAF52DE),
        Color(0xFFFF2D55),
        Color(0xFFFF3B30),
    ),
)

/** `storage` is null until it is known. */
@Composable
fun SettingsScreen(
    themeMode: ThemeMode,
    onThemeMode: (ThemeMode) -> Unit,
    accent: AccentPreset,
    onAccent: (AccentPreset) -> Unit,
    storage: String?,
    engine: String,
    version: String,
) {
    val s = LocalStyle.current
    val presets = AccentPreset.all
    val current = accent.resolve(s.isDark)
    val picked = accent.picked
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
        SectionLabel("Accent color")
        Surface(padding = PaddingValues(horizontal = s.s2, vertical = s.s1)) {
            Column {
                SwatchPicker(
                    swatches = presets.map { Swatch(it.resolve(s.isDark), it.name) } +
                        Swatch(current, "Custom color", rainbow, R.drawable.ic_add),
                    selected = if (picked != null) presets.size else presets.indexOf(accent),
                    onChanged = {
                        if (it < presets.size) {
                            onAccent(presets[it])
                        } else if (picked == null) {
                            // The free color starts from the current one.
                            onAccent(AccentPreset.custom(current))
                        }
                    },
                )
                if (picked != null) {
                    ColorPicker(picked, { onAccent(AccentPreset.custom(it)) }, Modifier.padding(s.s2))
                }
            }
        }
        Spacer(Modifier.height(s.s5))
        SectionLabel("Information")
        GroupedList(listOf(GroupRow("Storage", storage), GroupRow("Engine", engine), GroupRow("Version", version)))
    }
}
