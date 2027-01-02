part of 'gallery_page.dart';

class HighlightSlideshow extends StatefulWidget {
  final List<GalleryImageItem> images;
  final int initialIndex;

  /// Injected controller — the view only triggers playback; locating the
  /// bundled audio file happens in the controller.
  final GalleryController galleryController;

  const HighlightSlideshow({
    super.key,
    required this.images,
    required this.galleryController,
    this.initialIndex = 0,
  });

  @override
  State<HighlightSlideshow> createState() => _HighlightSlideshowState();
}

class _HighlightSlideshowState extends State<HighlightSlideshow> {
  static const _photoDuration = Duration(seconds: 5);
  static final _audioExt = RegExp(r'\.(mp3|wav|m4a)$');

  late int _current = widget.images.isEmpty
      ? 0
      : widget.initialIndex.clamp(0, widget.images.length - 1);
  bool _playing = true;
  bool _hasMusic = false;
  bool _musicLoading = true;
  bool _switchingTrack = false;
  bool _muted = false;
  Timer? _timer;
  AudioPlayer? _music;
  // Guards the async music lifecycle: set in dispose so late
  // continuations never touch a dead player, and bumped per track switch
  // so rapid taps can't interleave stop()/play() calls.
  bool _disposed = false;
  int _musicOp = 0;

  // All bundled tracks available to pick from, and which one is
  // currently playing — powers the new music-picker bottom sheet.
  List<String> _availableTracks = [];
  String? _currentTrackPath;

  @override
  void initState() {
    super.initState();
    _initMusic();
    _scheduleNext();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheNext(_current);
    });
  }

  int _decodeWidth(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final stageWidth =
        (MediaQuery.sizeOf(context).width - (isDesktop ? 96 : 32)).clamp(
          1.0,
          1600.0,
        );
    return ImageDecode.width(stageWidth, context).clamp(1, 1600);
  }

  void _precacheNext(int index) {
    if (!mounted || widget.images.length < 2) return;
    final nextIndex = (index + 1) % widget.images.length;
    precacheImage(
      ResizeImage(
        AssetImage(widget.images[nextIndex].path),
        width: _decodeWidth(context),
      ),
      context,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _musicOp++;
    _timer?.cancel();
    final music = _music;
    _music = null;
    music?.dispose();
    super.dispose();
  }

  Future<void> _initMusic() async {
    try {
      final tracks = await widget.galleryController.findAllAudioAssets();
      if (_disposed || !mounted || tracks.isEmpty) return;
      setState(() => _availableTracks = tracks);

      String startPath = tracks.first;
      for (final track in tracks) {
        if (track.toLowerCase().contains('kiss the rain')) {
          startPath = track;
          break;
        }
      }

      final player = AudioPlayer();
      _music = player;
      await player.setReleaseMode(ReleaseMode.loop);
      if (_disposed) {
        await player.dispose();
        return;
      }
      await player.setVolume(0.45);
      if (_disposed) {
        await player.dispose();
        return;
      }
      await player.play(AssetSource(startPath));
      if (_disposed) {
        await player.dispose();
        return;
      }
      if (!_playing) {
        await player.pause();
      }
      if (_disposed || !mounted) return;
      setState(() {
        _hasMusic = true;
        _musicLoading = false;
        _currentTrackPath = startPath;
      });
    } catch (_) {
      if (_disposed) return;
      final music = _music;
      _music = null;
      music?.dispose();
      if (mounted) setState(() => _musicLoading = false);
    } finally {
      if (!_disposed && mounted && _musicLoading) {
        setState(() => _musicLoading = false);
      }
    }
  }

  /// Switches background music to [path] without interrupting the photo
  /// slideshow itself — stops the current track and starts the new one
  /// at the same volume/mute state, keeping playback logic identical to
  /// what _initMusic already sets up. Rapid taps are serialized via
  /// [_musicOp]: only the latest request takes effect.
  Future<void> _selectTrack(String path) async {
    final op = ++_musicOp;
    final music = _music;
    if (path == _currentTrackPath || music == null) return;
    if (mounted) setState(() => _switchingTrack = true);
    try {
      await music.stop();
      if (_disposed || !mounted || op != _musicOp) return;
      await music.play(AssetSource(path));
      if (_disposed || !mounted || op != _musicOp) return;
      await music.setVolume(_muted ? 0 : 0.45);
      if (_disposed || !mounted || op != _musicOp) return;
      if (!_playing) {
        await music.pause();
        if (_disposed || !mounted || op != _musicOp) return;
      }
      setState(() => _currentTrackPath = path);
    } catch (_) {
      // Leave the previous track playing if switching fails, rather than
      // silently killing music the visitor was already enjoying.
    } finally {
      if (!_disposed && mounted && op == _musicOp) {
        setState(() => _switchingTrack = false);
      }
    }
  }

  void _showTrackPicker() {
    final lang = context.read<LanguageProvider>();
    Responsive.showAdaptiveModal<void>(
      context: context,
      desktopMaxWidth: 420,
      backgroundColor: AppColors.paper,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!Responsive.isDesktop(sheetContext))
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppColors.stoneBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    const Icon(
                      Icons.music_note_rounded,
                      size: 20,
                      color: AppColors.sage,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lang.t('gallery_choose_music'),
                        style: const TextStyle(
                          fontFamily: 'PlayfairDisplay',
                          fontFamilyFallback: ['Times New Roman', 'serif'],
                          fontWeight: FontWeight.w700,
                          fontSize: 19,
                          color: AppColors.warmDark,
                        ),
                      ),
                    ),
                    if (Responsive.isDesktop(sheetContext))
                      PressableScale(
                        child: Material(
                          color: AppColors.cream,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: AppColors.stoneBorder,
                              width: AppBorders.hairlineWidth,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            mouseCursor: SystemMouseCursors.click,
                            onTap: () => Navigator.of(sheetContext).pop(),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.warmDeep,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _availableTracks.length,
                    separatorBuilder: (_, _) => const Divider(
                      color: AppColors.border,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final path = _availableTracks[index];
                      final selected = path == _currentTrackPath;
                      final title = path
                          .split('/')
                          .last
                          .replaceAll(_audioExt, '');
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        leading: Icon(
                          selected
                              ? Icons.play_circle_fill_rounded
                              : Icons.music_note_rounded,
                          color: selected ? AppColors.sage : AppColors.muted,
                        ),
                        title: Text(
                          title,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: selected
                                ? AppColors.sage
                                : AppColors.warmDark,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.sage,
                              )
                            : null,
                        onTap: () {
                          _selectTrack(path);
                          Navigator.of(sheetContext).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _scheduleNext() {
    _timer?.cancel();
    if (!_playing || widget.images.isEmpty) return;
    _timer = Timer(_photoDuration, () {
      if (!mounted || widget.images.isEmpty) return;
      final next = (_current + 1) % widget.images.length;
      setState(() => _current = next);
      _precacheNext(next);
      _scheduleNext();
    });
  }

  void _goTo(int index) {
    if (widget.images.isEmpty) return;
    final next = (index + widget.images.length) % widget.images.length;
    setState(() => _current = next);
    _precacheNext(next);
    _scheduleNext();
  }

  void _togglePlay() {
    if (widget.images.isEmpty) return;
    setState(() => _playing = !_playing);
    _scheduleNext();
    if (_disposed) return;
    if (_playing) {
      _music?.resume();
    } else {
      _music?.pause();
    }
  }

  void _toggleMute() {
    if (_disposed) return;
    setState(() => _muted = !_muted);
    _music?.setVolume(_muted ? 0 : 0.45);
  }

  Widget _chromeCircleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return PressableScale(
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: AppColors.paper.withValues(alpha: 0.94),
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.cardOutline, width: 1.4),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            mouseCursor: SystemMouseCursors.click,
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(icon, color: AppColors.warmDark, size: 21),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool primary = false,
    bool active = false,
  }) {
    final size = primary ? 48.0 : 40.0;
    final bgColor = primary
        ? AppColors.sage
        : active
        ? AppColors.roseLight
        : AppColors.cream;
    final borderColor = primary
        ? AppColors.sage
        : active
        ? AppColors.rose.withValues(alpha: 0.45)
        : AppColors.stoneBorder;
    final fgColor = primary
        ? AppColors.linen
        : active
        ? AppColors.roseDeep
        : AppColors.warmDark;

    return PressableScale(
      child: Tooltip(
        message: tooltip,
        child: Container(
          decoration: primary
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warmDark.withValues(alpha: 0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                )
              : null,
          child: Material(
            color: bgColor,
            shape: CircleBorder(
              side: BorderSide(color: borderColor, width: 1.0),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              mouseCursor: SystemMouseCursors.click,
              onTap: onTap,
              child: SizedBox(
                width: size,
                height: size,
                child: Center(
                  child: Icon(
                    icon,
                    color: fgColor,
                    size: primary ? 26 : 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    if (widget.images.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.broken_image, size: 80, color: AppColors.muted),
              const SizedBox(height: 12),
              Text(
                lang.t('no_images'),
                style: const TextStyle(fontSize: 14, color: AppColors.warmDark),
              ),
            ],
          ),
        ),
      );
    }

    final safeIndex = _current.clamp(0, widget.images.length - 1);
    final item = widget.images[safeIndex];
    final isDesktop = Responsive.isDesktop(context);
    final ofWord = lang.isEnglish ? 'of' : (lang.isBicol ? 'kan' : 'ng');
    final counterLabel = '${safeIndex + 1} $ofWord ${widget.images.length}';
    final progress = (safeIndex + 1) / widget.images.length;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _goTo(_current - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _goTo(_current + 1),
        const SingleActivator(LogicalKeyboardKey.space): _togglePlay,
        const SingleActivator(LogicalKeyboardKey.keyM): () {
          if (_hasMusic) _toggleMute();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.cream,
          body: SafeArea(
            child: Column(
              children: [
                // ── Top editorial chrome bar ────────────────────────────
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isDesktop ? 24 : 14,
                    8,
                    isDesktop ? 24 : 14,
                    6,
                  ),
                  child: Row(
                    children: [
                      _chromeCircleButton(
                        icon: Icons.close_rounded,
                        tooltip: 'Close (Esc)',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.parchment.withValues(
                                alpha: 0.94,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.cardOutline,
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.warmDark.withValues(
                                    alpha: 0.06,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _playing
                                        ? AppColors.sage
                                        : AppColors.warmBorder,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  counterLabel,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    color: AppColors.warmDark,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_musicLoading || _switchingTrack)
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.paper.withValues(alpha: 0.94),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.cardOutline,
                              width: 1.4,
                            ),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.sage,
                              ),
                            ),
                          ),
                        )
                      else if (_hasMusic && _availableTracks.length > 1)
                        _chromeCircleButton(
                          icon: Icons.library_music_rounded,
                          tooltip: lang.t('gallery_choose_music'),
                          onTap: _showTrackPicker,
                        )
                      else
                        const SizedBox(width: 40),
                    ],
                  ),
                ),

                // ── Framed full-resolution photo stage ──────────────────
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _togglePlay,
                    onHorizontalDragEnd: (details) {
                      final v = details.primaryVelocity ?? 0;
                      if (v < -250) {
                        _goTo(_current + 1);
                      } else if (v > 250) {
                        _goTo(_current - 1);
                      }
                    },
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 48 : 16,
                          vertical: isDesktop ? 14 : 10,
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          switchInCurve: AppMotion.easeOut,
                          switchOutCurve: AppMotion.easeOut,
                          child: Container(
                            key: ValueKey(safeIndex),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.parchment,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.cardOutline,
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.warmDark.withValues(
                                    alpha: 0.12,
                                  ),
                                  blurRadius: 28,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: _KenBurnsPhoto(
                                item: item,
                                decodeWidth: _decodeWidth(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Bottom warm-parchment caption & playback card ───────
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isDesktop ? 520 : double.infinity,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppShadows.floating,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(
                              18,
                              16,
                              18,
                              14,
                            ),
                            decoration: AppDecorations.frostedChrome(
                              radius: 24,
                              highContrast: MediaQuery.highContrastOf(context),
                              boxShadow: const [],
                            ).copyWith(
                              color: MediaQuery.highContrastOf(context)
                                  ? AppColors.paper
                                  : AppColors.paper.withValues(alpha: 0.95),
                            ),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedSwitcher(
                                    duration: AppMotion.tab,
                                    switchInCurve: AppMotion.easeOut,
                                    switchOutCurve: AppMotion.easeOut,
                                    child: Column(
                                      key: ValueKey(safeIndex),
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          lang.t(item.group.key),
                                          style: const TextStyle(
                                            fontFamily: 'PlayfairDisplay',
                                            fontFamilyFallback: [
                                              'Times New Roman',
                                              'serif',
                                            ],
                                            fontWeight: FontWeight.w700,
                                            fontSize: 21,
                                            height: 1.15,
                                            letterSpacing: -0.3,
                                            color: AppColors.warmDeep,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              size: 14,
                                              color: AppColors.sage,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                lang.t(
                                                  item.location ?? 'loc_lipa',
                                                ),
                                                style: const TextStyle(
                                                  fontFamily: 'Inter',
                                                  color: AppColors.warmMid,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween<double>(end: progress),
                                      duration: AppMotion.reduceMotion(context)
                                          ? Duration.zero
                                          : AppMotion.fast,
                                      curve: AppMotion.easeOut,
                                      builder: (context, value, _) =>
                                          LinearProgressIndicator(
                                            value: value,
                                            minHeight: 3,
                                            backgroundColor: AppColors.border,
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                  Color
                                                >(AppColors.sage),
                                          ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _controlButton(
                                        icon: Icons.skip_previous_rounded,
                                        tooltip: 'Previous (←)',
                                        onTap: () => _goTo(_current - 1),
                                      ),
                                      const SizedBox(width: 14),
                                      _controlButton(
                                        icon: _playing
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        tooltip: _playing
                                            ? 'Pause (Space)'
                                            : 'Play (Space)',
                                        primary: true,
                                        onTap: _togglePlay,
                                      ),
                                      const SizedBox(width: 14),
                                      _controlButton(
                                        icon: Icons.skip_next_rounded,
                                        tooltip: 'Next (→)',
                                        onTap: () => _goTo(_current + 1),
                                      ),
                                      if (_hasMusic) ...[
                                        const SizedBox(width: 14),
                                        _controlButton(
                                          icon: _muted
                                              ? Icons.volume_off_rounded
                                              : Icons.volume_up_rounded,
                                          tooltip: _muted
                                              ? 'Unmute (M)'
                                              : 'Mute (M)',
                                          active: _muted,
                                          onTap: _toggleMute,
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
  }
}

class _KenBurnsPhoto extends StatelessWidget {
  final GalleryImageItem item;
  final int decodeWidth;

  const _KenBurnsPhoto({required this.item, required this.decodeWidth});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      item.path,
      fit: BoxFit.contain,
      cacheWidth: decodeWidth,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (c, e, s) => const Padding(
        padding: EdgeInsets.all(48),
        child: Icon(Icons.broken_image, size: 72, color: AppColors.muted),
      ),
    );
  }
}

