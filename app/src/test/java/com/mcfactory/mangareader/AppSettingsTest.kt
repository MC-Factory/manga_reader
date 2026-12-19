package com.mcfactory.mangareader

import android.content.SharedPreferences
import androidx.compose.ui.graphics.Color
import com.mcfactory.mangareader.ui.base.AccentPreset
import com.mcfactory.mangareader.ui.screens.ReaderMode
import com.mcfactory.mangareader.ui.screens.ThemeMode
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Test

class AppSettingsTest {
    private val prefs = FakePreferences()

    /** The settings as they come back after closing the app. */
    private fun reopened() = AppSettings(prefs)

    @Test
    fun startsWithTheDefaults() {
        assertEquals(ThemeMode.System, reopened().themeMode)
        assertSame(AccentPreset.Blue, reopened().accent)
        assertEquals(ReaderMode.Manga, reopened().readerMode)
    }

    @Test
    fun theReadingModeIsKept() {
        for (mode in ReaderMode.entries) {
            AppSettings(prefs).readerMode = mode
            assertEquals(mode, reopened().readerMode)
        }
        prefs.values["reader"] = "Sideways"
        assertEquals(ReaderMode.Manga, reopened().readerMode)
    }

    @Test
    fun themeAndAccentAreKept() {
        for (mode in ThemeMode.entries) {
            AppSettings(prefs).themeMode = mode
            assertEquals(mode, reopened().themeMode)
        }
        for (preset in AccentPreset.all) {
            AppSettings(prefs).accent = preset
            assertSame(preset, reopened().accent)
        }
    }

    @Test
    fun freeColorKeepsItsHex() {
        for (hex in listOf(0xFF000000, 0xFFFFFFFF, 0xFF00000A, 0xFF12AB9F, 0xFFF2F2F7)) {
            AppSettings(prefs).accent = AccentPreset.custom(Color(hex))
            assertEquals("#%06X".format(hex and 0xFFFFFF), prefs.values["color"])
            val accent = reopened().accent
            assertEquals("custom", accent.id)
            assertEquals(Color(hex), accent.picked)
        }
    }

    @Test
    fun goingBackToAPresetForgetsTheFreeColor() {
        AppSettings(prefs).accent = AccentPreset.custom(Color(0xFF12AB9F))
        AppSettings(prefs).accent = AccentPreset.Green
        assertNull(prefs.values["color"])
        assertSame(AccentPreset.Green, reopened().accent)
    }

    @Test
    fun brokenValuesGiveTheDefaults() {
        prefs.values["theme"] = "Sepia"
        prefs.values["accent"] = "gold"
        assertEquals(ThemeMode.System, reopened().themeMode)
        assertSame(AccentPreset.Blue, reopened().accent)

        prefs.values["accent"] = "custom"
        for (color in listOf(null, "", "#12AB9", "12AB9F", "#12AB9G", "#FF12AB9F")) {
            prefs.values["color"] = color
            assertSame("$color", AccentPreset.Blue, reopened().accent)
        }
    }

    @Test
    fun freeColorLikeTheBackgroundIsAdjustedOnlyInThatTheme() {
        val white = AccentPreset.custom(Color.White)
        assertNotEquals(Color.White, white.resolve(dark = false))
        assertEquals(Color.White, white.resolve(dark = true))
        assertEquals(Color.White, white.picked)
    }
}

/** Preferences in memory; only texts, which is all the app stores. */
private class FakePreferences : SharedPreferences {
    val values = mutableMapOf<String, String?>()

    override fun getString(key: String, default: String?) = values[key] ?: default
    override fun getAll(): Map<String, *> = values
    override fun contains(key: String) = values[key] != null
    override fun edit(): SharedPreferences.Editor = Editor()

    override fun getStringSet(key: String, default: Set<String>?) = throw UnsupportedOperationException()
    override fun getInt(key: String, default: Int) = throw UnsupportedOperationException()
    override fun getLong(key: String, default: Long) = throw UnsupportedOperationException()
    override fun getFloat(key: String, default: Float) = throw UnsupportedOperationException()
    override fun getBoolean(key: String, default: Boolean) = throw UnsupportedOperationException()
    override fun registerOnSharedPreferenceChangeListener(l: SharedPreferences.OnSharedPreferenceChangeListener) = Unit
    override fun unregisterOnSharedPreferenceChangeListener(l: SharedPreferences.OnSharedPreferenceChangeListener) = Unit

    private inner class Editor : SharedPreferences.Editor {
        private val changes = mutableMapOf<String, String?>()

        override fun putString(key: String, value: String?) = apply { changes[key] = value }
        override fun remove(key: String) = apply { changes[key] = null }
        override fun apply() = values.putAll(changes)
        override fun commit() = true.also { apply() }

        override fun clear() = throw UnsupportedOperationException()
        override fun putStringSet(key: String, value: Set<String>?) = throw UnsupportedOperationException()
        override fun putInt(key: String, value: Int) = throw UnsupportedOperationException()
        override fun putLong(key: String, value: Long) = throw UnsupportedOperationException()
        override fun putFloat(key: String, value: Float) = throw UnsupportedOperationException()
        override fun putBoolean(key: String, value: Boolean) = throw UnsupportedOperationException()
    }
}
