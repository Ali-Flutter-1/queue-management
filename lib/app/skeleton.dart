import 'package:flutter/material.dart';

import '../core/l10n/generated/app_localizations.dart';

/// Placeholder shown while a screen's data loads: the shape of the content
/// (cards and lines) instead of a spinner in the middle, so the layout does
/// not jump when the data arrives (ADR-045). Pulses gently unless the system
/// asks for reduced motion.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({super.key, this.cards = 4});

  final int cards;

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse
        ..stop()
        ..value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(6)),
    );
    return Semantics(
      label: AppLocalizations.of(context).loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween(begin: 0.45, end: 1.0).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
          // A plain column (not a list) so it also fits inside scrolling
          // pages and tabs.
          child: LayoutBuilder(
            builder: (context, box) {
              final content = Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(180, 22),
                    const SizedBox(height: 16),
                    for (var i = 0; i < widget.cards; i++)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FractionallySizedBox(widthFactor: 0.6, child: bar(double.infinity, 14)),
                                    const SizedBox(height: 8),
                                    FractionallySizedBox(widthFactor: 0.35, child: bar(double.infinity, 12)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
              // Bounded (a screen or tab): clip what does not fit. Unbounded
              // (inside a scrolling page): take the natural height.
              return box.hasBoundedHeight
                  ? ClipRect(
                      child: OverflowBox(alignment: Alignment.topCenter, maxHeight: double.infinity, child: content),
                    )
                  : content;
            },
          ),
        ),
      ),
    );
  }
}
