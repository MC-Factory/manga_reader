// APP · Root
// Holds the theme and accent color, provides `Style` to the whole tree and
// builds the main navigation. It is the only place that knows all the
// screens; screens do not know each other.

package com.mcfactory.mangareader

import android.app.UiModeManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.text.format.Formatter
import android.util.LruCache
import android.view.WindowManager
import androidx.activity.compose.BackHandler
import androidx.activity.compose.LocalActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContract
import androidx.activity.result.contract.ActivityResultContracts.OpenDocument
import androidx.activity.result.contract.ActivityResultContracts.OpenMultipleDocuments
import androidx.activity.result.contract.ActivityResultContracts.PickVisualMedia
import androidx.compose.foundation.background
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.areNavigationBarsVisible
import androidx.compose.foundation.layout.areStatusBarsVisible
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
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
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LifecycleEventEffect
import com.mcfactory.mangareader.data.Chapter
import com.mcfactory.mangareader.data.ChapterDraft
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.data.continueAt
import com.mcfactory.mangareader.data.newestFirst
import com.mcfactory.mangareader.data.nextNumber
import com.mcfactory.mangareader.data.startPage
import com.mcfactory.mangareader.native.Engine
import com.mcfactory.mangareader.ui.base.AccentPreset
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.StyleData
import com.mcfactory.mangareader.ui.blocks.FloatingTabBar
import com.mcfactory.mangareader.ui.blocks.TabItem
import com.mcfactory.mangareader.ui.screens.ChapterFormScreen
import com.mcfactory.mangareader.ui.screens.CreateScreen
import com.mcfactory.mangareader.ui.screens.LibraryScreen
import com.mcfactory.mangareader.ui.screens.MangaDraft
import com.mcfactory.mangareader.ui.screens.MangaFormScreen
import com.mcfactory.mangareader.ui.screens.MangaListScreen
import com.mcfactory.mangareader.ui.screens.MangaScreen
import com.mcfactory.mangareader.ui.screens.NewCover
import com.mcfactory.mangareader.ui.screens.PagesSource
import com.mcfactory.mangareader.ui.screens.PlaceholderScreen
import com.mcfactory.mangareader.ui.screens.ReaderMode
import com.mcfactory.mangareader.ui.screens.ReaderScreen
import com.mcfactory.mangareader.ui.screens.SettingsScreen
import com.mcfactory.mangareader.ui.screens.ThemeMode
import java.io.IOException
import kotlin.random.Random
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Job
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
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
    private var reader by mutableStateOf(
        ReaderMode.entries.find { it.name == prefs.getString("reader", null) } ?: ReaderMode.Manga,
    )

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

    /** The same for all the mangas. */
    var readerMode: ReaderMode
        get() = reader
        set(value) {
            reader = value
            prefs.edit().putString("reader", value.name).apply()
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

private fun newId(): String = System.currentTimeMillis().toString(36) + Random.nextInt(1 shl 30).toString(36)

/**
 * Saves a manga (a new one when `old` is null) and gives it back. Without
 * `coverBytes` the current cover stays, unless `removeCover`.
 */
private suspend fun saveManga(old: Manga?, title: String, coverBytes: ByteArray?, removeCover: Boolean = false): Manga {
    val now = System.currentTimeMillis()
    val id = old?.id ?: newId()
    val newCover = coverBytes?.let { "cover-$id-${now.toString(36)}" }
    val cover = newCover ?: old?.cover.takeUnless { removeCover }
    val manga = (old ?: Manga(id = id, title = "", created = now)).copy(title = title, cover = cover, updated = now)
    try {
        if (newCover != null) Engine.putFile(newCover, coverBytes)
        Engine.put("manga", id, manga.toJson())
    } catch (e: IOException) {
        if (newCover != null) deleteFile(newCover)
        throw e
    }
    // The record already points to the new cover; the old file can go.
    if (old?.cover != null && old.cover != cover) deleteFile(old.cover)
    return manga
}

/** A file that cannot be deleted only takes space; it is not a failure for the user. */
private suspend fun deleteFile(id: String) {
    try {
        Engine.deleteFile(id)
    } catch (_: IOException) {
    }
}

/**
 * Saves a chapter with the pages of a draft and gives it back. With `old` it
 * takes its place, in one write, and then the old pages are deleted.
 */
private suspend fun saveChapter(mangaId: String, old: Chapter?, draftId: String, draft: ChapterDraft): Chapter {
    val now = System.currentTimeMillis()
    val id = old?.id ?: newId()
    val chapter = Chapter(
        id = id,
        mangaId = mangaId,
        number = draft.number,
        title = draft.title,
        pages = Engine.saveDraft(draftId, "$id-${now.toString(36)}", draft.pages),
        created = now,
    )
    try {
        Engine.put("chapter", id, chapter.toJson())
    } catch (e: IOException) {
        chapter.pages.forEach { deleteFile(it) }
        throw e
    }
    old?.pages?.forEach { deleteFile(it) }
    return chapter
}

/** Also when the form is gone. What cannot be deleted goes when the library is opened again. */
private suspend fun discardDraft(id: String) = withContext(NonCancellable) {
    try {
        Engine.discardDraft(id)
    } catch (_: IOException) {
    }
}

/** A page for the reader, which keeps it only while it needs it. Null if it cannot be read. */
private suspend fun readPage(file: String, width: Int, height: Int): ImageBitmap? = try {
    Engine.page(file, width, height)?.asImageBitmap()?.apply { prepareToDraw() }
} catch (_: IOException) {
    null
}

/** Width / height of each page; null for the ones that cannot be read. */
private suspend fun pageRatios(files: List<String>): List<Float?> = try {
    Engine.imageSizes(files).map { size -> size?.let { it.width / it.height.toFloat() } }
} catch (_: IOException) {
    files.map { null }
}

/** Covers and pages read from disk when they are shown; the latest ones stay in memory. */
private class Pictures {
    private val recent = object : LruCache<String, ImageBitmap>((Runtime.getRuntime().maxMemory() / 6).toInt()) {
        override fun sizeOf(key: String, value: ImageBitmap) = value.width * value.height * 4
    }

    /** Null without a cover or until it is read. */
    @Composable
    fun cover(manga: Manga, size: DpSize): ImageBitmap? {
        val file = manga.cover ?: return null
        return picture(file, size) { width, height -> Engine.image(file, width, height) }
    }

    /** A page of a draft; null until it is read. */
    @Composable
    fun page(draft: String, page: String, size: DpSize): ImageBitmap? =
        picture("$draft/$page", size) { width, height -> Engine.draftImage(draft, page, width, height) }

    @Composable
    private fun picture(name: String, size: DpSize, read: suspend (Int, Int) -> Bitmap?): ImageBitmap? {
        val (width, height) = with(LocalDensity.current) { size.width.roundToPx() to size.height.roundToPx() }
        val id = "$name $width $height"
        return key(id) {
            produceState(recent[id]) {
                if (value != null) return@produceState
                value = try {
                    read(width, height)?.asImageBitmap()?.also { recent.put(id, it) }
                } catch (_: IOException) {
                    null
                }
            }.value
        }
    }
}

/** Gives a function that opens one of Android's pickers and waits for the choice. */
@Composable
private fun <I, O> rememberPicker(picker: ActivityResultContract<I, O>): suspend (I) -> O {
    val waiting = remember { arrayOfNulls<CompletableDeferred<O>>(1) }
    val launcher = rememberLauncherForActivityResult(picker) { waiting[0]?.complete(it) }
    return remember(launcher) {
        { input ->
            val choice = CompletableDeferred<O>()
            waiting[0] = choice
            launcher.launch(input)
            choice.await()
        }
    }
}

/** The image types the engine reads. */
private val imageTypes = arrayOf("image/jpeg", "image/png", "image/webp", "image/gif")

/** Steps inside the Create tab. */
private enum class CreateStep { Home, List, Form }

/** How long after turning a page the place is saved, in milliseconds. */
private const val PROGRESS_DELAY = 600L

/** How long the system bars stay over the reader, in milliseconds. */
private const val BARS_TIME = 3000L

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
    val pictures = remember { Pictures() }
    val pickPhoto = rememberPicker(PickVisualMedia())
    val pickImages = rememberPicker(OpenMultipleDocuments())
    val pickFile = rememberPicker(OpenDocument())
    val scope = rememberCoroutineScope()

    var step by rememberSaveable { mutableStateOf(CreateStep.Home) }
    var editing by rememberSaveable { mutableStateOf<String?>(null) }
    var notice by rememberSaveable { mutableStateOf<String?>(null) }

    // The manga whose view is open, over the tab it was opened from.
    var openId by rememberSaveable { mutableStateOf<String?>(null) }
    var openEditing by rememberSaveable { mutableStateOf(false) }
    var openNotice by rememberSaveable { mutableStateOf<String?>(null) }
    val open = mangas?.find { it.id == openId }

    // The New chapter form, over the view of the manga, and the draft with its
    // pages. Not kept if Android closes the app: the engine drops the drafts.
    var creating by remember { mutableStateOf(false) }
    var draftId by remember { mutableStateOf<String?>(null) }
    var savingChapter by remember { mutableStateOf(false) }

    // Number of the chapter open in the reader, over the view of the manga.
    var reading by rememberSaveable { mutableStateOf<Int?>(null) }
    val openChapters = chapters.filter { it.mangaId == openId }
    val readingChapter = openChapters.find { it.number == reading }
    val inReader = open != null && readingChapter != null

    SystemBars(dark || inReader)
    if (inReader) FullScreen()

    // The manga whose place is not written yet.
    var unsaved by remember { mutableStateOf<String?>(null) }
    val progressJob = remember { arrayOfNulls<Job>(1) }
    val progressLock = remember { Mutex() }

    suspend fun saveProgress() = withContext(NonCancellable) {
        // One at a time, so the last one written is the newest.
        progressLock.withLock {
            val manga = saved?.find { it.id == unsaved } ?: return@withLock
            unsaved = null
            try {
                Engine.put("manga", manga.id, manga.toJson())
            } catch (_: IOException) {
                // Reading goes on; the next page saves the place again.
            }
        }
    }

    /** Remembers the place at once and writes it shortly after, not on every page. */
    fun progress(id: String, chapter: Chapter, page: Int) {
        val manga = saved?.find { it.id == id } ?: return
        reading = chapter.number
        if (manga.current == chapter.number && manga.page == page) return
        saved = saved?.map { if (it.id == id) it.copy(current = chapter.number, page = page) else it }
        unsaved = id
        progressJob[0]?.cancel()
        progressJob[0] = scope.launch {
            delay(PROGRESS_DELAY)
            saveProgress()
        }
    }

    fun saveProgressNow() {
        progressJob[0]?.cancel()
        scope.launch { saveProgress() }
    }
    LifecycleEventEffect(Lifecycle.Event.ON_STOP) { saveProgressNow() }

    fun openReader(chapter: Chapter) {
        reading = chapter.number
        openNotice = null
    }

    fun closeReader() {
        reading = null
        saveProgressNow()
    }

    fun closeChapterForm() {
        val left = draftId
        creating = false
        draftId = null
        if (left != null && !savingChapter) scope.launch { discardDraft(left) }
    }

    fun openManga(id: String?) {
        closeChapterForm()
        openId = id
        reading = null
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
        reading != null -> closeReader()
        creating -> closeChapterForm()
        openEditing -> openEditing = false
        openId != null -> openManga(null)
        tab != 2 || step == CreateStep.Home -> openTab(0)
        step == CreateStep.Form && editing != null -> openStep(CreateStep.List)
        else -> openStep(CreateStep.Home)
    }
    BackHandler(enabled = tab != 0 || openId != null) { back() }

    /** Not cancelled halfway if the user leaves the form. */
    suspend fun save(old: Manga?, draft: MangaDraft) = withContext(NonCancellable) {
        val manga = saveManga(old, draft.title, draft.newCover?.bytes, draft.removeCover)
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
        val photo = pickPhoto(PickVisualMediaRequest(PickVisualMedia.ImageOnly)) ?: return null
        val bytes = Engine.shrinkImage(context, photo, COVER_SIDE)
        val (width, height) = with(density) { size.width.roundToPx() to size.height.roundToPx() }
        val image = Engine.image(bytes, width, height) ?: throw IOException("Cannot show the cover")
        return NewCover(bytes, image.asImageBitmap())
    }

    /** Puts what the user picked in a new draft, in place of the one there was. */
    suspend fun readPages(label: String, read: suspend (String) -> List<String>): PagesSource? {
        val next = newId()
        var kept = false
        try {
            val pages = read(next)
            // The user left the form in the meantime.
            if (!creating) return null
            if (pages.isNotEmpty()) {
                val previous = draftId
                draftId = next
                kept = true
                if (previous != null) discardDraft(previous)
            }
            return PagesSource(label, pages)
        } finally {
            if (!kept) discardDraft(next)
        }
    }

    suspend fun pickPageImages(): PagesSource? {
        val images = pickImages(imageTypes)
        if (images.isEmpty()) return null
        val label = if (images.size == 1) "1 image" else "${images.size} images"
        return readPages(label) { Engine.draftFromImages(context, it, images) }
    }

    suspend fun pickPageZip(): PagesSource? {
        // Any type: Android often does not know the one of a CBZ.
        val file = pickFile(arrayOf("*/*")) ?: return null
        return readPages(Engine.fileName(context, file)) { Engine.draftFromZip(context, it, file) }
    }

    suspend fun useAsCover(manga: Manga, page: String) = withContext(NonCancellable) {
        val bytes = Engine.shrinkDraftPage(draftId ?: throw IOException("No draft"), page, COVER_SIDE)
        val changed = saveManga(manga, manga.title, bytes)
        saved = (saved.orEmpty().filter { it.id != changed.id } + changed).newestFirst()
    }

    /** Not cancelled halfway if the user leaves the form. */
    suspend fun saveNewChapter(manga: Manga, draft: ChapterDraft) = withContext(NonCancellable) {
        val id = draftId ?: throw IOException("No draft")
        val old = chapters.find { it.mangaId == manga.id && it.number == draft.number }
        savingChapter = true
        try {
            val chapter = saveChapter(manga.id, old, id, draft)
            chapters = chapters.filter { it.id != chapter.id } + chapter
            if (draftId == id) {
                draftId = null
                creating = false
                openNotice = "Chapter ${chapter.number} saved"
            }
        } catch (e: IOException) {
            // The user left the form while it was saving.
            if (draftId != id) discardDraft(id)
            throw e
        } finally {
            savingChapter = false
        }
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
                    cover = { manga, size -> pictures.cover(manga, size) },
                    onPickCover = ::pickCover,
                    onSave = { save(open, it) },
                    onBack = ::back,
                )
            } else if (open != null && readingChapter != null) {
                ReaderScreen(
                    title = open.title,
                    chapters = openChapters,
                    chapter = readingChapter.number,
                    page = readingChapter.startPage(open),
                    mode = settings.readerMode,
                    loadPage = ::readPage,
                    loadRatios = ::pageRatios,
                    onMode = { settings.readerMode = it },
                    onProgress = { chapter, page -> progress(open.id, chapter, page) },
                    onBack = ::back,
                )
            } else if (open != null && creating) {
                ChapterFormScreen(
                    mangaTitle = open.title,
                    taken = openChapters.map { it.number }.toSet(),
                    suggested = openChapters.nextNumber(),
                    thumb = { page, size -> draftId?.let { pictures.page(it, page, size) } },
                    onPickImages = ::pickPageImages,
                    onPickZip = ::pickPageZip,
                    onUseAsCover = { useAsCover(open, it) },
                    onSave = { saveNewChapter(open, it) },
                    onBack = ::back,
                )
            } else if (open != null) {
                MangaScreen(
                    manga = open,
                    chapters = openChapters,
                    cover = { manga, size -> pictures.cover(manga, size) },
                    notice = openNotice,
                    onBack = ::back,
                    onEdit = {
                        openEditing = true
                        openNotice = null
                    },
                    onContinue = {
                        val number = openChapters.continueAt(open)
                        openChapters.find { it.number == number }?.let(::openReader)
                    },
                    onCreateChapter = {
                        creating = true
                        openNotice = null
                    },
                    onOpenChapter = ::openReader,
                    // R9.
                    onEditChapter = { openNotice = SOON },
                )
            } else when (tab) {
                0 -> places.SaveableStateProvider("library") {
                    LibraryScreen(
                        mangas = mangas,
                        cover = { manga, size -> pictures.cover(manga, size) },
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
                        cover = { manga, size -> pictures.cover(manga, size) },
                        onPick = { openStep(CreateStep.Form, it) },
                        onBack = ::back,
                    )
                    CreateStep.Form -> {
                        val manga = mangas?.find { it.id == editing }
                        // After Android closed the app, the manga is not read yet.
                        if (editing == null || manga != null) {
                            MangaFormScreen(
                                manga = manga,
                                cover = { it, size -> pictures.cover(it, size) },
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
            if (!inReader) {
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
}

/**
 * Hides the system bars, which come back for a moment with a swipe from the
 * edge, and keeps the screen on.
 */
@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun FullScreen() {
    val window = LocalActivity.current?.window ?: return
    DisposableEffect(window) {
        val bars = WindowCompat.getInsetsController(window, window.decorView)
        // The other behavior gives the back gesture to the page.
        bars.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_DEFAULT
        bars.hide(WindowInsetsCompat.Type.systemBars())
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        onDispose {
            bars.show(WindowInsetsCompat.Type.systemBars())
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }
    val visible = WindowInsets.areStatusBarsVisible || WindowInsets.areNavigationBarsVisible
    LaunchedEffect(visible) {
        if (!visible) return@LaunchedEffect
        delay(BARS_TIME)
        WindowCompat.getInsetsController(window, window.decorView).hide(WindowInsetsCompat.Type.systemBars())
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
