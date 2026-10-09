import 'package:flutter_test/flutter_test.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_event_model.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_order_model.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_summary_model.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

final _orderJson = <String, dynamic>{
  'id': 1001,
  'number': '0482193',
  'order_type': 'daily',
  'payment_type': 'card_transfer',
  'status': 'on_the_way',
  'items': [
    {'set_slot': 1, 'set_name': 'Set 1 — Osh + salat', 'qty': 2},
    {'set_slot': 2, 'set_name': 'Set 2 — Lag\'mon + somsa', 'qty': 1},
  ],
  'created_at': '2026-10-09T10:15:00.000Z',
};

final _summaryJson = <String, dynamic>{
  'date': '2026-10-09',
  'total_portions': 79,
  'orders_count': 52,
  'ready_count': 12,
  'by_type': {'daily': 55, 'package': 24},
  'by_set': [
    {'set_slot': 1, 'set_name': 'Set 1 — Osh + salat', 'count': 48},
    {'set_slot': 2, 'set_name': 'Set 2 — Lag\'mon + somsa', 'count': 31},
  ],
  'is_closed': true,
};

void main() {
  group('KitchenOrderModel', () {
    test('snake_case enum\'lar va 7 xonali raqam (boshida 0) o\'qiladi', () {
      final order = KitchenOrderModel.fromJson(_orderJson);
      expect(order.number, '0482193');
      expect(order.orderType, OrderType.daily);
      expect(order.paymentType, PaymentType.cardTransfer);
      expect(order.status, OrderStatus.onTheWay);
      expect(order.items.first.setSlot, 1);
      expect(order.totalQty, 3);
      expect(order.isPrepaid, isFalse);
    });

    test('toJson — kontrakt shakliga qaytadi', () {
      expect(KitchenOrderModel.fromJson(_orderJson).toJson(), _orderJson);
    });

    test('paket yoki prepaid — "To\'langan"', () {
      final package = KitchenOrderModel.fromJson({
        ..._orderJson,
        'order_type': 'package',
        'payment_type': 'prepaid',
      });
      expect(package.isPrepaid, isTrue);
    });

    test('noma\'lum holat — FormatException', () {
      expect(
        () => KitchenOrderModel.fromJson({..._orderJson, 'status': 'cooking'}),
        throwsFormatException,
      );
    });
  });

  test('KitchenSummaryModel — JSON ↔ model', () {
    final summary = KitchenSummaryModel.fromJson(_summaryJson);
    expect(summary.totalPortions, 79);
    expect(summary.dailyPortions, 55);
    expect(summary.packagePortions, 24);
    expect(summary.sets.map((s) => s.count), [48, 31]);
    expect(summary.isClosed, isTrue);
    expect(summary.toJson(), _summaryJson);
  });

  group('KitchenEventModel', () {
    test('hodisa turlari', () {
      expect(
        KitchenEventModel.fromJson({'type': 'hello'}),
        const StreamConnected(),
      );
      expect(
        KitchenEventModel.fromJson({'type': 'order.cancelled', 'order_id': 5}),
        const OrderCancelled(5),
      );
      final created = KitchenEventModel.fromJson({
        'type': 'order.created',
        'order': _orderJson,
      });
      expect((created! as OrderCreated).order.id, 1001);
      final changed = KitchenEventModel.fromJson({
        'type': 'summary.changed',
        'summary': _summaryJson,
      });
      expect((changed! as SummaryChanged).summary.totalPortions, 79);
    });

    test('noma\'lum tur — null (eski klient yiqilmaydi)', () {
      expect(KitchenEventModel.fromJson({'type': 'menu.changed'}), isNull);
    });
  });
}
