import 'package:flutter/material.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_summary.dart';

/// Monitoring: nechta porsiya pishirish kerak.
///
/// [big] — katta ekran rejimi: oshxonaning narigi burchagidan ham o'qilsin.
class SummaryPanel extends StatelessWidget {
  const SummaryPanel({required this.summary, required this.big, super.key});

  final KitchenSummary summary;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gap = SizedBox(height: big ? 16 : 12);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary.isClosed)
            const _ClosedBanner()
          else
            Text(
              'Qabul ochiq · sonlar o\'zgarishi mumkin',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          gap,
          for (final set in summary.sets) ...[
            _CountCard(
              key: Key('set-count-${set.setSlot}'),
              label: set.setName,
              value: set.count,
              big: big,
              emphasized: true,
            ),
            gap,
          ],
          _CountCard(
            key: const Key('summary-total'),
            label: 'Jami porsiya',
            value: summary.totalPortions,
            caption:
                '${summary.ordersCount} ta buyurtma · '
                'tayyor: ${summary.readyCount}',
            big: big,
          ),
          gap,
          Row(
            children: [
              Expanded(
                child: _CountCard(
                  key: const Key('summary-daily'),
                  label: '🍱 Bir kunlik',
                  value: summary.dailyPortions,
                  big: big,
                  compact: true,
                ),
              ),
              SizedBox(width: big ? 16 : 12),
              Expanded(
                child: _CountCard(
                  key: const Key('summary-package'),
                  label: '📦 Paket',
                  value: summary.packagePortions,
                  big: big,
                  compact: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClosedBanner extends StatelessWidget {
  const _ClosedBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('closed-banner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_clock, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Qabul yopildi — yakuniy son',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: scheme.onTertiaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.label,
    required this.value,
    required this.big,
    this.caption,
    this.emphasized = false,
    this.compact = false,
    super.key,
  });

  final String label;
  final int value;
  final String? caption;
  final bool big;
  final bool emphasized;
  final bool compact;

  double get _valueSize {
    if (compact) return big ? 56 : 32;
    if (emphasized) return big ? 120 : 56;
    return big ? 72 : 40;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = emphasized
        ? scheme.primaryContainer
        : scheme.surfaceContainerHighest;
    final foreground = emphasized
        ? scheme.onPrimaryContainer
        : scheme.onSurface;
    final text = caption;
    return Container(
      padding: EdgeInsets.all(big ? 20 : 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                (big ? theme.textTheme.titleLarge : theme.textTheme.titleSmall)
                    ?.copyWith(color: foreground),
          ),
          // Katta raqam tor ustunga sig'masa kichrayadi, qirqilmaydi
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$value',
              style: TextStyle(
                fontSize: _valueSize,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: foreground,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (text != null)
            Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: foreground.withValues(alpha: 0.75),
              ),
            ),
        ],
      ),
    );
  }
}
