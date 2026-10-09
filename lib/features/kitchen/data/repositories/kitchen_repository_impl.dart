import 'dart:async';

import 'package:menu_kitchen_app/core/utils/guard.dart';
import 'package:menu_kitchen_app/core/utils/typedefs.dart';
import 'package:menu_kitchen_app/features/kitchen/data/datasources/kitchen_data_source.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_summary.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/repositories/kitchen_repository.dart';

class KitchenRepositoryImpl implements KitchenRepository {
  const KitchenRepositoryImpl(this._dataSource);

  final KitchenDataSource _dataSource;

  @override
  ResultFuture<KitchenSummary> getSummary() => guard(_dataSource.getSummary);

  @override
  ResultFuture<List<KitchenOrder>> getOrders({
    required Set<OrderStatus> statuses,
  }) => guard(() => _dataSource.getOrders(statuses: statuses));

  @override
  ResultFuture<KitchenOrder> markReady(int orderId) =>
      guard(() => _dataSource.markReady(orderId));

  @override
  ResultFuture<List<KitchenOrder>> markReadyBulk(List<int> orderIds) =>
      guard(() => _dataSource.markReadyBulk(orderIds));

  @override
  Stream<KitchenEvent> events() => _dataSource.events().transform(
    StreamTransformer.fromHandlers(
      handleError: (error, stackTrace, sink) =>
          sink.addError(mapExceptionToFailure(error), stackTrace),
    ),
  );
}
