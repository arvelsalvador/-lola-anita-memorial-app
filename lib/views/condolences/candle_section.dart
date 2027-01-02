import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:nanay_anita/controllers/condolences_controller.dart';
import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/constants/pakikiramay_config.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/core/utils/motion.dart';
import 'package:nanay_anita/data/condolences/condolence_repository.dart';
import 'package:nanay_anita/data/visitors/visitor_repository.dart';
import 'package:nanay_anita/views/home/home_page.dart';
import 'package:nanay_anita/widgets/candle_widget.dart';
import 'package:nanay_anita/widgets/page_entrance_beat.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';

/// The "Sindihan ang kandila" card: a video of a candle being lit in
/// Nanay's memory, with a local session counter (Firebase paused).
/// Hosted on the Pakikiramay (condolences) tab; quotes live on Words.
///
/// The circle shows the video's first (unlit) frame paused â€” nothing
/// autoplays. Tapping "light the candle" (on the video or the card
/// button) plays it once; it pauses on the final lit frame.
class CandleSection extends StatefulWidget {
  final CondolencesController condolencesController;

  final GlobalKey? privateMessageKey;
  final Animation<double>? entrance;

  const CandleSection({
    super.key,
    required this.condolencesController,
    this.privateMessageKey,
    this.entrance,
  });

  @override
  State<CandleSection> createState() => _CandleSectionState();
}

final RegExp _candleNameTripleChar = RegExp(r'(.)\1\1');
final RegExp _candleNameRepeatChunk3 = RegExp(r'(.{3})\1\1');
final RegExp _candleNameRepeatWhole = RegExp(r'^(.{1,2})\1\1$');
final RegExp _candleNameAllowed = RegExp(r"^[\p{L} '\-\u2019']+$", unicode: true);
final RegExp _candleNameStripChars = RegExp(r"[ '\-\u2019']");
final RegExp _candleNameSplitTokens = RegExp(r"[ '\-\u2019']+");
RegExp? _candleNameVowelCached;

/// Pangalan validator: blocks empty, digits/symbols, vowel-less
/// strings, and keyboard-mash gibberish â€” so `lyca13` fails while
/// `Marc`, `Princess`, `Maria Clara`, `Anne-Marie`, `D'Angelo`, `Sy`
/// pass. Spam like `awdasdawsdawawd` / `asdfghjkl` is rejected via
/// lightweight heuristics (no backend dictionary needed).
String? validateCandleName(String input) {
  final name = input.trim();
  if (name.isEmpty) return 'candle_name_required';
  if (name.length > 50) return 'candle_name_invalid';
  // Letters (any language) + space + hyphen + apostrophes only.
  if (!_candleNameAllowed.hasMatch(name)) {
    return 'candle_name_invalid';
  }
  final letters = name.replaceAll(_candleNameStripChars, '');
  if (letters.length < 2) return 'candle_name_invalid';
  // At least one vowel-like character (y counts, for names like Sy).
  const vowelPattern =
      r'[aeiouyAEIOUYÃ Ã¡Ã¢Ã£Ã¤Ã¥Ã¨Ã©ÃªÃ«Ã¬Ã­Ã®Ã¯Ã²Ã³Ã´ÃµÃ¶Ã¹ÃºÃ»Ã¼Ã½Ã¿Ã€ÃÃ‚ÃƒÃ„Ã…ÃˆÃ‰ÃŠÃ‹ÃŒÃÃŽÃÃ’Ã“Ã”Ã•Ã–Ã™ÃšÃ›ÃœÃ]';
  final vowelRegex = _candleNameVowelCached ??= RegExp(vowelPattern);
  if (!vowelRegex.hasMatch(name)) {
    return 'candle_name_invalid';
  }
  // Every word/token must contain a vowel (blocks `wxxz`, `qrst`).
  // Single-letter tokens are initials (`D'Angelo`, `O'Neil`) â€” skip them.
  for (final part
      in name.split(_candleNameSplitTokens).where((p) => p.isNotEmpty)) {
    if (part.length <= 1) continue;
    if (!vowelRegex.hasMatch(part)) {
      return 'candle_name_invalid';
    }
  }
  final compact = letters.toLowerCase();
  // Same character 3+ times in a row (`aaaa`, `www`).
  if (_candleNameTripleChar.hasMatch(compact)) {
    return 'candle_name_invalid';
  }
  // 4+ consonants in a row (`sdfghjkl`, `wdsdws`). y counts as vowel.
  if (RegExp(
    r'[^aeiouyÃ Ã¡Ã¢Ã£Ã¤Ã¥Ã¨Ã©ÃªÃ«Ã¬Ã­Ã®Ã¯Ã²Ã³Ã´ÃµÃ¶Ã¹ÃºÃ»Ã¼Ã½Ã¿]{4,}',
  ).hasMatch(compact)) {
    return 'candle_name_invalid';
  }
  // Low letter diversity for longer input: keyboard mash reuses a few
  // keys (`awdasdawsdawawd` = 4 unique / 14 â‰ˆ 0.29). Real names are
  // more varied. Only applied at length 6+ so `Anna` (0.5) still passes.
  if (compact.length >= 6) {
    final uniqueCount = compact.split('').toSet().length;
    if (uniqueCount / compact.length < 0.35) {
      return 'candle_name_invalid';
    }
  }
  // Repeated-chunk mash (`awdawdawd`, `abababab`): block only clear
  // spam â€” a 3-letter chunk repeated 3+ times in a row (always â‰¥9
  // letters), or the whole name being one 1â€“2 letter chunk repeated
  // 3+ times. Repeated syllables are normal in Filipino nicknames
  // (`Chichi`, `Mama`) and must still pass.
  if (_candleNameRepeatChunk3.hasMatch(compact) ||
      _candleNameRepeatWhole.hasMatch(compact)) {
    return 'candle_name_invalid';
  }
  return null;
}

class _CandleSectionState extends State<CandleSection> {
  final VisitorRepository _visitorRepo = const VisitorRepository();
  final CondolenceRepository _condolenceRepo = const CondolenceRepository();

  /// Full name from the local splash gate (sent with the message).
  /// Empty = anonymous / unreadable.
  String _visitorFull = '';
  bool _savingRemote = false;

  @override
  void initState() {
    super.initState();
    widget.condolencesController.addListener(_onChanged);
    _loadVisitor();
  }

  Future<void> _loadVisitor() async {
    String full = '';
    try {
      full = (await _visitorRepo.localName())?.trim() ?? '';
    } catch (_) {
      full = '';
    }
    if (!mounted) return;
    _visitorFull = full;
  }

  @override
  void dispose() {
    widget.condolencesController.removeListener(_onChanged);
    _messageController.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  /// Mensahe para kay Nanay, collected before lighting. Mandatory â€”
  /// the Sindihan button stays disabled until the draft is non-empty.
  final TextEditingController _messageController = TextEditingController();

  void _handleLightTap() {
    final controller = widget.condolencesController;
    if (controller.lit || controller.loading) return;
    // Mandatory message: the video-circle tap must respect the same gate
    // as the button, otherwise it would bypass validation â€” but instead
    // of failing silently, say WHY (same hint the button shows).
    final draft = _messageController.text;
    final messageErrorKey = CondolenceRepository.validateMessage(draft);
    if (messageErrorKey != null) {
      try {
        HapticFeedback.selectionClick().catchError((_) {});
      } catch (_) {
        // Haptics unavailable on desktop â€” the hint still shows.
      }
      if (mounted) {
        final lang = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(lang.t(messageErrorKey))));
      }
      return;
    }
    try {
      HapticFeedback.lightImpact().catchError((_) {});
    } catch (_) {
      // Haptics unavailable on desktop â€” the gesture still counts.
    }
    FocusManager.instance.primaryFocus?.unfocus();
    // Local-first: light immediately so offline visitors are never
    // blocked, then send name + mensahe to Google Sheets in the background.
    controller.lightCandle();
    final name = _visitorFull.trim().isEmpty ? 'Anonymous' : _visitorFull;
    if (PakikiramayConfig.isConfigured && mounted) {
      setState(() => _savingRemote = true);
    }
    // ignore: discarded_futures — background sync, UI already lit.
    _condolenceRepo.saveMessage(name: name, message: draft).then((ok) {
      if (!mounted) return;
      if (_savingRemote) {
        setState(() => _savingRemote = false);
      }
      if (!ok && PakikiramayConfig.isConfigured) {
        debugPrint('CandleSection: candle save failed for "$name"');
        final lang = context.read<LanguageProvider>();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(lang.t('candle_save_failed'))));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final controller = widget.condolencesController;
    final lit = controller.lit;

    return Column(
      children: [
        // Candle centerpiece with soft warm champagne niche glow and
        // the exact same symmetrical white lilies from the homepage hero.
        PageEntranceBeat(
          animation: widget.entrance,
          begin: 0.14,
          end: 0.74,
          offsetY: 26,
          beginScale: 0.92,
          child: SizedBox(
            width: 340,
            height: 286,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Soft warm circular champagne glow behind the candle.
                Positioned(
                  top: 14,
                  child: Container(
                    width: 236,
                    height: 236,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.glowGold.withValues(alpha: 0.65),
                          AppColors.goldLight.withValues(alpha: 0.25),
                          AppColors.cream.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.58, 1.0],
                      ),
                    ),
                  ),
                ),
                CandleWidget(
                  isLit: lit,
                  size: const Size(236, 286),
                  onTap: _handleLightTap,
                ),
                // Symmetrical white lilies + olive leaves matching the homepage.
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 236,
                  child: RepaintBoundary(
                    child: IgnorePointer(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          width: 376,
                          height: 248,
                          child: CustomPaint(
                            painter: SymmetricalArchLiliesPainter(),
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
        const SizedBox(height: 12),
        PageEntranceBeat(
          animation: widget.entrance,
          begin: 0.28,
          end: 0.86,
          offsetY: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Column(
                  key: ValueKey(lit),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lit ? lang.t('candle_lit') : lang.t('candle_light'),
                      style: const TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: AppColors.warmDeep,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    // When lit, the title becomes a thank-you with a
                    // subtitle for everyone condoling with Nanay Nita.
                    if (lit) ...[
                      const SizedBox(height: 4),
                      Text(
                        lang.t('candle_thanks_subtitle'),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          height: 1.4,
                          color: AppColors.warmMid,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _FlameProgressRow(count: lit ? 6 : 0),
            ],
          ),
        ),
        // Mensahe first (mandatory), then the single light action.
        // Hidden once lit — the video then rests on its final frame.
        // No second message box after lighting: thanks only.
        if (!lit)
          PageEntranceBeat(
            animation: widget.entrance,
            begin: 0.38,
            end: 1.0,
            offsetY: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 18),
                KeyedSubtree(
                  key: widget.privateMessageKey,
                  child: _PreLightMessageField(controller: _messageController),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 13,
                      color: AppColors.warmMid,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        lang.t('candle_message_private_note'),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
                          color: AppColors.warmMid,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _messageController,
                  builder: (context, value, _) {
                    final messageErrorKey =
                        CondolenceRepository.validateMessage(value.text);
                    final isMessageValid = messageErrorKey == null;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: PressableScale(
                            enabled: !controller.loading && isMessageValid,
                            child: Container(
                              width: double.infinity,
                              height: 54,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(99),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.warmDark.withValues(
                                      alpha: 0.07,
                                    ),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed:
                                    (controller.loading || !isMessageValid)
                                    ? null
                                    : _handleLightTap,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.sage,
                                  foregroundColor: AppColors.linen,
                                  disabledBackgroundColor: AppColors.sage
                                      .withValues(alpha: 0.45),
                                  disabledForegroundColor: AppColors.linen
                                      .withValues(alpha: 0.85),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  textStyle: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                ),
                                child: controller.loading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: AppColors.linen,
                                        ),
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const _MiniCandleIcon(),
                                          const SizedBox(width: 10),
                                          Text(lang.t('candle_light')),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                        // Only show the error when there's actual input (e.g. too long).
                        // Hiding the "required" hint on pristine empty field removes the
                        // third duplicate line under the disabled button.
                        if (messageErrorKey != null &&
                            value.text.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            lang.t(messageErrorKey),
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: AppColors.warmDark,
                              height: 1.4,
                              shadows: [
                                Shadow(
                                  color: AppColors.blushPaper.withValues(
                                    alpha: 0.6,
                                  ),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        // After lighting: show a warm thank-you card (no remote visitor list).
        if (lit)
          PageEntranceBeat(
            animation: widget.entrance,
            begin: 0.38,
            end: 1.0,
            offsetY: 16,
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: KeyedSubtree(
                key: widget.privateMessageKey,
                child: _ThankYouCard(saving: _savingRemote),
              ),
            ),
          ),
      ],
    );
  }
}

/// Simple, warm thank-you card displayed after the visitor lights a candle
/// and submits their Pakikiramay message. Does not fetch any remote data.
class _ThankYouCard extends StatelessWidget {
  final bool saving;
  const _ThankYouCard({this.saving = false});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: AppDecorations.card(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.sage.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: saving
                ? const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.sage,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.favorite_rounded,
                    size: 24,
                    color: AppColors.sage,
                  ),
          ),
          const SizedBox(height: 14),
          Text(
            lang.t('candle_message_thanks'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: 19,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
              color: AppColors.warmDeep,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lang.t('candle_virtual'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: AppColors.warmMid,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Minimal flame progress row (Image 1): 7 outline flames centered,
/// first N filled warm brown where N = min(count, 7), rest light grey.
/// No hairline, no circles â€” flat modern feel, memorial tokens only.
class _FlameProgressRow extends StatelessWidget {
  final int count;

  const _FlameProgressRow({required this.count});

  @override
  Widget build(BuildContext context) {
    final lit = count.clamp(0, 6);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(child: Container(height: 1, color: AppColors.stoneBorder)),
        const SizedBox(width: 12),
        for (var i = 0; i < 6; i++)
          Padding(
            padding: EdgeInsets.only(right: i == 5 ? 0 : 10),
            child: Icon(
              i < lit
                  ? Icons.local_fire_department_rounded
                  : Icons.local_fire_department_outlined,
              size: 21,
              color: i < lit ? AppColors.sage : AppColors.stoneBorder,
            ),
          ),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: AppColors.stoneBorder)),
      ],
    );
  }
}

/// Minimal white message field (Image 1): radius 12, grey border,
/// no icon, no quote pill. Privacy line lives below it in the parent.
class _PreLightMessageField extends StatefulWidget {
  final TextEditingController controller;

  const _PreLightMessageField({required this.controller});

  @override
  State<_PreLightMessageField> createState() => _PreLightMessageFieldState();
}

class _PreLightMessageFieldState extends State<_PreLightMessageField> {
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
    final lang = context.watch<LanguageProvider>();
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: AppDecorations.searchField(focused: focused),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.edit_outlined,
            size: 19,
            color: focused ? AppColors.sage : AppColors.warmMid,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              maxLines: 3,
              minLines: 1,
              maxLength: CondolenceRepository.maxMessageLength,
              buildCounter:
                  (
                    _, {
                    required int currentLength,
                    required bool isFocused,
                    required int? maxLength,
                  }) => const SizedBox.shrink(),
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.5,
                color: AppColors.warmDark,
                height: 1.45,
              ),
              decoration: InputDecoration(
                hintText: lang.t('candle_message_hint'),
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  color: AppColors.muted,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact white pillar-candle icon used inside the "Sindihan ang Kandila" pill.
class _MiniCandleIcon extends StatelessWidget {
  const _MiniCandleIcon();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(15, 22),
      painter: _MiniCandlePainter(),
    );
  }
}

class _MiniCandlePainter extends CustomPainter {
  const _MiniCandlePainter();
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    // Teardrop flame.
    final flame = Path()
      ..moveTo(cx, 0)
      ..quadraticBezierTo(cx + 3.4, 4.6, cx, 7.6)
      ..quadraticBezierTo(cx - 3.4, 4.6, cx, 0)
      ..close();
    canvas.drawPath(flame, Paint()..color = AppColors.candleGlow);

    // Pillar body.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 4.4, 9.2, 8.8, 12.2),
      const Radius.circular(2.2),
    );
    canvas.drawRRect(body, Paint()..color = AppColors.linen);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
