import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nanay_anita/controllers/install_prompt_controller.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/ui/responsive.dart';
import 'package:nanay_anita/core/utils/image_decode.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/core/utils/navigation.dart';
import 'package:nanay_anita/widgets/app_brand_bar.dart';
import 'package:nanay_anita/widgets/app_vector_icons.dart';
import 'package:nanay_anita/widgets/install_app_dialog.dart';
import 'package:nanay_anita/widgets/memorial_crest.dart';
import 'package:nanay_anita/widgets/page_entrance_beat.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';

part 'settings_about.dart';
part 'settings_developer.dart';

/// One row in the settings menu.
class _SettingEntry {
  final IconData icon;
  final Color iconColor;
  final String titleKey;
  final String descKey;
  final WidgetBuilder page;
  final Widget Function(BuildContext context, Animation<double>? entrance)
  detailContent;

  const _SettingEntry({
    required this.icon,
    required this.iconColor,
    required this.titleKey,
    required this.descKey,
    required this.page,
    required this.detailContent,
  });
}

/// Menu rows. Built by a function (not a top-level const) because the
/// developer row carries the Home shell's "open Family tab" callback
/// and the About-Us rows carry the general tab opener.
List<_SettingEntry> _entriesFor(
  VoidCallback? onViewFamily,
  ValueChanged<int>? onOpenTab,
) => [
  _SettingEntry(
    icon: Icons.person_outline_rounded,
    iconColor: AppColors.sage,
    titleKey: 'settings_about_dev_title',
    descKey: 'settings_desc_dev',
    page: (_) => _AboutDeveloperPage(onViewFamily: onViewFamily),
    detailContent: (_, entrance) =>
        _AboutDeveloperContent(onViewFamily: onViewFamily, entrance: entrance),
  ),
  _SettingEntry(
    icon: Icons.info_outline_rounded,
    iconColor: AppColors.sage,
    titleKey: 'settings_about_app_title',
    descKey: 'settings_desc_about',
    page: (_) => _AboutUsPage(onOpenTab: onOpenTab),
    detailContent: (_, entrance) =>
        _AboutUsContent(onOpenTab: onOpenTab, entrance: entrance),
  ),
];

/// Settings menu: leaf + personalize subtitle, pill search that
/// live-filters the rows, one section card holding a row per area
/// (each with a two-line label), and a version footer pinned low.
/// Tapping a row pushes its detail page.
class SettingsPage extends StatefulWidget {
  /// Jumps to the Family tab in the bottom nav (provided by Home).
  /// Used by "Tingnan sa Pamilya" so it lands on the real tab.
  final VoidCallback? onViewFamily;

  /// Jumps to any tab in the bottom nav (provided by Home). Used by
  /// the About-Us rows so they land on their real tabs.
  final ValueChanged<int>? onOpenTab;

  const SettingsPage({super.key, this.onViewFamily, this.onOpenTab});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with TickerProviderStateMixin {
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  int _desktopSelectedIndex = 0;

  late final AnimationController _entranceController;
  late final AnimationController _detailEntranceController;

  Duration get _entranceDuration =>
      animationsDisabled() ? AppMotion.reducedFade : AppMotion.homeEntrance;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: _entranceDuration,
    )..forward();
    _detailEntranceController = AnimationController(
      vsync: this,
      duration: _entranceDuration,
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _detailEntranceController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final q = _query.trim().toLowerCase();
    final entries = _entriesFor(widget.onViewFamily, widget.onOpenTab);
    final visible = q.isEmpty
        ? entries
        : entries
              .where(
                (e) =>
                    lang.t(e.titleKey).toLowerCase().contains(q) ||
                    lang.t(e.descKey).toLowerCase().contains(q),
              )
              .toList();

    final isDesktop = Responsive.isDesktop(context);
    final selectedEntry = visible.isEmpty
        ? null
        : visible[_desktopSelectedIndex.clamp(0, visible.length - 1)];

    Widget buildMenuCard({required bool masterDetail}) {
      return Container(
        decoration: AppDecorations.card(),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('settings_menu_title'),
                      style: const TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontFamilyFallback: ['Times New Roman', 'serif'],
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warmDeep,
                      ),
                    ),
                  ],
                ),
              ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visible.length,
                separatorBuilder: (context, _) => const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 72,
                  endIndent: 16,
                  color: AppColors.border,
                ),
                itemBuilder: (context, i) {
                  final entry = visible[i];
                  final active =
                      masterDetail &&
                      i == _desktopSelectedIndex.clamp(0, visible.length - 1);
                  return ListTile(
                    selected: active,
                    selectedTileColor: AppColors.sage.withValues(alpha: 0.09),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: entry.iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(entry.icon, size: 20, color: entry.iconColor),
                    ),
                    title: Text(
                      lang.t(entry.titleKey),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warmDark,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        lang.t(entry.descKey),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          color: AppColors.warmMid,
                          height: 1.4,
                        ),
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: active ? AppColors.sage : AppColors.muted,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    horizontalTitleGap: 14,
                    onTap: () {
                      if (masterDetail) {
                        if (_desktopSelectedIndex != i) {
                          setState(() => _desktopSelectedIndex = i);
                          _detailEntranceController.forward(from: 0.0);
                        }
                      } else {
                        Navigator.of(
                          context,
                        ).push(fadeRoute(entry.page(context)));
                      }
                    },
                  );
                },
              ),
              if (InstallPromptController.shared.isEligibleDevice) ...[
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 72,
                  endIndent: 16,
                  color: AppColors.border,
                ),
                ListTile(
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Center(
                      child: AppDownloadIcon(size: 20, color: AppColors.sage),
                    ),
                  ),
                  title: Text(
                    lang.isEnglish
                        ? 'Install App'
                        : (lang.isBicol
                              ? 'I-download an App'
                              : 'I-download ang App'),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmDark,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      lang.isEnglish
                          ? 'Save Nanay Anita to your home screen'
                          : (lang.isBicol
                                ? 'I-save an Nanay Anita sa home screen'
                                : 'I-save ang Nanay Anita sa iyong home screen'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: AppColors.warmMid,
                        height: 1.4,
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: AppColors.muted,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  horizontalTitleGap: 14,
                  onTap: () => showInstallPromptManually(context),
                ),
              ],
              const SizedBox(height: 6),
            ],
          ),
        ),
      );
    }

    final footer = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        'Nanay Anita · ${lang.t('settings_about_app_version')}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11.5,
          color: AppColors.warmMid,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _SettingsAppBar(
        title: lang.t('settings_title'),
        height: AppBrandBar.barHeightFor(context),
      ),
      body: isDesktop
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 28, 32, 32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 340,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PageEntranceBeat(
                              animation: _entranceController,
                              begin: 0.06,
                              end: 0.62,
                              offsetY: 20,
                              child: _SearchBar(
                                controller: _searchController,
                                hint: lang.t('settings_search_hint'),
                                onChanged: (v) => setState(() {
                                  _query = v;
                                  _desktopSelectedIndex = 0;
                                }),
                                onClear: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _desktopSelectedIndex = 0;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (visible.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 32,
                                ),
                                child: Text(
                                  lang.t('settings_search_empty'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    color: AppColors.warmDark,
                                  ),
                                ),
                              )
                            else
                              PageEntranceBeat(
                                animation: _entranceController,
                                begin: 0.18,
                                end: 0.78,
                                offsetY: 20,
                                beginScale: 0.97,
                                child: buildMenuCard(masterDetail: true),
                              ),
                            const SizedBox(height: 24),
                            PageEntranceBeat(
                              animation: _entranceController,
                              begin: 0.34,
                              end: 0.92,
                              offsetY: 12,
                              child: footer,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        child: selectedEntry == null
                            ? const SizedBox.shrink(key: ValueKey('empty'))
                            : SingleChildScrollView(
                                key: ValueKey(selectedEntry.titleKey),
                                padding: const EdgeInsets.only(bottom: 32),
                                child: selectedEntry.detailContent(
                                  context,
                                  _detailEntranceController,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, viewport) => SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: ConstrainedBox(
                        // Fill the viewport so the footer rests at the bottom
                        // on tall screens, scrolling naturally when crowded.
                        constraints: BoxConstraints(
                          minHeight: viewport.maxHeight - 44,
                        ),
                        child: Column(
                          children: [
                            PageEntranceBeat(
                              animation: _entranceController,
                              begin: 0.06,
                              end: 0.62,
                              offsetY: 20,
                              child: _SearchBar(
                                controller: _searchController,
                                hint: lang.t('settings_search_hint'),
                                onChanged: (v) => setState(() => _query = v),
                                onClear: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (visible.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 32,
                                ),
                                child: Text(
                                  lang.t('settings_search_empty'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    color: AppColors.warmDark,
                                  ),
                                ),
                              )
                            else
                              PageEntranceBeat(
                                animation: _entranceController,
                                begin: 0.18,
                                end: 0.78,
                                offsetY: 20,
                                beginScale: 0.97,
                                child: buildMenuCard(masterDetail: false),
                              ),
                            const SizedBox(height: 32),
                            const SizedBox(height: 24),
                            PageEntranceBeat(
                              animation: _entranceController,
                              begin: 0.34,
                              end: 0.92,
                              offsetY: 12,
                              child: footer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Warm parchment top bar shared by Settings and its detail pages, matching
/// the homepage `AppBrandBar` (curved bottom corners, hairline outline, and
/// soft downward shadow).
class _SettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final double height;
  const _SettingsAppBar({required this.title, this.height = 72});

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final btnSize = isDesktop ? 44.0 : 42.0;
    final outerInset = Responsive.horizontalPadding(context) / 2;
    final innerInset = Responsive.isMobile(context)
        ? 8.0
        : Responsive.horizontalPadding(context) * 0.75;
    final surfaceRadius = isDesktop ? 24.0 : 22.0;
    final highContrast = MediaQuery.highContrastOf(context);
    final barRow = Padding(
      padding: EdgeInsets.symmetric(horizontal: innerInset),
      child: Row(
        children: [
          PressableScale(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warmDark.withValues(alpha: 0.09),
                    blurRadius: 14,
                    spreadRadius: -1,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: AppColors.warmDark.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                ],
              ),
              child: Material(
                color: AppColors.paper,
                shape: CircleBorder(side: AppBorders.hairlineSide),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  mouseCursor: SystemMouseCursors.click,
                  onTap: () => Navigator.of(context).maybePop(),
                  child: SizedBox(
                    width: btnSize,
                    height: btnSize,
                    child: Center(
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: isDesktop ? 22 : 20,
                        color: AppColors.iconBrown,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontSize: isDesktop ? 23 : 21,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.25,
                color: AppColors.warmDeep,
              ),
            ),
          ),
          SizedBox(width: btnSize),
        ],
      ),
    );

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(outerInset, 6, outerInset, 6),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.contentMaxWidth(context),
            ),
            child: SizedBox(
              width: double.infinity,
              height: height - 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(surfaceRadius),
                  boxShadow: AppShadows.floating,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(surfaceRadius),
                  child: RepaintBoundary(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (!highContrast)
                          BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: const SizedBox.expand(),
                          ),
                        DecoratedBox(
                          key: const ValueKey('settings-bar-foreground'),
                          decoration: AppDecorations.frostedChrome(
                            radius: surfaceRadius,
                            highContrast: highContrast,
                            boxShadow: const [],
                          ),
                          child: barRow,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill search input matching the Gallery and Family search bars.
class _SearchBar extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  const _SearchBar({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.easeOut,
      height: 50,
      decoration: AppDecorations.searchField(focused: focused),
      child: TextField(
        controller: widget.controller,
        focusNode: _focus,
        onChanged: widget.onChanged,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14.5,
          color: AppColors.warmDark,
        ),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.5,
            color: AppColors.muted,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 8),
            child: Icon(
              Icons.search_rounded,
              size: 21,
              color: focused ? AppColors.sage : AppColors.muted,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 42,
            minHeight: 42,
          ),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  onPressed: widget.onClear,
                ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 4,
          ),
        ),
      ),
    );
  }
}

/// Detail scaffold shared by the two pages: same centered app bar and a
/// shared entrance animation controller driving the page's in-animation.
class _DetailScaffold extends StatefulWidget {
  final String title;
  final Widget Function(BuildContext context, Animation<double> entrance)
  builder;
  const _DetailScaffold({required this.title, required this.builder});

  @override
  State<_DetailScaffold> createState() => _DetailScaffoldState();
}

class _DetailScaffoldState extends State<_DetailScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: animationsDisabled()
          ? AppMotion.reducedFade
          : AppMotion.homeEntrance,
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _SettingsAppBar(
        title: widget.title,
        height: AppBrandBar.barHeightFor(context),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: widget.builder(context, _entranceController),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Detail pages.
// ---------------------------------------------------------------------
