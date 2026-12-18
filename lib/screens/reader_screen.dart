// SCREEN · Reader
// Composes blocks: Hideable, Surface, CircleIconButton, ProgressLine,
// Segmented.
// A chapter full screen with floating controls, in three modes: Manga
// (right to left), Western (left to right) and Scroll (one page below the
// other). Going past the last page opens the next chapter.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../base/style.dart';
import '../blocks/circle_icon_button.dart';
import '../blocks/hideable.dart';
import '../blocks/progress_line.dart';
import '../blocks/segmented.dart';
import '../blocks/surface.dart';
import '../data/chapter.dart';

enum ReaderMode {
  manga('Manga'),
  western('Western'),
  scroll('Scroll');

  const ReaderMode(this.label);
  final String label;
}

/// Reads the bytes of a page image from storage.
typedef PageLoader = Future<Uint8List?> Function(String fileId);

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.title,
    required this.chapters,
    required this.chapter,
    this.page = 0,
    required this.mode,
    required this.loadPage,
    required this.onMode,
    required this.onProgress,
    required this.onBack,
  });

  /// Manga title, shown in the top bar.
  final String title;

  /// Chapters of the manga, in any order.
  final List<Chapter> chapters;

  /// Number of the chapter to open, and the page (0 = first).
  final int chapter;
  final int page;

  final ReaderMode mode;
  final PageLoader loadPage;
  final ValueChanged<ReaderMode> onMode;

  /// Called when the visible chapter or page changes.
  final void Function(Chapter chapter, int page) onProgress;
  final VoidCallback onBack;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  /// The page sits on black in both themes, like a photo viewer.
  static const _black = Color(0xFF000000);

  /// How far to pull past the edge to change chapter.
  static const _pull = 48.0;

  late final List<Chapter> _list = [...widget.chapters]..sort((a, b) => a.number.compareTo(b.number));
  late int _ch = _indexOf(widget.chapter);
  late int _page = widget.page.clamp(0, _count == 0 ? 0 : _count - 1);

  bool _controls = true;
  String? _announce;
  Timer? _announceTimer;

  /// Changes whenever the pages are laid out again (chapter or mode).
  int _view = 0;
  PageController? _pager;

  /// Page at the top of the Scroll list when it was built.
  int _scrollStart = 0;
  final _centerKey = GlobalKey();
  final _pageKeys = <int, GlobalKey>{};

  /// Width / height of the pages already seen, so a page that comes back
  /// into the Scroll list has its height before it is decoded again.
  final _aspects = <String, double>{};

  // Edge state of the current drag.
  bool _atStart = false;
  bool _atEnd = false;
  double _over = 0;
  bool _tracking = false;

  Chapter get _chapter => _list[_ch];
  int get _count => _list.isEmpty ? 0 : _chapter.pages.length;
  bool get _paged => widget.mode != ReaderMode.scroll;

  int _indexOf(int number) {
    final i = _list.indexWhere((c) => c.number == number);
    return i < 0 ? 0 : i;
  }

  @override
  void initState() {
    super.initState();
    _layout();
    WidgetsBinding.instance.addPostFrameCallback((_) => _report());
  }

  @override
  void didUpdateWidget(ReaderScreen old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode) _layout();
  }

  @override
  void dispose() {
    _announceTimer?.cancel();
    _pager?.dispose();
    super.dispose();
  }

  /// Builds the pages again, starting at [_page].
  void _layout() {
    _pager?.dispose();
    _pager = PageController(initialPage: _page);
    _scrollStart = _page;
    _pageKeys.clear();
    _view++;
  }

  void _report() {
    if (mounted && _list.isNotEmpty) widget.onProgress(_chapter, _page);
  }

  void _say(String text) {
    _announceTimer?.cancel();
    setState(() {
      _announce = text;
      _controls = true;
    });
    _announceTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _announce = null);
    });
  }

  void _setPage(int page) {
    if (page == _page) return;
    setState(() => _page = page);
    _report();
  }

  /// One page forward (1) or back (-1); past the edges changes chapter.
  void _step(int delta) {
    final target = _page + delta;
    if (target < 0 || target >= _count) return _changeChapter(delta);
    _pager?.animateToPage(target, duration: motion(context, 250), curve: Curves.easeOutCubic);
  }

  void _changeChapter(int delta) {
    final target = _ch + delta;
    if (target < 0 || target >= _list.length) {
      _say(delta > 0 ? 'Last chapter' : 'First chapter');
      return;
    }
    setState(() {
      _ch = target;
      _page = delta > 0 ? 0 : _count - 1;
      _layout();
    });
    _say('Chapter ${_chapter.number}');
    _report();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final m = n.metrics;
    if (n is ScrollStartNotification) {
      _atStart = m.pixels <= m.minScrollExtent + 1;
      _atEnd = m.pixels >= m.maxScrollExtent - 1;
      _over = 0;
    } else if (n is OverscrollNotification) {
      // Only a drag that started at the edge changes chapter.
      _over += n.overscroll;
      if (_over > _pull && _atEnd) {
        _atEnd = false;
        _changeChapter(1);
      } else if (_over < -_pull && _atStart) {
        _atStart = false;
        _changeChapter(-1);
      }
    } else if (n is ScrollUpdateNotification && !_paged && !_tracking) {
      // Positions are known after the next layout.
      _tracking = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _tracking = false;
        if (mounted) _trackVisible();
      });
    }
    return false;
  }

  /// In Scroll mode, the page under the middle of the screen.
  void _trackVisible() {
    final mid = MediaQuery.sizeOf(context).height / 2;
    for (final e in _pageKeys.entries) {
      final box = e.value.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= mid && top + box.size.height > mid) {
        _setPage(e.key);
        return;
      }
    }
  }

  Widget _pages(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final pages = _chapter.pages;
    if (_paged) {
      return PageView.builder(
        key: ValueKey('paged-$_view'),
        controller: _pager,
        reverse: widget.mode == ReaderMode.manga,
        allowImplicitScrolling: true,
        physics: const PageScrollPhysics(parent: ClampingScrollPhysics()),
        itemCount: pages.length,
        onPageChanged: _setPage,
        itemBuilder: (context, i) => _PageImage(
          key: ValueKey(pages[i]),
          fileId: pages[i],
          load: widget.loadPage,
          width: (size.width * ratio).round(),
          height: (size.height * ratio).round(),
          label: 'Page ${i + 1}',
        ),
      );
    }
    Widget item(int i) => _PageImage(
          key: _pageKeys.putIfAbsent(i, GlobalKey.new),
          fileId: pages[i],
          load: widget.loadPage,
          width: (size.width * ratio).round(),
          placeholder: size.height,
          aspect: _aspects[pages[i]],
          onAspect: (a) => _aspects[pages[i]] = a,
          label: 'Page ${i + 1}',
        );
    // The list grows from the start page both ways, so it opens right there.
    return CustomScrollView(
      key: ValueKey('scroll-$_view'),
      center: _centerKey,
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverList.builder(itemCount: _scrollStart, itemBuilder: (context, i) => item(_scrollStart - 1 - i)),
        SliverList.builder(key: _centerKey, itemCount: pages.length - _scrollStart, itemBuilder: (context, i) => item(_scrollStart + i)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final pad = MediaQuery.paddingOf(context);
    final mode = widget.mode;
    final manga = mode == ReaderMode.manga;

    if (_count == 0) {
      return ColoredBox(
        color: _black,
        child: SafeArea(
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.all(s.s3),
              child: CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Back', filled: true, onPressed: widget.onBack),
            ),
          ),
        ),
      );
    }

    final next = _ArrowSpec('Next page', () => _step(1));
    final previous = _ArrowSpec('Previous page', () => _step(-1));
    final (left, right) = switch (mode) {
      ReaderMode.manga => (next, previous),
      ReaderMode.western => (previous, next),
      ReaderMode.scroll => (null, null),
    };
    Widget arrow(_ArrowSpec? a, IconData icon) => a == null
        ? SizedBox.square(dimension: s.tap)
        : CircleIconButton(icon: icon, semanticLabel: a.label, onPressed: a.onPressed);

    Widget bar(Widget child) => Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: child),
        );

    return ColoredBox(
      color: _black,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _controls = !_controls),
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                  child: _pages(context),
                ),
              ),
            ),
          ),
          Positioned(
            left: s.s3,
            right: s.s3,
            top: pad.top + s.s2,
            child: Hideable(
              visible: _controls,
              from: HideFrom.top,
              child: bar(
                Surface(
                  radius: s.rPill,
                  padding: EdgeInsets.fromLTRB(s.s1, s.s1, s.s5, s.s1),
                  child: Row(
                    children: [
                      CircleIconButton(icon: Icons.chevron_left_rounded, semanticLabel: 'Back', onPressed: widget.onBack),
                      SizedBox(width: s.s1),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.label.copyWith(fontSize: 15)),
                            Text(_chapter.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.caption),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: s.s3,
            right: s.s3,
            bottom: pad.bottom + s.s2,
            child: Hideable(
              visible: _controls,
              child: bar(
                Surface(
                  padding: EdgeInsets.all(s.s2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          arrow(left, Icons.chevron_left_rounded),
                          SizedBox(width: s.s2),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _announce ?? 'Page ${_page + 1} of $_count',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: s.label,
                                  ),
                                ),
                                SizedBox(height: s.s2),
                                ProgressLine(value: (_page + 1) / _count, reverse: manga),
                              ],
                            ),
                          ),
                          SizedBox(width: s.s2),
                          arrow(right, Icons.chevron_right_rounded),
                        ],
                      ),
                      SizedBox(height: s.s2),
                      Segmented<ReaderMode>(
                        options: [for (final m in ReaderMode.values) SegmentOption(m, m.label)],
                        value: mode,
                        onChanged: widget.onMode,
                        height: 36,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArrowSpec {
  const _ArrowSpec(this.label, this.onPressed);
  final String label;
  final VoidCallback onPressed;
}

/// One page, loaded from storage while it is on screen and decoded no
/// larger than the screen.
class _PageImage extends StatefulWidget {
  const _PageImage({
    super.key,
    required this.fileId,
    required this.load,
    required this.width,
    this.height,
    this.placeholder,
    this.aspect,
    this.onAspect,
    required this.label,
  });

  final String fileId;
  final PageLoader load;

  /// Decode size in device pixels; without [height] the page fills the width.
  final int width;
  final int? height;

  /// Scroll mode: height to keep while the size is unknown, the known
  /// width / height, and where to report it once decoded.
  final double? placeholder;
  final double? aspect;
  final ValueChanged<double>? onAspect;
  final String label;

  @override
  State<_PageImage> createState() => _PageImageState();
}

class _PageImageState extends State<_PageImage> {
  ImageProvider? _image;
  bool _failed = false;
  late double? _aspect = widget.aspect;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void initState() {
    super.initState();
    widget.load(widget.fileId).then((bytes) {
      if (!mounted) return;
      setState(() {
        if (bytes == null) {
          _failed = true;
        } else {
          _image = ResizeImage(MemoryImage(bytes), width: widget.width, height: widget.height, policy: ResizeImagePolicy.fit);
          if (widget.placeholder != null) _measure(_image!);
        }
      });
    });
  }

  /// Scroll mode: the page takes its real height only once it is decoded,
  /// so the list does not jump while pages load.
  void _measure(ImageProvider image) {
    _listener = ImageStreamListener(
      (info, _) {
        final a = info.image.width / info.image.height;
        info.dispose();
        widget.onAspect?.call(a);
        if (mounted && a != _aspect) setState(() => _aspect = a);
      },
      onError: (error, stack) {
        if (mounted) setState(() => _failed = true);
      },
    );
    _stream = image.resolve(ImageConfiguration.empty)..addListener(_listener!);
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final image = _image;
    final note = _failed ? Text('This page could not be read.', style: s.caption) : const SizedBox.shrink();
    final Widget content = image == null || _failed
        ? Center(child: note)
        : Semantics(
            image: true,
            label: widget.label,
            child: Image(image: image, fit: BoxFit.contain, gaplessPlayback: true, filterQuality: FilterQuality.medium),
          );
    if (widget.placeholder == null) return content;
    final aspect = _aspect;
    if (aspect == null || _failed) return SizedBox(height: widget.placeholder, child: Center(child: note));
    return AspectRatio(aspectRatio: aspect, child: content);
  }
}
