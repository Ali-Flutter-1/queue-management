import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/domain/phone.dart';
import '../../../app/routes.dart';
import '../../../app/language_button.dart';
import '../../../app/theme.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';

export '../../../core/domain/phone.dart' show normalizePkPhone, displayPkPhone;
import 'session_controller.dart';

/// Phone + OTP login (FR-1), styled after the Stitch design.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const _resendSeconds = 30;

  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _codeFocus = FocusNode();
  final _codeCardKey = GlobalKey();
  final _verifyKey = GlobalKey();
  final _scroll = ScrollController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;
  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    _codeFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String get _normalizedPhone => normalizePkPhone(_phone.text);

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = failureMessage(AppLocalizations.of(context), e),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() => _run(() async {
    await ref
        .read(sessionControllerProvider.notifier)
        .requestOtp(_normalizedPhone);
    setState(() {
      _codeSent = true;
      _code.clear();
    });
    _startTimer();
    _codeFocus.requestFocus();
    // Scroll just enough that Verify (and the code boxes above it) are
    // visible on short screens.
    // After the field's own focus-scroll, show the whole code card down to
    // Verify and the resend row on short screens.
    Future<void>.delayed(const Duration(milliseconds: 150), () {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  });

  Future<void> _verify() => _run(
    () => ref
        .read(sessionControllerProvider.notifier)
        .verifyOtp(_normalizedPhone, _code.text.trim()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                const Row(children: [AppLogo(), Spacer(), LanguageToggle()]),
                const SizedBox(height: 28),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Pill(
                    label: l10n.liveQueuing,
                    dot: true,
                    background: context.tones.tealSoft,
                    foreground: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.skipTheLine,
                  key: const Key('login.headline'),
                  style: theme.textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.loginTagline,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                // Step 1; replaced by step 2 once the code is sent (the code
                // card shows the number with an Edit link).
                if (!_codeSent)
                  _StepCard(
                    icon: Icons.smartphone,
                    title: l10n.mobileNumberLabel,
                    trailing: Pill(label: l10n.stepOf(1, 2)),
                    children: [
                      Semantics(
                        label: l10n.mobileNumberLabel,
                        child: TextField(
                          key: const Key('login.phone'),
                          controller: _phone,
                          enabled: !_codeSent,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9 +]'),
                            ),
                          ],
                          decoration: InputDecoration(
                            hintText: '300 1234567',
                            prefixIcon: const Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: 14,
                                end: 8,
                              ),
                              child: Text(
                                '🇵🇰  +92',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 0,
                              minHeight: 0,
                            ),
                          ),
                        ),
                      ),
                      if (!_codeSent) ...[
                        const SizedBox(height: 12),
                        FilledButton(
                          key: const Key('login.submit'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          onPressed: _busy ? null : _sendCode,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(child: Text(l10n.sendCode, overflow: TextOverflow.ellipsis)),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.agreeToTerms,
                              style: theme.textTheme.bodySmall,
                            ),
                            TextButton(
                              key: const Key('login.terms'),
                              onPressed: () => context.go(
                                Routes.legal(Routes.terms, from: _here(context)),
                              ),
                              child: Text(l10n.termsOfService),
                            ),
                            Text('·', style: theme.textTheme.bodySmall),
                            TextButton(
                              key: const Key('login.privacy'),
                              onPressed: () => context.go(
                                Routes.legal(
                                  Routes.privacy,
                                  from: _here(context),
                                ),
                              ),
                              child: Text(l10n.privacyPolicy),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  _StepCard(
                    key: _codeCardKey,
                    eyebrow: l10n.authenticationLabel,
                    title: l10n.enterCodeTitle,
                    trailing: Icon(
                      Icons.sms_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.sentTo(displayPkPhone(_normalizedPhone)),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() => _codeSent = false),
                            child: Text(l10n.edit),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _OtpBoxes(
                        controller: _code,
                        focusNode: _codeFocus,
                        onChanged: () => setState(() {}),
                        label: l10n.enterCodeTitle,
                      ),
                      if (AppConfig.isDemo) ...[
                        const SizedBox(height: 8),
                        Text(
                          l10n.demoCodeHint,
                          key: const Key('login.demoHint'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: 14),
                      KeyedSubtree(
                        key: _verifyKey,
                        child: FilledButton.icon(
                          key: const Key('login.submit'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          icon: const Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.verifyContinue),
                          onPressed: _busy ? null : _verify,
                        ),
                      ),
                      const Divider(height: 28),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.dialpad, size: 18),
                            label: Text(l10n.changePhone),
                            onPressed: _busy
                                ? null
                                : () => setState(() => _codeSent = false),
                          ),
                          if (_secondsLeft > 0)
                            Pill(
                              icon: Icons.schedule,
                              label: l10n.resendIn(
                                '0:${_secondsLeft.toString().padLeft(2, '0')}',
                              ),
                            )
                          else
                            TextButton(
                              onPressed: _busy ? null : _sendCode,
                              child: Text(l10n.resendCode),
                            ),
                        ],
                      ),
                    ],
                  ),
                ] else if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 28),
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: context.tones.tealSoft,
                      child: Icon(
                        Icons.shield_outlined,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      l10n.otpSecureNote,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(l10n.otpSecureDetail),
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

class _StepCard extends StatelessWidget {
  const _StepCard({
    super.key,
    required this.title,
    required this.children,
    this.icon,
    this.eyebrow,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final IconData? icon;
  final String? eyebrow;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        // Keep the title, hints and links as their own nodes so they are not
        // read as part of the text field's name.
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (eyebrow != null)
                          Text(
                            eyebrow!.toUpperCase(),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                        Text(
                          title,
                          style: eyebrow != null
                              ? theme.textTheme.titleLarge
                              : theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) Flexible(child: trailing!),
                ],
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Six boxes showing the typed digits; a transparent field takes the input.
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.label,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;

  /// Read by screen readers; the boxes are decoration.
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = controller.text;
    return GestureDetector(
      onTap: focusNode.requestFocus,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 6; i++)
                  Expanded(
                    child: Container(
                      height: 54,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: i == text.length && focusNode.hasFocus
                              ? scheme.primary
                              : context.tones.line,
                          width: i == text.length && focusNode.hasFocus ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        i < text.length ? text[i] : '',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              // Opacity 0 drops semantics by default; screen readers still
              // need the real field.
              alwaysIncludeSemantics: true,
              child: TextField(
                key: const Key('login.code'),
                controller: controller,
                focusNode: focusNode,
                keyboardType: TextInputType.number,
                maxLength: 6,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                showCursor: false,
                onChanged: (_) => onChanged(),
                decoration: InputDecoration(
                  labelText: label,
                  counterText: '',
                  border: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// This page with its `from` link, so Terms/Privacy come back to it.
String _here(BuildContext context) {
  try {
    return GoRouterState.of(context).uri.toString();
  } catch (_) {
    return Routes.login;
  }
}
