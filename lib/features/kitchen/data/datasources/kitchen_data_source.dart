import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_order_model.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_summary_model.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

/// Oshxona endpointlari (Tizim kontrakti, "Oshxona" bo'limi).
///
/// Hozir [KitchenMockDataSource], backend tayyor bo'lganda remote bilan
/// almashadi. Xatolar — `ServerException` (HTTP kod bilan).
abstract interface class KitchenDataSource {
  /// `GET /kitchen/summary`
  Future<KitchenSummaryModel> getSummary();

  /// `GET /kitchen/orders?status=accepted,ready`
  Future<List<KitchenOrderModel>> getOrders({
    required Set<OrderStatus> statuses,
  });

  /// `POST /kitchen/orders/{id}/ready`
  Future<KitchenOrderModel> markReady(int orderId);

  /// `POST /kitchen/orders/ready` — `{"order_ids": [...]}`
  Future<List<KitchenOrderModel>> markReadyBulk(List<int> orderIds);

  /// `WS/SSE /kitchen/stream`
  Stream<KitchenEvent> events();
}
