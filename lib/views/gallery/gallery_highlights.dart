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

      final defaultPath = await widget.galleryController.findFirstAudioAsset();
      if (_disposed || !mounted) return;
      final startPath = defaultPath ?? tracks.first;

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
      if (_disposed || !mounted) return;
      setState(() {
        _hasMusic = true;
        _currentTrackPath = startPath;
      });
    } catch (_) {
      if (_disposed) return;
      final music = _music;
      _music = null;
      music?.dispose();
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
    try {
      await music.stop();
      if (_disposed || !mounted || op != _musicOp) return;
      await music.play(AssetSource(path));
      if (_disposed || !mounted || op != _musicOp) return;
      await music.setVolume(_muted ? 0 : 0.45);
      if (_disposed || !mounted || op != _musicOp) return;
      setState(() => _currentTrackPath = path);
    } catch (_) {
      // Leave the previous track playing if switching fails, rather than
      // silently killing music the visitor was already enjoying.
    }
  }

  void _showTrackPicker() {
    final lang = context.read<LanguageProvider>();
    Responsive.showAdaptiveModal<void>(
      context: context,
      desktopMaxWidth: 420,
      backgroundColor: AppColors.viewerBackground,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lang.t('gallery_choose_music'),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          color: AppColors.paper,
                        ),
                      ),
                    ),
                    if (Responsive.isDesktop(sheetContext))
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        color: AppColors.paper.withValues(alpha: 0.7),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _availableTracks.length,
                    separatorBuilder: (_, _) => Divider(
                      color: AppColors.paper.withValues(alpha: 0.12),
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
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          selected
                              ? Icons.play_circle_fill_rounded
                              : Icons.music_note_rounded,
                          color: selected
                              ? AppColors.gold
                              : AppColors.paper.withValues(alpha: 0.6),
                        ),
                        title: Text(
                          title,
                          style: TextStyle(
                            color: selected ? AppColors.gold : AppColors.paper,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.gold,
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
      setState(() => _current = (_current + 1) % widget.images.length);
      _scheduleNext();
    });
  }

  void _goTo(int index) {
    if (widget.images.isEmpty) return;
    setState(() {
      _current = (index + widget.images.length) % widget.images.length;
    });
    _scheduleNext();
  }

  void _togglePlay() {
    if (widget.images.isEmpty) return;
    setState(() => _playing = !_playing);
    _scheduleNext();
  }

  void _toggleMute() {
    if (_disposed) return;
    setState(() => _muted = !_muted);
    _music?.setVolume(_muted ? 0 : 0.45);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    if (widget.images.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.viewerBackground,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.broken_image, size: 80, color: AppColors.muted),
              const SizedBox(height: 12),
              Text(
                lang.t('no_images'),
                style: const TextStyle(fontSize: 14, color: AppColors.muted),
              ),
            ],
          ),
        ),
      );
    }
    final item = widget.images[_current.clamp(0, widget.images.length - 1)];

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
          backgroundColor: AppColors.viewerBackground,
          body: Stack(
            fit: StackFit.expand,
            children: [
              _KenBurnsPhoto(
                key: ValueKey(_current),
                item: item,
                index: _current,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.viewerBackground.withValues(alpha: 0.75),
                      Colors.transparent,
                      AppColors.viewerBackground.withValues(alpha: 0.65),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              SafeArea(
                child: Stack(
                  children: [
                    Positioned(
                      top: 8,
                      right: 12,
                      child: FloatingCloseButton(
                        tooltip: 'Close (Esc)',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    // Photo counter pinned to the top-left so it never sits
                    // over the middle of the image.
                    Positioned(
                      top: 12,
                      left: 12,
                      child: PhotoCounterPill(
                        current: _current,
                        total: widget.images.length,
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          key: ValueKey(_current),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              lang.t(item.group.key),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 15,
                                color: AppColors.paper,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lang.t(item.location ?? 'loc_lipa'),
                              style: const TextStyle(
                                color: AppColors.paper,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleIconButton(
                              icon: Icons.skip_previous_rounded,
                              tooltip: 'Previous (←)',
                              onTap: () => _goTo(_current - 1),
                            ),
                            const SizedBox(width: 14),
                            CircleIconButton(
                              icon: _playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              tooltip: _playing ? 'Pause (Space)' : 'Play (Space)',
                              size: 30,
                              filled: true,
                              onTap: _togglePlay,
                            ),
                            const SizedBox(width: 14),
                            CircleIconButton(
                              icon: Icons.skip_next_rounded,
                              tooltip: 'Next (→)',
                              onTap: () => _goTo(_current + 1),
                            ),
                            if (_hasMusic) ...[
                              const SizedBox(width: 14),
                              CircleIconButton(
                                icon: _muted
                                    ? Icons.volume_off_rounded
                                    : Icons.volume_up_rounded,
                                tooltip: _muted ? 'Unmute (M)' : 'Mute (M)',
                                onTap: _toggleMute,
                              ),
                              if (_availableTracks.length > 1) ...[
                                const SizedBox(width: 14),
                                CircleIconButton(
                                  icon: Icons.library_music_rounded,
                                  tooltip: lang.t('gallery_choose_music'),
                                  onTap: _showTrackPicker,
                                ),
                              ],
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KenBurnsPhoto extends StatelessWidget {
  final GalleryImageItem item;
  final int index;

  const _KenBurnsPhoto({super.key, required this.item, required this.index});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      item.path,
      fit: Responsive.isDesktop(context) ? BoxFit.contain : BoxFit.cover,
      cacheWidth: ImageDecode.width(
        Responsive.isDesktop(context) ? 1280 : 600,
        context,
      ),
      filterQuality: FilterQuality.high,
      errorBuilder: (c, e, s) => const Center(
        child: Icon(Icons.broken_image, size: 80, color: AppColors.muted),
      ),
    );
  }
}

