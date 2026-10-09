import 'package:equatable/equatable.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

/// Buyurtmadagi bitta qator: qaysi set va nechta.
class OrderItem extends Equatable {
  const OrderItem({
    required this.setSlot,
    required this.setName,
    required this.qty,
  });

  /// 1 yoki 2 — kuniga ikkita set.
  final int setSlot;
  final String setName;
  final int qty;

  @override
  List<Object?> get props => [setSlot, setName, qty];
}

class KitchenOrder extends Equatable {
  const KitchenOrder({
    required this.id,
    required this.number,
    required this.orderType,
    required this.paymentType,
    required this.status,
    required this.items,
    required this.createdAt,
  });

  final int id;

  /// 7 xonali, kun ichida noyob (BR-5). Boshida 0 bo'lishi mumkin — String.
  final String number;
  final OrderType orderType;
  final PaymentType paymentType;
  final OrderStatus status;
  final List<OrderItem> items;
  final DateTime createdAt;

  /// "📦 To'langan" belgisi (BR-13).
  bool get isPrepaid =>
      orderType == OrderType.package || paymentType == PaymentType.prepaid;

  int get totalQty => items.fold(0, (sum, i) => sum + i.qty);

  KitchenOrder copyWith({OrderStatus? status}) => KitchenOrder(
    id: id,
    number: number,
    orderType: orderType,
    paymentType: paymentType,
    status: status ?? this.status,
    items: items,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    orderType,
    paymentType,
    status,
    items,
    createdAt,
  ];
}
