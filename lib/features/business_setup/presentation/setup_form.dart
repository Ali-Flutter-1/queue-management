import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/l10n/generated/app_localizations.dart';

/// Setup forms (add/edit service, counter, ward, bed, invite staff) open as a
/// bottom sheet on phones and a dialog on wider screens (ADR-049).
const double setupFormSheetBelow = 600;

bool _asSheet(BuildContext context) => MediaQuery.sizeOf(context).width < setupFormSheetBelow;

Future<T?> showSetupForm<T>(BuildContext context, WidgetBuilder builder) {
  if (_asSheet(context)) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: builder,
    );
  }
  return showDialog<T>(context: context, builder: builder);
}

/// Shell of every setup form: icon header with a one-line explanation,
/// scrolling body with even spacing, error line, and an action bar.
class SetupForm extends StatelessWidget {
  const SetupForm({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryKey,
    this.busy = false,
    this.error,
    this.formKey,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;
  final String primaryLabel;

  /// `null` disables the primary button (form not complete yet).
  final VoidCallback? onPrimary;
  final Key? primaryKey;
  final bool busy;
  final String? error;
  final GlobalKey<FormState>? formKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tones = context.tones;
    final sheet = _asSheet(context);

    final header = Padding(
      padding: EdgeInsets.fromLTRB(24, sheet ? 0 : 22, sheet ? 24 : 12, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: tones.tealSoft, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: tones.tealDark, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (!sheet)
            IconButton(
              tooltip: l10n.cancel,
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    );

    Widget body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            children[i],
          ],
          if (error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(error!, style: TextStyle(color: theme.colorScheme.onErrorContainer)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    if (formKey != null) body = Form(key: formKey, child: body);

    final primary = FilledButton(
      key: primaryKey,
      onPressed: busy ? null : onPrimary,
      style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
      child: busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: theme.colorScheme.onPrimary),
            )
          : Text(primaryLabel),
    );
    final actions = Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: tones.line))),
      child: sheet
          ? Row(
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
                const SizedBox(width: 12),
                Expanded(child: primary),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
                const SizedBox(width: 12),
                primary,
              ],
            ),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [header, Flexible(child: body), actions],
    );

    if (sheet) {
      return Padding(
        // Lift above the keyboard.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: content,
      );
    }
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 540, maxHeight: MediaQuery.sizeOf(context).height * 0.88),
        child: content,
      ),
    );
  }
}

/// A labelled group in a setup form, with optional helper text under it.
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.label, required this.child, this.helper});

  final String label;
  final String? helper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        child,
        if (helper != null) ...[
          const SizedBox(height: 6),
          Text(helper!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ],
    );
  }
}

/// On/off setting as a tappable card: icon, title, one-line explanation,
/// switch. The whole card toggles.
class ToggleCard extends StatelessWidget {
  const ToggleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = context.tones;
    return Semantics(
      toggled: value,
      button: true,
      child: Material(
        color: value ? tones.tealSoft.withValues(alpha: 0.55) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: value ? theme.colorScheme.primary.withValues(alpha: 0.5) : tones.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                Icon(icon, size: 22, color: value ? tones.tealDark : theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                      Text(subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                ExcludeSemantics(child: Switch(value: value, onChanged: onChanged)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice out of a few, as cards with an icon and a short description
/// (e.g. Staff / Business admin).
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = context.tones;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? tones.tealSoft.withValues(alpha: 0.55) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? theme.colorScheme.primary : tones.line, width: selected ? 1.6 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, size: 22, color: selected ? tones.tealDark : theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                      Text(subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: selected ? theme.colorScheme.primary : theme.colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two fields side by side when there is room, stacked on narrow screens.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final large = MediaQuery.textScalerOf(context).scale(10) > 14;
          if (c.maxWidth < 420 || large) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const SizedBox(height: 16),
                  children[i],
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: children[i]),
              ],
            ],
          );
        },
      );
}
