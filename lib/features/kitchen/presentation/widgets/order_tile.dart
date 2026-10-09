import 'package:flutter/material.dart';
import 'package:menu_kitchen_app/app/theme/app_colors.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

/// Bitta buyurtma: katta raqam, tarkib, "To'langan" belgisi, "Tayyor" tugmasi.
class OrderTile extends StatelessWidget {
  const OrderTile({
    required this.order,
    required this.big,
    required this.selecting,
    required this.selected,
    required this.processing,
    required this.onReady,
    required this.onToggleSelected,
    super.key,
  });

  final KitchenOrder order;
  final bool big;
  final bool selecting;
  final bool selected;
  final bool processing;
  final VoidCallback onReady;
  final VoidCallback onToggleSelected;

  bool get _isAccepted => order.status == OrderStatus.accepted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final checkbox = selecting && _isAccepted;
    return Card(
      elevation: 0,
      color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Uzoq bosish — ko'p tanlash rejimi (bulk "Tayyor")
        onLongPress: _isAccepted ? onToggleSelected : null,
        onTap: checkbox ? onToggleSelected : null,
        child: Padding(
          padding: EdgeInsets.all(big ? 20 : 14),
          child: Row(
            children: [
              if (checkbox)
                Checkbox(
                  key: Key('select-${order.id}'),
                  value: selected,
                  onChanged: (_) => onToggleSelected(),
                ),
              Expanded(
                child: _Details(order: order, big: big),
              ),
              const SizedBox(width: 12),
              _Trailing(
                order: order,
                big: big,
                hidden: checkbox,
                processing: processing,
                onReady: onReady,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.order, required this.big});

  final KitchenOrder order;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            order.number,
            key: Key('order-number-${order.id}'),
            style: TextStyle(
              fontSize: big ? 48 : 30,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 4),
        for (final item in order.items)
          Text(
            '${item.setName} × ${item.qty}',
            style: big ? theme.textTheme.titleLarge : theme.textTheme.bodyLarge,
          ),
        if (order.isPrepaid) ...[const SizedBox(height: 8), const _PaidChip()],
      ],
    );
  }
}

class _PaidChip extends StatelessWidget {
  const _PaidChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.paid.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '📦 To\'langan',
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: AppColors.paid, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _Trailing extends StatelessWidget {
  const _Trailing({
    required this.order,
    required this.big,
    required this.hidden,
    required this.processing,
    required this.onReady,
  });

  final KitchenOrder order;
  final bool big;

  /// Tanlash rejimida bitta-bitta tugma yashiriladi — bulk tugma bor.
  final bool hidden;
  final bool processing;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    if (order.status == OrderStatus.ready) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: AppColors.ready, size: big ? 36 : 24),
          const SizedBox(width: 6),
          Text(
            'Tayyor',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.ready, fontWeight: FontWeight.w600),
          ),
        ],
      );
    }
    if (hidden) return const SizedBox.shrink();
    if (processing) {
      return const SizedBox.square(
        dimension: 28,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    }
    return FilledButton.icon(
      key: Key('ready-button-${order.id}'),
      // Global tema tugmani to'liq kenglikka cho'zadi — bu yerda ixcham
      style: FilledButton.styleFrom(
        minimumSize: Size(big ? 160 : 112, big ? 64 : 48),
        textStyle: TextStyle(
          fontSize: big ? 22 : 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: onReady,
      icon: const Icon(Icons.check),
      label: const Text('Tayyor'),
    );
  }
}
