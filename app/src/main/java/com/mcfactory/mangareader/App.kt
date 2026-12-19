// APP · Root
// Holds the theme and accent color, provides `Style` to the whole tree and
// builds the main navigation. It is the only place that knows all the
// screens; screens do not know each other.

package com.mcfactory.mangareader

import android.app.UiModeManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.text.format.Formatter
import android.util.LruCache
import androidx.activity.compose.BackHandler
import androidx.activity.compose.LocalActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts.PickVisualMedia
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
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.coerceIn
import androidx.compose.ui.unit.dp
import androidx.core.view.WindowCompat
import com.mcfactory.mangareader.data.Chapter
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.data.newestFirst
import com.mcfactory.mangareader.native.Engine
import com.mcfactory.mangareader.ui.base.AccentPreset
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.StyleData
import com.mcfactory.mangareader.ui.blocks.FloatingTabBar
import com.mcfactory.mangareader.ui.blocks.TabItem
import com.mcfactory.mangareader.ui.screens.CreateScreen
import com.mcfactory.mangareader.ui.screens.LibraryScreen
import com.mcfactory.mangareader.ui.screens.MangaDraft
import com.mcfactory.mangareader.ui.screens.MangaFormScreen
import com.mcfactory.mangareader.ui.screens.MangaListScreen
import com.mcfactory.mangareader.ui.screens.MangaScreen
import com.mcfactory.mangareader.ui.screens.NewCover
import com.mcfactory.mangareader.ui.screens.PlaceholderScreen
import com.mcfactory.mangareader.ui.screens.SettingsScreen
import com.mcfactory.mangareader.ui.screens.ThemeMode
import java.io.IOException
import kotlin.random.Random
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.withContext

/**
 * Preferences that change live and are kept on the phone. Anything unknown or
 * broken in them gives the default.
 */
internal class AppSettings(private val prefs: SharedPreferences) {
    private var mode by mutableStateOf(
        ThemeMode.entries.find { it.name == prefs.getString("theme", null) } ?: ThemeMode.System,
    )
    private var color by mutableStateOf(readAccent())

    var themeMode: ThemeMode
        get() = mode
        set(value) {
            mode = value
            prefs.edit().putString("theme", value.name).apply()
        }

    var accent: AccentPreset
        get() = color
        set(value) {
            color = value
            prefs.edit()
                .putString("accent", value.id)
                .putString("color", value.picked?.let { "#%06X".format(it.toArgb() and 0xFFFFFF) })
                .apply()
        }

    private fun readAccent(): AccentPreset {
        val id = prefs.getString("accent", null)
        val hex = prefs.getString("color", null)
        if (id == "custom" && hex != null && Regex("#[0-9a-fA-F]{6}").matches(hex)) {
            return AccentPreset.custom(Color(0xFF000000 or hex.drop(1).toLong(16)))
        }
        return AccentPreset.all.find { it.id == id } ?: AccentPreset.Blue
    }
}

/** What Settings says about the library. */
private suspend fun storageText(context: Context): String {
    if (!Engine.open(context)) return "Storage not available"
    return try {
        "Only on this device · ${Formatter.formatShortFileSize(context, Engine.size())}"
    } catch (_: IOException) {
        "Storage not available"
    }
}

/** Every manga on the phone, newest first. Empty if the library cannot be used. */
private suspend fun loadMangas(context: Context): List<Manga> {
    if (!Engine.open(context)) return emptyList()
    return try {
        Engine.list("manga").values.mapNotNull(Manga::fromJson).newestFirst()
    } catch (_: IOException) {
        emptyList()
    }
}

/** Every chapter on the phone, of all the mangas. Empty if the library cannot be used. */
private suspend fun loadChapters(context: Context): List<Chapter> {
    if (!Engine.open(context)) return emptyList()
    return try {
        Engine.list("chapter").values.mapNotNull(Chapter::fromJson)
    } catch (_: IOException) {
        emptyList()
    }
}

/** Long side of a saved cover, in pixels. */
private const val COVER_SIDE = 1200

/** Saves a manga (a new one when `old` is null) with its cover, and gives it back. */
private suspend fun saveManga(old: Manga?, draft: MangaDraft): Manga {
    val now = System.currentTimeMillis()
    val id = old?.id ?: (now.toString(36) + Random.nextInt(1 shl 30).toString(36))
    val newCover = draft.newCover?.let { "cover-$id-${now.toString(36)}" }
    val cover = newCover ?: old?.cover.takeUnless { draft.removeCover }
    val manga = (old ?: Manga(id = id, title = "", created = now)).copy(title = draft.title, cover = cover, updated = now)
    try {
        if (newCover != null) Engine.putFile(newCover, draft.newCover.bytes)
        Engine.put("manga", id, manga.toJson())
    } catch (e: IOException) {
        if (newCover != null) deleteCover(newCover)
        throw e
    }
    // The record already points to the new cover; the old file can go.
    if (old?.cover != null && old.cover != cover) deleteCover(old.cover)
    return manga
}

/** A file that cannot be deleted only takes space; it is not a failure for the user. */
private suspend fun deleteCover(id: String) {
    try {
        Engine.deleteFile(id)
    } catch (_: IOException) {
    }
}

/** Covers read from disk when they are shown; the latest ones stay in memory. */
private class Covers {
    private val recent = object : LruCache<String, ImageBitmap>((Runtime.getRuntime().maxMemory() / 6).toInt()) {
        override fun sizeOf(key: String, value: ImageBitmap) = value.width * value.height * 4
    }

    /** Null without a cover or until it is read. */
    @Composable
    fun of(manga: Manga, size: DpSize): ImageBitmap? {
        val file = manga.cover ?: return null
        val (width, height) = with(LocalDensity.current) { size.width.roundToPx() to size.height.roundToPx() }
        val id = "$file $width $height"
        return key(id) {
            produceState(recent[id]) {
                if (value == null) value = read(file, width, height)?.also { recent.put(id, it) }
            }.value
        }
    }

    private suspend fun read(file: String, width: Int, height: Int) = try {
        Engine.image(file, width, height)?.asImageBitmap()
    } catch (_: IOException) {
        null
    }
}

/** Gives a function that opens Android's photo picker and waits for the choice; null if nothing was chosen. */
@Composable
private fun rememberPhotoPicker(): suspend () -> Uri? {
    val waiting = remember { arrayOfNulls<CompletableDeferred<Uri?>>(1) }
    val launcher = rememberLauncherForActivityResult(PickVisualMedia()) { waiting[0]?.complete(it) }
    return remember(launcher) {
        {
            val choice = CompletableDeferred<Uri?>()
            waiting[0] = choice
            launcher.launch(PickVisualMediaRequest(PickVisualMedia.ImageOnly))
            choice.await()
        }
    }
}

/** Steps inside the Create tab. */
private enum class CreateStep { Home, List, Form }

/** What the buttons of later requirements say for now. */
private const val SOON = "Coming in a later update."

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
    val accent = settings.accent.resolve(dark)
    val style = if (dark) StyleData.dark(accent, highContrast) else StyleData.light(accent, highContrast)

    SystemBars(dark)

    // Opens the library at the start and measures it again on every tab change.
    var storage by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(tab) { storage = storageText(context) }

    var chapters by remember { mutableStateOf<List<Chapter>>(emptyList()) }
    var saved by remember { mutableStateOf<List<Manga>?>(null) }
    LaunchedEffect(Unit) {
        chapters = loadChapters(context)
        saved = loadMangas(context)
    }
    // As the screens see them: with their chapters counted.
    val mangas = remember(saved, chapters) {
        val counts = chapters.groupingBy { it.mangaId }.eachCount()
        saved?.map { it.copy(chapters = counts[it.id] ?: 0) }
    }
    val covers = remember { Covers() }
    val pickPhoto = rememberPhotoPicker()

    var step by rememberSaveable { mutableStateOf(CreateStep.Home) }
    var editing by rememberSaveable { mutableStateOf<String?>(null) }
    var notice by rememberSaveable { mutableStateOf<String?>(null) }

    // The manga whose view is open, over the tab it was opened from.
    var openId by rememberSaveable { mutableStateOf<String?>(null) }
    var openEditing by rememberSaveable { mutableStateOf(false) }
    var openNotice by rememberSaveable { mutableStateOf<String?>(null) }
    val open = mangas?.find { it.id == openId }

    fun openManga(id: String?) {
        openId = id
        openEditing = false
        openNotice = null
    }

    fun openTab(index: Int) {
        openManga(null)
        if (index == 2 && tab != 2) {
            step = CreateStep.Home
            notice = null
        }
        tab = index
    }

    fun openStep(next: CreateStep, manga: Manga? = null) {
        step = next
        editing = manga?.id
        notice = null
    }

    fun back() = when {
        openEditing -> openEditing = false
        openId != null -> openManga(null)
        tab != 2 || step == CreateStep.Home -> openTab(0)
        step == CreateStep.Form && editing != null -> openStep(CreateStep.List)
        else -> openStep(CreateStep.Home)
    }
    BackHandler(enabled = tab != 0 || openId != null) { back() }

    /** Not cancelled halfway if the user leaves the form. */
    suspend fun save(old: Manga?, draft: MangaDraft) = withContext(NonCancellable) {
        val manga = saveManga(old, draft)
        saved = (saved.orEmpty().filter { it.id != manga.id } + manga).newestFirst()
        when {
            openEditing -> {
                openEditing = false
                openNotice = "Changes saved"
            }
            // The user left the form while it was saving.
            tab != 2 || step != CreateStep.Form || openId != null -> {}
            else -> {
                openStep(CreateStep.Home)
                if (old == null) openManga(manga.id) else notice = "Changes saved"
            }
        }
    }

    val density = LocalDensity.current
    suspend fun pickCover(size: DpSize): NewCover? {
        val photo = pickPhoto() ?: return null
        val bytes = Engine.shrinkImage(context, photo, COVER_SIDE)
        val (width, height) = with(density) { size.width.roundToPx() to size.height.roundToPx() }
        val image = Engine.image(bytes, width, height) ?: throw IOException("Cannot show the cover")
        return NewCover(bytes, image.asImageBitmap())
    }

    val version = remember { context.packageManager.getPackageInfo(context.packageName, 0).versionName.orEmpty() }
    val bottom = WindowInsets.safeDrawing.asPaddingValues().calculateBottomPadding()

    // The Library keeps its search and position while a manga is open.
    val places = rememberSaveableStateHolder()

    CompositionLocalProvider(LocalStyle provides style) {
        Box(Modifier.fillMaxSize().background(style.bg)) {
            if (open != null && openEditing) {
                MangaFormScreen(
                    manga = open,
                    cover = { manga, size -> covers.of(manga, size) },
                    onPickCover = ::pickCover,
                    onSave = { save(open, it) },
                    onBack = ::back,
                )
            } else if (open != null) {
                MangaScreen(
                    manga = open,
                    chapters = chapters.filter { it.mangaId == open.id },
                    cover = { manga, size -> covers.of(manga, size) },
                    notice = openNotice,
                    onBack = ::back,
                    onEdit = {
                        openEditing = true
                        openNotice = null
                    },
                    // R6, R5, R6 and R9.
                    onContinue = { openNotice = SOON },
                    onCreateChapter = { openNotice = SOON },
                    onOpenChapter = { openNotice = SOON },
                    onEditChapter = { openNotice = SOON },
                )
            } else when (tab) {
                0 -> places.SaveableStateProvider("library") {
                    LibraryScreen(
                        mangas = mangas,
                        cover = { manga, size -> covers.of(manga, size) },
                        onAdd = { openTab(2) },
                        onOpenManga = { openManga(it.id) },
                    )
                }
                1 -> PlaceholderScreen("Home", "Continue reading and recents will appear here.")
                2 -> when (step) {
                    CreateStep.Home -> CreateScreen(
                        notice = notice,
                        onCreate = { openStep(CreateStep.Form) },
                        onEdit = { openStep(CreateStep.List) },
                    )
                    CreateStep.List -> MangaListScreen(
                        mangas = mangas.orEmpty(),
                        cover = { manga, size -> covers.of(manga, size) },
                        onPick = { openStep(CreateStep.Form, it) },
                        onBack = ::back,
                    )
                    CreateStep.Form -> {
                        val manga = mangas?.find { it.id == editing }
                        // After Android closed the app, the manga is not read yet.
                        if (editing == null || manga != null) {
                            MangaFormScreen(
                                manga = manga,
                                cover = { it, size -> covers.of(it, size) },
                                onPickCover = ::pickCover,
                                onSave = { save(manga, it) },
                                onBack = ::back,
                                onOpenChapters = manga?.let {
                                    {
                                        openStep(CreateStep.List)
                                        openManga(it.id)
                                    }
                                },
                            )
                        }
                    }
                }
                3 -> SettingsScreen(
                    themeMode = settings.themeMode,
                    onThemeMode = { settings.themeMode = it },
                    accent = settings.accent,
                    onAccent = { settings.accent = it },
                    storage = storage,
                    engine = remember { Engine.version()?.let { "Rust $it" } ?: "Not available" },
                    version = version,
                )
            }
            FloatingTabBar(
                items = tabs,
                index = tab,
                onChanged = ::openTab,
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
