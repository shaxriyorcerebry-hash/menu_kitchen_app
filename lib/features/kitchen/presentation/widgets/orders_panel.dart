import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/cubit/kitchen_cubit.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/widgets/order_tile.dart';

/// Buyurtmalar ro'yxati: filtr (Qabul qilindi / Tayyor) + kartalar.
///
/// [header] — tor ekranda monitoring shu ro'yxat bilan birga suriladi.
class OrdersPanel extends StatelessWidget {
  const OrdersPanel({
    required this.state,
    required this.big,
    this.header,
    super.key,
  });

  final KitchenState state;
  final bool big;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KitchenCubit>();
    final orders = state.visibleOrders;
    final top = header;
    return CustomScrollView(
      key: const Key('orders-scroll'),
      slivers: [
        if (top != null) SliverToBoxAdapter(child: top),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<OrderStatus>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: OrderStatus.accepted,
                        label: Text(
                          'Qabul qilindi (${state.countOf(OrderStatus.accepted)})',
                        ),
                      ),
                      ButtonSegment(
                        value: OrderStatus.ready,
                        label: Text(
                          'Tayyor (${state.countOf(OrderStatus.ready)})',
                        ),
                      ),
                    ],
                    selected: {state.filter},
                    onSelectionChanged: (s) => cubit.setFilter(s.first),
                  ),
                ),
                if (state.filter == OrderStatus.accepted) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: state.selecting
                        ? 'Tanlashni yopish'
                        : 'Bir nechtasini tanlash',
                    isSelected: state.selecting,
                    icon: const Icon(Icons.checklist),
                    onPressed: cubit.toggleSelecting,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (orders.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Text(
                state.filter == OrderStatus.accepted
                    ? 'Kutilayotgan buyurtma yo\'q'
                    : 'Hali tayyor buyurtma yo\'q',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.separated(
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = orders[index];
                return OrderTile(
                  key: ValueKey(order.id),
                  order: order,
                  big: big,
                  selecting: state.selecting,
                  selected: state.selectedIds.contains(order.id),
                  processing: state.processingIds.contains(order.id),
                  onReady: () => cubit.markReady(order.id),
                  onToggleSelected: () => cubit.toggleSelected(order.id),
                );
              },
            ),
          ),
      ],
    );
  }
}
