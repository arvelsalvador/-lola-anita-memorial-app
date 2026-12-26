import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:nita/core/constants/app_timeouts.dart';

/// Static first-frame backdrop helper (video animation disabled).
class SplashVideoBackdrop extends StatefulWidget {
  const SplashVideoBackdrop({super.key, required this.asset, this.onReady});

  /// Asset path of the splash clip.
  final String asset;

  /// Called once, when the clip is initialised and its first frame is ready
  /// to paint.
  final VoidCallback? onReady;

  @override
  State<SplashVideoBackdrop> createState() => _SplashVideoBackdropState();
}

class _SplashVideoBackdropState extends State<SplashVideoBackdrop> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _disposed = true;
    _disposeController();
    super.dispose();
  }

  Future<void> _start() async {
    if (_disposed) return;
    try {
      final controller = VideoPlayerController.asset(widget.asset);
      _controller = controller;
      await controller.initialize().timeout(AppTimeouts.mediaInit);
      if (_disposed) return;
      await controller.setVolume(0);
      if (_disposed) return;
      await controller.seekTo(Duration.zero);
      if (_disposed) return;
      final size = controller.value.size;
      if (size.width <= 0 || size.height <= 0) {
        _disposeController();
        return;
      }
      setState(() => _ready = true);
      widget.onReady?.call();
    } catch (error) {
      debugPrint('SplashVideoBackdrop: video unavailable — $error');
      _disposeController();
    }
  }

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    if (controller == null) return;
    try {
      controller.dispose();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (!_ready || controller == null) return const SizedBox.shrink();

    final size = controller.value.size;
    return IgnorePointer(
      child: RepaintBoundary(
        child: ClipRect(
          child: SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
