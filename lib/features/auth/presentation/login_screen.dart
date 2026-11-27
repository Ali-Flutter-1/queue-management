import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/language_button.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import 'session_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = failureMessage(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.read(sessionControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginTitle), actions: const [LanguageButton()]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              TextField(
                key: const Key('login.phone'),
                controller: _phone,
                enabled: !_codeSent,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: l10n.phoneLabel, hintText: l10n.phoneHint),
              ),
              if (_codeSent) ...[
                const SizedBox(height: 16),
                TextField(
                  key: const Key('login.code'),
                  controller: _code,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(labelText: l10n.codeLabel),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('login.submit'),
                onPressed: _busy
                    ? null
                    : () => _run(() async {
                          if (!_codeSent) {
                            await session.requestOtp(_phone.text.trim());
                            setState(() => _codeSent = true);
                          } else {
                            await session.verifyOtp(_phone.text.trim(), _code.text.trim());
                          }
                        }),
                child: Text(_codeSent ? l10n.verify : l10n.sendCode),
              ),
              if (_codeSent)
                TextButton(
                  onPressed: _busy ? null : () => setState(() => _codeSent = false),
                  child: Text(l10n.changePhone),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
