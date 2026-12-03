import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/business_setup_providers.dart';

/// FR-2: any signed-in user can register a business. It starts PENDING and
/// the user becomes its business_admin.
class RegisterBusinessScreen extends ConsumerStatefulWidget {
  const RegisterBusinessScreen({super.key});

  @override
  ConsumerState<RegisterBusinessScreen> createState() => _RegisterBusinessScreenState();
}

class _RegisterBusinessScreenState extends ConsumerState<RegisterBusinessScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _branch = TextEditingController();
  final _address = TextEditingController();
  BusinessType _type = BusinessType.barber;
  final _key = const Uuid().v4();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _branch.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final business = await ref.read(businessSetupRepositoryProvider).registerBusiness(
            name: _name.text,
            type: _type,
            branchName: _branch.text,
            address: _address.text,
            idempotencyKey: _key,
          );
      await ref.read(sessionControllerProvider.notifier).refresh();
      if (mounted) context.go(Routes.setup(business.id));
    } catch (e) {
      if (mounted) setState(() => _error = failureMessage(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) => (v == null || v.trim().isEmpty) ? l10n.requiredField : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerBusinessTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(14)),
                    child: Icon(Icons.add_business_outlined, color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.registerBusinessTitle, style: Theme.of(context).textTheme.headlineSmall)),
                ]),
                const SizedBox(height: 8),
                Pill(label: l10n.registerBusinessIntro, background: AppColors.tealSoft, foreground: AppColors.tealDark),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('register.name'),
                  controller: _name,
                  decoration: InputDecoration(labelText: l10n.businessNameLabel),
                  validator: required,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<BusinessType>(
                  key: const Key('register.type'),
                  initialValue: _type,
                  decoration: InputDecoration(labelText: l10n.businessTypeLabel),
                  items: [
                    for (final t in BusinessType.values)
                      DropdownMenuItem(value: t, child: Text(l10n.businessType(t))),
                  ],
                  onChanged: (t) => setState(() => _type = t!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('register.branch'),
                  controller: _branch,
                  decoration: InputDecoration(labelText: l10n.branchNameLabel, hintText: l10n.branchNameHint),
                  validator: required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('register.address'),
                  controller: _address,
                  decoration: InputDecoration(labelText: l10n.addressLabel),
                  validator: required,
                  maxLines: 2,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  key: const Key('register.submit'),
                  onPressed: _busy ? null : _submit,
                  child: Text(l10n.register),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
