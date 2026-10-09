import 'package:menu_kitchen_app/features/kitchen/data/models/order_enums_json.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';

class OrderItemModel extends OrderItem {
  const OrderItemModel({
    required super.setSlot,
    required super.setName,
    required super.qty,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    setSlot: json['set_slot'] as int,
    setName: json['set_name'] as String,
    qty: json['qty'] as int,
  );

  factory OrderItemModel.fromEntity(OrderItem item) => OrderItemModel(
    setSlot: item.setSlot,
    setName: item.setName,
    qty: item.qty,
  );

  Map<String, dynamic> toJson() => {
    'set_slot': setSlot,
    'set_name': setName,
    'qty': qty,
  };
}

/// `GET /kitchen/orders` elementi.
class KitchenOrderModel extends KitchenOrder {
  const KitchenOrderModel({
    required super.id,
    required super.number,
    required super.orderType,
    required super.paymentType,
    required super.status,
    required super.items,
    required super.createdAt,
  });

  factory KitchenOrderModel.fromJson(Map<String, dynamic> json) =>
      KitchenOrderModel(
        id: json['id'] as int,
        number: json['number'] as String,
        orderType: orderTypeFromJson(json['order_type']),
        paymentType: paymentTypeFromJson(json['payment_type']),
        status: orderStatusFromJson(json['status']),
        items: [
          for (final item in json['items'] as List<dynamic>)
            OrderItemModel.fromJson(item as Map<String, dynamic>),
        ],
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  factory KitchenOrderModel.fromEntity(KitchenOrder order) => KitchenOrderModel(
    id: order.id,
    number: order.number,
    orderType: order.orderType,
    paymentType: order.paymentType,
    status: order.status,
    items: order.items,
    createdAt: order.createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'order_type': orderTypeToJson(orderType),
    'payment_type': paymentTypeToJson(paymentType),
    'status': orderStatusToJson(status),
    'items': [for (final i in items) OrderItemModel.fromEntity(i).toJson()],
    'created_at': createdAt.toIso8601String(),
  };
}
