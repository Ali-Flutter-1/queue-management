import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/geo.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../auth/presentation/session_controller.dart';
import '../../discovery/presentation/discovery_screen.dart' show businessIcon;
import '../data/business_setup_providers.dart';
import 'location_pin.dart';

/// FR-2: any signed-in user can register a business. It starts PENDING and
/// the user becomes its business_admin.
class RegisterBusinessScreen extends ConsumerStatefulWidget {
  const RegisterBusinessScreen({super.key});

  @override
  ConsumerState<RegisterBusinessScreen> createState() => _RegisterBusinessScreenState();
}

class _RegisterBusinessScreenState extends ConsumerState<RegisterBusinessScreen> {
  final _infoForm = GlobalKey<FormState>();
  final _locationForm = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _branch = TextEditingController();
  final _address = TextEditingController();
  BusinessType _type = BusinessType.barber;
  GeoPoint? _pin;
  int _step = 0;
  final _key = const Uuid().v4();
  bool _busy = false;
  String? _error;

  static const _steps = 3;

  @override
  void dispose() {
    _name.dispose();
    _branch.dispose();
    _address.dispose();
    super.dispose();
  }

  void _next() {
    final form = _step == 0 ? _infoForm : _locationForm;
    if (!form.currentState!.validate()) return;
    setState(() => _step++);
  }

  Future<void> _submit() async {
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
            lat: _pin?.lat,
            lng: _pin?.lng,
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
    final theme = Theme.of(context);
    String? required(String? v) => (v == null || v.trim().isEmpty) ? l10n.requiredField : null;
    final stepNames = [l10n.stepInfo, l10n.stepLocation, l10n.stepReview];

    final body = switch (_step) {
      0 => Form(
          key: _infoForm,
          child: _Card(
            icon: Icons.storefront_outlined,
            title: l10n.businessIdentity,
            children: [
              TextFormField(
                key: const Key('register.name'),
                controller: _name,
                decoration: InputDecoration(labelText: l10n.businessNameLabel),
                validator: required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('register.branch'),
                controller: _branch,
                decoration: InputDecoration(labelText: l10n.branchNameLabel, hintText: l10n.branchNameHint),
                validator: required,
              ),
              const SizedBox(height: 16),
              Text(l10n.businessTypeLabel, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in BusinessType.values)
                    ChoiceChip(
                      key: Key('register.type.${t.name}'),
                      avatar: Icon(businessIcon(t), size: 16, color: _type == t ? Theme.of(context).colorScheme.onPrimary : theme.colorScheme.primary),
                      label: Text(l10n.businessType(t)),
                      selected: _type == t,
                      showCheckmark: false,
                      labelStyle: TextStyle(color: _type == t ? Theme.of(context).colorScheme.onPrimary : theme.colorScheme.onSurface),
                      onSelected: (_) => setState(() => _type = t),
                    ),
                ],
              ),
            ],
          ),
        ),
      1 => Form(
          key: _locationForm,
          child: Column(
            children: [
              _Card(
                icon: Icons.location_on_outlined,
                title: l10n.venueLocation,
                children: [
                  TextFormField(
                    key: const Key('register.address'),
                    controller: _address,
                    decoration: InputDecoration(labelText: l10n.addressLabel),
                    validator: required,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  LocationPin(pin: _pin, onChanged: (p) => setState(() => _pin = p)),
                ],
              ),
              const SizedBox(height: 12),
              _Card(
                icon: Icons.schedule,
                title: l10n.operatingHours,
                children: [
                  Text(l10n.defaultHoursNote, style: theme.textTheme.bodyMedium),
                ],
              ),
            ],
          ),
        ),
      _ => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Icon(Icons.verified_outlined, color: theme.colorScheme.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.readyToSubmit, style: theme.textTheme.titleMedium),
                        Text(l10n.registerBusinessIntro, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _ReviewCard(
              icon: Icons.storefront_outlined,
              title: l10n.stepInfo,
              lines: ['${_name.text.trim()} · ${_branch.text.trim()}', l10n.businessType(_type)],
              onEdit: () => setState(() => _step = 0),
            ),
            _ReviewCard(
              icon: Icons.location_on_outlined,
              title: l10n.stepLocation,
              lines: [_address.text.trim(), _pin == null ? l10n.noPinYet : l10n.pinnedLabel],
              onEdit: () => setState(() => _step = 1),
            ),
            _ReviewCard(
              icon: Icons.checklist,
              title: l10n.afterSubmitTitle,
              lines: [l10n.afterSubmitNote],
            ),
          ],
        ),
    };

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => _step == 0 ? context.go(Routes.customer) : setState(() => _step--),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.businessSetupLabel.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, letterSpacing: 1)),
            Text(l10n.registerBusinessTitle),
          ],
        ),
        actions: const [LanguageToggle(), SizedBox(width: 12)],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                const SizedBox(height: 8),
              ],
              _step < _steps - 1
                  ? FilledButton.icon(
                      key: const Key('register.next'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(l10n.continueTo(stepNames[_step + 1])),
                      onPressed: _next,
                    )
                  : FilledButton.icon(
                      key: const Key('register.submit'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      icon: const Icon(Icons.send_outlined),
                      label: Text(l10n.submitForApproval),
                      onPressed: _busy ? null : _submit,
                    ),
            ],
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StepBar(names: stepNames, current: _step),
              const SizedBox(height: 16),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.names, required this.current});

  final List<String> names;
  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.stepOf(current + 1, names.length)} · ${names[current]}',
                key: const Key('register.step'), style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < names.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: i <= current ? theme.colorScheme.primary : context.tones.line,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(children: [
                          Icon(i < current ? Icons.check_circle : Icons.circle_outlined,
                              size: 14, color: i <= current ? theme.colorScheme.primary : theme.colorScheme.outline),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(names[i],
                                maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelSmall),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.icon, required this.title, required this.children});

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ]),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.icon, required this.title, required this.lines, this.onEdit});

  final IconData icon;
  final String title;
  final List<String> lines;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              if (onEdit != null) TextButton(onPressed: onEdit, child: Text(l10n.edit)),
            ]),
            for (final l in lines) Text(l, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
