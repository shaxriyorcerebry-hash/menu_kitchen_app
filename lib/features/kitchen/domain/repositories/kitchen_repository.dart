import 'package:menu_kitchen_app/core/utils/typedefs.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_summary.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

abstract interface class KitchenRepository {
  ResultFuture<KitchenSummary> getSummary();

  ResultFuture<List<KitchenOrder>> getOrders({
    required Set<OrderStatus> statuses,
  });

  /// Faqat `accepted → ready` (BR-14), aks holda `ConflictFailure`.
  ResultFuture<KitchenOrder> markReady(int orderId);

  /// Hammasi yoki hech biri: bittasi ham `accepted` bo'lmasa — 409.
  ResultFuture<List<KitchenOrder>> markReadyBulk(List<int> orderIds);

  /// Real-time hodisalar. Xato `Failure` sifatida keladi; oqim uzilsa
  /// (xato yoki `done`) chaqiruvchi qayta ulanadi.
  Stream<KitchenEvent> events();
}
