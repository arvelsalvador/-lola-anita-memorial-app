import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:nanay_anita/controllers/family_controller.dart';
import 'package:nanay_anita/controllers/home_controller.dart';
import 'package:nanay_anita/controllers/words_controller.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/guide_art_precache.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/data/gallery/gallery_repository.dart';
import 'package:nanay_anita/models/gallery_model.dart';
import 'package:nanay_anita/views/home/home_page.dart';

/// Session-wide preloader and cache warmer invoked while [SplashPage] is
/// displaying its loading animation.
///
/// Preloads the homepage hero, memory-card layout/images, gallery asset
/// manifest + audio list (in a background isolate), and resized portraits for
/// the Family and Words tabs using the exact [ResizeImage] keys those screens
/// render, so switching tabs after splash paints synchronously from cache.
class AppWarmupCache {
  AppWarmupCache._();

  static const String _flowerAccentAsset =
      'assets/images/editing_images/Flower_design.png';

  static const List<double> _galleryAspectRatios = [
    0.72,
    1.05,
    0.85,
    1.2,
    0.95,
    0.78,
  ];

  static bool _criticalStarted = false;
  static bool _secondaryStarted = false;

  /// High-priority preload awaited alongside the splash screen:
  /// - Home hero portrait (`NanayAnitaHeroHeader`)
  /// - Home memory-card layout cache + botanical accent + first 2 memory photos
  /// - Gallery photo manifest classification (`Isolate.run`, cached in memory)
  /// - Bundled audio asset list (cached in memory)
  static Future<void> warmCritical(BuildContext context) async {
    if (_criticalStarted || !context.mounted) return;
    _criticalStarted = true;

    final lang = context.read<LanguageProvider>();
    final memoryLayout = MemoriesSection.resolveLayout(context, lang);
    final flowerWidth = ImageDecode.width(185, context);
    final decodeMemoryByHeight =
        memoryLayout.cardHeight >= memoryLayout.photoWidth;
    final memoryCacheWidth = decodeMemoryByHeight
        ? null
        : ImageDecode.width(memoryLayout.photoWidth, context);
    final memoryCacheHeight = decodeMemoryByHeight
        ? ImageDecode.height(memoryLayout.cardHeight, context)
        : null;

    final tasks = <Future<void>>[
      precacheHomeHeroArt(context),
      _safePrecache(
        context,
        ResizeImage(
          const AssetImage(_flowerAccentAsset),
          width: flowerWidth,
        ),
      ),
      for (final memory in HomeController.memoriesData.memories.take(2))
        if (memory.image != null)
          _safePrecache(
            context,
            ResizeImage(
              AssetImage(memory.image!),
              width: memoryCacheWidth,
              height: memoryCacheHeight,
            ),
          ),
      GalleryRepository.loadItems().then((_) {}).catchError((_) {}),
      GalleryRepository.findAllAudioAssets().then((_) {}).catchError((_) {}),
    ];

    await Future.wait(tasks);
  }

  /// Background preload run during the splash screen (and continuing gently if
  /// needed) so the remaining Home memories, Gallery, Family, Words, and Entry
  /// guide dialog are already decoded in Flutter's [ImageCache].
  static Future<void> warmSecondary(
    BuildContext context, {
    bool isNewVisitor = false,
  }) async {
    if (_secondaryStarted || !context.mounted) return;
    _secondaryStarted = true;

    // Capture all MediaQuery-derived values synchronously before awaiting.
    final lang = context.read<LanguageProvider>();
    final isDesktop = Responsive.isDesktop(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPad = Responsive.horizontalPadding(context);
    final maxPageWidth = Responsive.contentMaxWidth(context);
    final memoryLayout = MemoriesSection.resolveLayout(context, lang);
    final decodeMemoryByHeight =
        memoryLayout.cardHeight >= memoryLayout.photoWidth;
    final memoryCacheWidth = decodeMemoryByHeight
        ? null
        : ImageDecode.width(memoryLayout.photoWidth, context);
    final memoryCacheHeight = decodeMemoryByHeight
        ? ImageDecode.height(memoryLayout.cardHeight, context)
        : null;

    // Exact decode widths for Family tree & Words avatars.
    final rootCardWidth = ImageDecode.width(142, context);
    final focusBarAvatarWidth = ImageDecode.width(isDesktop ? 44 : 38, context);
    final childAvatarWidth = ImageDecode.width(122 * 1.5, context);
    final siblingAvatarWidth = ImageDecode.width(92 * 1.5, context);
    final apoAvatarWidth = ImageDecode.width(82 * 1.5, context);
    final wordsAvatarWidth = ImageDecode.width(52, context);

    // Exact decode widths for Gallery hero stack & first-page masonry tiles.
    final heroStackWidth = ImageDecode.width(
      94 * (isDesktop ? 1.15 : 1.0),
      context,
    );
    final columns = screenWidth >= Responsive.wideDesktopBreakpoint
        ? 5
        : (screenWidth >= Responsive.desktopBreakpoint
              ? 4
              : (screenWidth >= Responsive.mobileBreakpoint ? 3 : 2));
    final spacing = isDesktop ? 16.0 : 12.0;
    final pageWidth = math.min(screenWidth, maxPageWidth);
    final tileWidth =
        (pageWidth - hPad * 2 - spacing * (columns - 1)) / columns;

    // 1. Entry guide illustration for new visitors.
    if (isNewVisitor && context.mounted) {
      await precacheGuideChoiceArt(context);
    }

    // 2. Remaining Home memory photos.
    for (final memory in HomeController.memoriesData.memories.skip(2)) {
      if (!context.mounted) return;
      final path = memory.image;
      if (path == null) continue;
      await _safePrecache(
        context,
        ResizeImage(
          AssetImage(path),
          width: memoryCacheWidth,
          height: memoryCacheHeight,
        ),
      );
    }

    // 3. Family tree & Words portraits (exact ResizeImage keys).
    final rootPhoto = FamilyController.data.rootMember.photoPath;
    if (rootPhoto != null && context.mounted) {
      await _safePrecache(
        context,
        ResizeImage(AssetImage(rootPhoto), width: rootCardWidth),
      );
      if (!context.mounted) return;
      await _safePrecache(
        context,
        ResizeImage(AssetImage(rootPhoto), width: focusBarAvatarWidth),
      );
    }

    for (final group in FamilyController.data.groups) {
      final targetWidth = switch (group.labelKey) {
        'family_group_children' => childAvatarWidth,
        'family_group_siblings' => siblingAvatarWidth,
        _ => apoAvatarWidth,
      };
      for (final member in group.members) {
        if (!context.mounted) return;
        final path = member.photoPath;
        if (path == null) continue;
        await _safePrecache(
          context,
          ResizeImage(AssetImage(path), width: targetWidth),
        );
      }
    }

    for (final quote in WordsController.data.familyQuotes) {
      if (!context.mounted) return;
      final path = quote.photoPath;
      if (path == null) continue;
      await _safePrecache(
        context,
        ResizeImage(AssetImage(path), width: wordsAvatarWidth),
      );
    }

    // 4. First Gallery slideshow + grid thumbnails once manifest is cached.
    final items =
        GalleryRepository.cachedItems ??
        await GalleryRepository.loadItems().catchError(
          (_) => <GalleryImageItem>[],
        );
    final playable = items
        .where((i) => i.group != GalleryGroup.remembrances)
        .toList(growable: false);

    for (final item in playable.take(3)) {
      if (!context.mounted) return;
      await _safePrecache(
        context,
        ResizeImage(
          AssetImage(item.path),
          width: heroStackWidth,
          allowUpscaling: false,
        ),
      );
    }

    final initialGridCount = math.min(6, playable.length);
    for (var i = 0; i < initialGridCount; i++) {
      if (!context.mounted) return;
      final aspect = _galleryAspectRatios[i % _galleryAspectRatios.length];
      final tileHeight = tileWidth / aspect;
      final byHeight = tileHeight >= tileWidth;
      await _safePrecache(
        context,
        ResizeImage(
          AssetImage(playable[i].path),
          width: byHeight ? null : ImageDecode.width(tileWidth, context),
          height: byHeight ? ImageDecode.height(tileHeight, context) : null,
        ),
      );
    }
  }

  static Future<void> _safePrecache(
    BuildContext context,
    ImageProvider provider,
  ) async {
    if (!context.mounted) return;
    try {
      await precacheImage(provider, context);
    } catch (_) {
      // Missing or undecodable assets in test environments must never fail
      // warmup or block navigation.
    }
  }
}
