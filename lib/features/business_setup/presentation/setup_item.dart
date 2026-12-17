import 'package:flutter/material.dart';

import '../../../app/theme.dart';

/// One row in a Business setup list (ADR-036): tinted icon, title, status
/// pills that wrap on phones, optional detail line, trailing action.
class SetupItem extends StatelessWidget {
  const SetupItem({
    super.key,
    required this.icon,
    required this.title,
    this.pills = const [],
    this.detail,
    this.trailing,
    this.onTap,
    this.muted = false,
  });

  final IconData icon;
  final String title;
  final List<Widget> pills;
  final String? detail;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Inactive / pending: grey icon tile.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: muted ? theme.colorScheme.surfaceContainerHighest : context.tones.tealSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: muted ? theme.colorScheme.onSurfaceVariant : context.tones.teal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    if (pills.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 6, children: pills),
                    ],
                    if (detail != null && detail!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        detail!,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
