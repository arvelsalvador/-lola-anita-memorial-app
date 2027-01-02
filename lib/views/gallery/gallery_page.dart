import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:nanay_anita/controllers/gallery_controller.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/data/guide/guide_repository.dart';
import 'package:nanay_anita/models/gallery_model.dart';
import 'package:nanay_anita/views/guide/guide_page.dart';
import 'package:nanay_anita/widgets/candle_widget.dart';
import 'package:nanay_anita/widgets/ornamental_card.dart';
import 'package:nanay_anita/widgets/page_entrance_beat.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';
import 'package:nanay_anita/widgets/stagger_entrance.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

part 'gallery_hero_slideshow.dart';
part 'gallery_grid.dart';
part 'gallery_lightbox.dart';
part 'gallery_candle_gate.dart';
part 'gallery_highlights.dart';

class GalleryPage extends StatefulWidget {
  final ScrollController? controller;

  /// Reports the active tab index from the home shell. When the value
  /// becomes the gallery tab (1), the "featured" glow state resets.
  final ValueNotifier<int>? activeTab;

  /// Bumped by the shell's top-bar `?` to replay the Gallery tour. The grid
  /// owns the measured rects, so it opens the guide itself.
  final ValueListenable<int>? guideRequests;

  /// Created by the home shell (composition root) and injected here — the
  /// view never constructs or owns the controller.
  final GalleryController galleryController;

  /// Optional shared page entrance animation driven by the home shell.
  final Animation<double>? entrance;

  const GalleryPage({
    super.key,
    this.controller,
    this.activeTab,
    this.guideRequests,
    required this.galleryController,
    this.entrance,
  });

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  bool _didInit = false;
  bool _didPrecache = false;
  bool _isPrecaching = false;
  List<GalleryImageItem>? _lastImages;
  bool _lastLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      _didInit = true;
      _lastImages = widget.galleryController.images;
      _lastLoading = widget.galleryController.loading;
      widget.galleryController.addListener(_onChanged);
      widget.galleryController.load();
      if (_lastImages != null && _lastImages!.isNotEmpty && !_didPrecache) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _precacheFeatured();
        });
      }
    }
  }

  @override
  void didUpdateWidget(covariant GalleryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Parent rebuilds _buildBodies() every build, but instances are
    // stable in practice. If ever swapped, move the listener so the
    // old controller doesn't leak and the new one still loads.
    if (!identical(oldWidget.galleryController, widget.galleryController)) {
      oldWidget.galleryController.removeListener(_onChanged);
      widget.galleryController.addListener(_onChanged);
      _didPrecache = false;
      widget.galleryController.load();
    }
  }

  void _onChanged() {
    if (!mounted) return;
    final current = widget.galleryController.images;
    final loading = widget.galleryController.loading;
    if (!identical(_lastImages, current) || _lastLoading != loading) {
      _lastImages = current;
      _lastLoading = loading;
      setState(() {});
    }
    if (!_didPrecache) _precacheFeatured();
  }

  @override
  void dispose() {
    widget.galleryController.removeListener(_onChanged);
    super.dispose();
  }

  Future<void> _precacheFeatured() async {
    if (_didPrecache || _isPrecaching) return;
    final images = widget.galleryController.images;
    if (images == null || images.isEmpty) return;
    _isPrecaching = true;
    // Capture the context before awaiting: the page may pop mid-precache.
    final ctx = context;
    final featuredImages = images
        .where((image) => image.group != GalleryGroup.remembrances)
        .take(3);
    final heroImageWidth = ImageDecode.width(
      94 * (Responsive.isDesktop(ctx) ? 1.15 : 1.0),
      ctx,
    );
    // No .timeout() here on purpose: Future.timeout leaves a pending
    // Timer in widget tests (fake_async) long after precache finishes,
    // failing teardown with "!timersPending". Bundled-asset precache
    // can't hang like a network call, and errors are caught below.
    try {
      for (final image in featuredImages) {
        if (!mounted) return;
        // Match the hero stack's front-card decode so precaching warms the
        // same image-cache entry the first three slides use.
        await precacheImage(
          ResizeImage(
            AssetImage(image.path),
            width: heroImageWidth,
            allowUpscaling: false,
          ),
          ctx,
        );
        if (!mounted) return;
      }
      // Only remember success: if this pass failed/empty, a later
      // controller update retries instead of staying permanently
      // precached-off.
      if (mounted) _didPrecache = true;
    } catch (e) {
      debugPrint('[Gallery] precache skipped: $e');
    } finally {
      _isPrecaching = false;
    }
    if (!mounted) return;
  }

  @override
  Widget build(BuildContext context) {
    // Watch so the empty/loading text re-translates when language changes.
    final lang = context.watch<LanguageProvider>();
    final images = widget.galleryController.images;

    if (images == null || widget.galleryController.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (images.isEmpty) {
      // Empty = manifest failed or zero photos. Offer retry instead of
      // a bare text so a Windows stale-bundle or slow manifest isn't
      // a dead end (a full restart picks up new assets).
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lang.t('no_images'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppColors.warmDark),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    widget.galleryController.load(forceRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    return GalleryGridView(
      images: images,
      controller: widget.controller,
      activeTab: widget.activeTab,
      guideRequests: widget.guideRequests,
      galleryController: widget.galleryController,
      entrance: widget.entrance,
    );
  }
}
