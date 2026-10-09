import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_order_model.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_summary_model.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';

/// `/kitchen/stream` xabari: `{"type": "...", ...}`.
///
/// `KitchenEvent` — sealed, data qatlamida meros olib bo'lmaydi,
/// shuning uchun model o'rniga mapper.
abstract final class KitchenEventModel {
  /// Noma'lum `type` → `null` (server yangi hodisa qo'shsa eski klient
  /// yiqilmasin).
  static KitchenEvent? fromJson(Map<String, dynamic> json) =>
      switch (json['type']) {
        'hello' => const StreamConnected(),
        'order.created' => OrderCreated(
          KitchenOrderModel.fromJson(json['order'] as Map<String, dynamic>),
        ),
        'order.cancelled' => OrderCancelled(json['order_id'] as int),
        'summary.changed' => SummaryChanged(
          KitchenSummaryModel.fromJson(json['summary'] as Map<String, dynamic>),
        ),
        _ => null,
      };
}
