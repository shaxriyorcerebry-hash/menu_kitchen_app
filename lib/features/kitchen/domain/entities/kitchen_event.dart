import 'package:equatable/equatable.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_summary.dart';

/// `WS/SSE /kitchen/stream` hodisalari.
sealed class KitchenEvent extends Equatable {
  const KitchenEvent();

  @override
  List<Object?> get props => [];
}

/// Ulanish ochildi — shundan keyin "onlayn" deyiladi.
final class StreamConnected extends KitchenEvent {
  const StreamConnected();
}

final class OrderCreated extends KitchenEvent {
  const OrderCreated(this.order);

  final KitchenOrder order;

  @override
  List<Object?> get props => [order];
}

final class OrderCancelled extends KitchenEvent {
  const OrderCancelled(this.orderId);

  final int orderId;

  @override
  List<Object?> get props => [orderId];
}

final class SummaryChanged extends KitchenEvent {
  const SummaryChanged(this.summary);

  final KitchenSummary summary;

  @override
  List<Object?> get props => [summary];
}
