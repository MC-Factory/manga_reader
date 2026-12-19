// BASE · Style
// Single source of colors, sizes, radii, spacing and typography.
// Blocks read from here with `LocalStyle.current`. If nothing provides a
// style above, the default light one is used, so a block works on its own.

package com.mcfactory.mangareader.ui.base

import androidx.compose.runtime.Immutable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp

/** Available accent colors (light and dark variants). */
@Immutable
class AccentPreset private constructor(
    val id: String,
    val name: String,
    val light: Color,
    val dark: Color,
    /** The exact color chosen by the user; null in the presets. */
    val picked: Color? = null,
) {
    fun resolve(dark: Boolean): Color = if (dark) this.dark else light

    companion object {
        val Blue = AccentPreset("blue", "Blue", Color(0xFF007AFF), Color(0xFF0A84FF))
        val Pink = AccentPreset("pink", "Pink", Color(0xFFFF2D55), Color(0xFFFF375F))
        val Green = AccentPreset("green", "Green", Color(0xFF28A745), Color(0xFF30D158))
        val Orange = AccentPreset("orange", "Orange", Color(0xFFF57C00), Color(0xFFFF9F0A))
        val Purple = AccentPreset("purple", "Purple", Color(0xFFAF52DE), Color(0xFFBF5AF2))
        val Mono = AccentPreset("mono", "Monochrome", Color(0xFF111113), Color(0xFFF5F5F7))

        val all = listOf(Blue, Pink, Green, Orange, Purple, Mono)

        /**
         * Free color. If it is almost the same as the surface of a theme, it
         * is adjusted a little in that theme so it stays visible.
         */
        fun custom(color: Color) = AccentPreset(
            id = "custom",
            name = "Custom color",
            light = visible(color, StyleData.light().surface, Color.Black),
            dark = visible(color, StyleData.dark().surface, Color.White),
            picked = color,
        )

        private fun visible(color: Color, surface: Color, toward: Color): Color {
            var result = color
            var step = 1
            while (contrast(result, surface) < 1.5f && step <= 50) {
                result = lerp(color, toward, step * 0.02f)
                step++
            }
            return result
        }

        private fun contrast(a: Color, b: Color): Float {
            val x = a.luminance() + 0.05f
            val y = b.luminance() + 0.05f
            return if (x > y) x / y else y / x
        }
    }
}

@Immutable
data class StyleData(
    val isDark: Boolean,
    val bg: Color,
    val fg: Color,
    val muted: Color,
    val surface: Color,
    val line: Color,
    val track: Color,
    val accent: Color,
) {
    /** Text and icons on the accent color: black or white depending on contrast. */
    val onAccent: Color get() = if (accent.luminance() > 0.32f) Color(0xFF111113) else Color.White

    /** Soft fill for "active" states without the accent color. */
    val soft: Color get() = if (isDark) Color(0x24FFFFFF) else Color(0x12000000)

    // ---- Sizes ----
    val tap get() = 44.dp // minimum touch target
    val rSmall get() = 12.dp
    val rMedium get() = 20.dp
    val rLarge get() = 26.dp

    // ---- Spacing ----
    val s1 get() = 4.dp
    val s2 get() = 8.dp
    val s3 get() = 12.dp
    val s4 get() = 16.dp
    val s5 get() = 24.dp
    val s6 get() = 32.dp

    // ---- Typography ----
    val largeTitle get() = TextStyle(color = fg, fontSize = 34.sp, fontWeight = FontWeight.Bold, letterSpacing = (-0.6).sp, lineHeight = 1.15.em)
    val title get() = TextStyle(color = fg, fontSize = 26.sp, fontWeight = FontWeight.Bold, letterSpacing = (-0.4).sp, lineHeight = 1.15.em)
    val body get() = TextStyle(color = fg, fontSize = 16.sp, fontWeight = FontWeight.Normal, lineHeight = 1.3.em)
    val bodyStrong get() = body.copy(fontWeight = FontWeight.SemiBold)
    val label get() = TextStyle(color = fg, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
    val section get() = TextStyle(color = muted, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
    val caption get() = TextStyle(color = muted, fontSize = 13.sp, fontWeight = FontWeight.Normal, lineHeight = 1.3.em)

    companion object {
        /** With `highContrast` the thin line uses the text color. */
        fun light(accent: Color = Color(0xFF007AFF), highContrast: Boolean = false) = StyleData(
            isDark = false,
            bg = Color(0xFFFFFFFF),
            fg = Color(0xFF111113),
            muted = Color(0xFF6C6C72),
            surface = Color(0xFFF2F2F7),
            line = if (highContrast) Color(0xFF111113) else Color(0x0F000000),
            track = Color(0x14000000),
            accent = accent,
        )

        fun dark(accent: Color = Color(0xFF0A84FF), highContrast: Boolean = false) = StyleData(
            isDark = true,
            bg = Color(0xFF000000),
            fg = Color(0xFFF5F5F7),
            muted = Color(0xFF98989F),
            surface = Color(0xFF1C1C1E),
            line = if (highContrast) Color(0xFFF5F5F7) else Color(0x14FFFFFF),
            track = Color(0x24FFFFFF),
            accent = accent,
        )
    }
}

/** Makes a style available to everything below it. */
val LocalStyle = staticCompositionLocalOf { StyleData.light() }
