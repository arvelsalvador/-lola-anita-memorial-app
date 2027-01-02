import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:nanay_anita/core/constants/app_constants.dart';
import 'package:nanay_anita/core/localization/language_provider.dart';
import 'package:nanay_anita/core/theme/app_design_tokens.dart';
import 'package:nanay_anita/data/visitors/visitor_repository.dart';
import 'package:nanay_anita/views/condolences/candle_section.dart';
import 'package:nanay_anita/widgets/ornament_divider.dart';
import 'package:nanay_anita/widgets/pressable_scale.dart';

/// Required visitor gate shown over the splash: name + full address.
///
/// Saves locally on this device (remember-me) and calls [onEntered].
class VisitorGateForm extends StatefulWidget {
  final VoidCallback onEntered;
  final VisitorRepository repository;

  const VisitorGateForm({
    super.key,
    required this.onEntered,
    VisitorRepository? repository,
  }) : repository = repository ?? const _DefaultRepo();

  @override
  State<VisitorGateForm> createState() => _VisitorGateFormState();
}

/// Default wiring so tests can inject a fake repository.
class _DefaultRepo extends VisitorRepository {
  const _DefaultRepo();
}

class _VisitorGateFormState extends State<VisitorGateForm> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _nameFocus = FocusNode();
  final _addressFocus = FocusNode();
  late final Listenable _fieldsListenable = Listenable.merge([
    _nameController,
    _addressController,
  ]);
  bool _sending = false;
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _nameFocus.dispose();
    _addressFocus.dispose();
    super.dispose();
  }

  /// Returns the error key to display, or null when the field is still
  /// pristine. Live feedback after typing, full errors after submit.
  String? _shownKey(String text, String? errorKey) {
    if (errorKey == null) return null;
    if (text.trim().isNotEmpty || _submitted) return errorKey;
    return null;
  }

  Future<void> _submit() async {
    if (_sending) return;
    if (validateCandleName(_nameController.text) != null ||
        VisitorRepository.validateAddress(_addressController.text) != null) {
      setState(() => _submitted = true);
      return;
    }
    setState(() => _sending = true);
    FocusManager.instance.primaryFocus?.unfocus();
    final name = _nameController.text;
    final address = _addressController.text;
    final langCode = LanguageProvider.codeOf(
      context.read<LanguageProvider>().language,
    );
    // Remember the language choice on-device (fire-and-forget, never
    // throws — see LanguageProvider.saveLanguageCode).
    unawaited(LanguageProvider.saveLanguageCode(langCode));
    try {
      await widget.repository.saveVisitorLocal(name: name, address: address);
    } catch (e) {
      // Storage unreadable: still let the visitor in. They may be asked
      // for their name again next launch, but the memorial stays usable.
      debugPrint('VisitorGateForm: local save skipped ($e)');
    }
    if (!mounted) return;
    setState(() => _sending = false);
    widget.onEntered();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: AppDecorations.card(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            lang.t('visitor_title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'PlayfairDisplay',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: AppColors.warmDeep,
            ),
          ),
          const SizedBox(height: 10),
          const OrnamentDivider(lineLength: 72, lineAlpha: 0.4),
          const SizedBox(height: 10),
          Text(
            lang.t('visitor_subtitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: AppColors.warmMid,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          ListenableBuilder(
            listenable: _fieldsListenable,
            builder: (context, _) {
              final nameErrorKey = validateCandleName(_nameController.text);
              final addressErrorKey = VisitorRepository.validateAddress(
                _addressController.text,
              );
              final hasText =
                  _nameController.text.trim().isNotEmpty &&
                  _addressController.text.trim().isNotEmpty;
              final isValid =
                  hasText && nameErrorKey == null && addressErrorKey == null;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GateField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    label: lang.t('visitor_name_label'),
                    hint: lang.t('visitor_name_hint'),
                    prefixIcon: Icons.person_outline,
                    error: switch (_shownKey(
                      _nameController.text,
                      nameErrorKey,
                    )) {
                      null => null,
                      final key => lang.t(key),
                    },
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _addressFocus.requestFocus(),
                  ),
                  const SizedBox(height: 14),
                  _GateField(
                    controller: _addressController,
                    focusNode: _addressFocus,
                    label: lang.t('visitor_address_label'),
                    hint: lang.t('visitor_address_hint'),
                    prefixIcon: Icons.location_on_outlined,
                    error: switch (_shownKey(
                      _addressController.text,
                      addressErrorKey,
                    )) {
                      null => null,
                      final key => lang.t(key),
                    },
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                  if (!isValid &&
                      (_submitted ||
                          _nameController.text.trim().isNotEmpty ||
                          _addressController.text.trim().isNotEmpty)) ...[
                    const SizedBox(height: 8),
                    Text(
                      lang.t('visitor_required'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppColors.warmDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  PressableScale(
                    enabled: isValid && !_sending,
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: (isValid && !_sending) ? _submit : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.sage,
                          foregroundColor: AppColors.linen,
                          disabledBackgroundColor: AppColors.sage.withValues(
                            alpha: 0.4,
                          ),
                          disabledForegroundColor: AppColors.linen.withValues(
                            alpha: 0.85,
                          ),
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: _sending
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.linen,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(lang.t('visitor_sending')),
                                ],
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(lang.t('visitor_enter')),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                    color: AppColors.linen,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          _PrivacyNote(
            icon: Icons.lock_outline,
            text: lang.t('visitor_privacy_private'),
          ),
        ],
      ),
    );
  }
}

class _GateField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final String? error;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _GateField({
    required this.controller,
    this.focusNode,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.textCapitalization,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = error != null
        ? AppColors.terracotta
        : AppBorders.hairlineColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.warmDeep,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          focusNode: focusNode,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14.5,
            color: AppColors.warmDark,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.5,
              color: AppColors.muted,
            ),
            prefixIcon: Icon(prefixIcon, size: 20, color: AppColors.muted),
            filled: true,
            fillColor: AppColors.fieldPaper,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadii.inputRadius,
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadii.inputRadius,
              borderSide: BorderSide(
                color: error != null ? AppColors.terracotta : AppColors.sage,
                width: 1.4,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadii.inputRadius,
              borderSide: const BorderSide(color: AppColors.terracotta),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: AppRadii.inputRadius,
              borderSide: const BorderSide(
                color: AppColors.terracotta,
                width: 1.4,
              ),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error!,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: AppColors.terracotta,
            ),
          ),
        ],
      ],
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  final IconData icon;
  final String text;

  const _PrivacyNote({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.5,
              color: AppColors.warmMid,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
