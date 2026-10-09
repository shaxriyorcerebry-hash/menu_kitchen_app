import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

// Kontraktdagi snake_case qiymatlar ↔ Dart enum'lari.
// `byName` ishlatilmaydi: `on_the_way`, `card_transfer` nomlari farq qiladi.

const _orderStatus = {
  'accepted': OrderStatus.accepted,
  'ready': OrderStatus.ready,
  'on_the_way': OrderStatus.onTheWay,
  'delivered': OrderStatus.delivered,
  'cancelled': OrderStatus.cancelled,
};

const _orderType = {'daily': OrderType.daily, 'package': OrderType.package};

const _paymentType = {
  'cash': PaymentType.cash,
  'card_transfer': PaymentType.cardTransfer,
  'prepaid': PaymentType.prepaid,
};

T _decode<T>(Map<String, T> table, Object? value, String field) =>
    table[value] ?? (throw FormatException('Noma\'lum $field qiymati: $value'));

String _encode<T>(Map<String, T> table, T value) =>
    table.entries.firstWhere((e) => e.value == value).key;

OrderStatus orderStatusFromJson(Object? v) =>
    _decode(_orderStatus, v, 'order_status');
String orderStatusToJson(OrderStatus v) => _encode(_orderStatus, v);

OrderType orderTypeFromJson(Object? v) => _decode(_orderType, v, 'order_type');
String orderTypeToJson(OrderType v) => _encode(_orderType, v);

PaymentType paymentTypeFromJson(Object? v) =>
    _decode(_paymentType, v, 'payment_type');
String paymentTypeToJson(PaymentType v) => _encode(_paymentType, v);
