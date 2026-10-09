import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:menu_kitchen_app/core/error/failures.dart';
import 'package:menu_kitchen_app/features/kitchen/data/datasources/kitchen_mock_data_source.dart';
import 'package:menu_kitchen_app/features/kitchen/data/repositories/kitchen_repository_impl.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

const _active = {OrderStatus.accepted, OrderStatus.ready};

KitchenRepositoryImpl _repository({
  int hour = 11,
  Duration eventInterval = Duration.zero,
  double disconnectChance = 0,
}) => KitchenRepositoryImpl(
  KitchenMockDataSource(
    serverNow: () => DateTime.utc(2026, 10, 9, hour, 30),
    latency: Duration.zero,
    eventInterval: eventInterval,
    disconnectChance: disconnectChance,
    random: Random(7),
  ),
);

Future<List<KitchenOrder>> _orders(
  KitchenRepositoryImpl repository, [
  Set<OrderStatus> statuses = _active,
]) async =>
    (await repository.getOrders(statuses: statuses))
        .getOrElse((f) => fail('Right kutilgan: $f'));

void main() {
  test('mock: 7 xonali noyob raqamlar, accepted va ready aralash', () async {
    final orders = await _orders(_repository());
    expect(orders.length, inInclusiveRange(15, 25));
    expect(orders.every((o) => RegExp(r'^\d{7}$').hasMatch(o.number)), isTrue);
    expect(orders.map((o) => o.number).toSet().length, orders.length);
    expect(orders.any((o) => o.status == OrderStatus.ready), isTrue);
    expect(orders.any((o) => o.status == OrderStatus.accepted), isTrue);
    expect(orders.any((o) => o.isPrepaid), isTrue);
  });

  test('summary — bekor qilinmaganlar porsiyasi bilan mos', () async {
    final repository = _repository();
    final orders = await _orders(repository);
    final summary = (await repository.getSummary()).getOrElse(
      (f) => fail('$f'),
    );
    final portions = orders.fold(0, (sum, o) => sum + o.totalQty);
    expect(summary.totalPortions, portions);
    expect(summary.dailyPortions + summary.packagePortions, portions);
    expect(summary.sets.fold(0, (sum, s) => sum + s.count), portions);
    expect(summary.ordersCount, orders.length);
    expect(summary.date, '2026-10-09');
    expect(summary.isClosed, isFalse);
  });

  test('server soati 13:00 dan keyin — is_closed', () async {
    final summary = (await _repository(
      hour: 13,
    ).getSummary()).getOrElse((f) => fail('$f'));
    expect(summary.isClosed, isTrue);
  });

  test(
    'markReady: accepted → ready, qayta → ConflictFailure (BR-14)',
    () async {
      final repository = _repository();
      final order = (await _orders(repository, {OrderStatus.accepted})).first;

      final ready = await repository.markReady(order.id);
      expect(ready.getRight().toNullable()?.status, OrderStatus.ready);

      final again = await repository.markReady(order.id);
      expect(again.getLeft().toNullable(), isA<ConflictFailure>());
    },
  );

  test('markReady noma\'lum id — NotFoundFailure', () async {
    final result = await _repository().markReady(999999);
    expect(result.getLeft().toNullable(), isA<NotFoundFailure>());
  });

  test('bulk: bittasi tayyor bo\'lsa — 409, hech biri o\'zgarmaydi', () async {
    final repository = _repository();
    final accepted = await _orders(repository, {OrderStatus.accepted});
    final readyOne = (await _orders(repository, {OrderStatus.ready})).first;
    final ids = [accepted[0].id, accepted[1].id, readyOne.id];

    final result = await repository.markReadyBulk(ids);
    expect(result.getLeft().toNullable(), isA<ConflictFailure>());
    final stillAccepted = await _orders(repository, {OrderStatus.accepted});
    expect(stillAccepted.map((o) => o.id), contains(accepted[0].id));

    final ok = await repository.markReadyBulk(ids.take(2).toList());
    expect(ok.getRight().toNullable()?.length, 2);
  });

  test('stream: hello → yangi buyurtma/bekor → summary.changed', () async {
    final repository = _repository(
      eventInterval: const Duration(milliseconds: 5),
    );
    final events = await repository.events().take(3).toList();
    expect(events.first, const StreamConnected());
    expect(events[1], anyOf(isA<OrderCreated>(), isA<OrderCancelled>()));
    expect(events[2], isA<SummaryChanged>());
  });

  test('stream: deadline\'dan keyin yangi buyurtma kelmaydi', () async {
    final repository = _repository(
      hour: 14,
      eventInterval: const Duration(milliseconds: 2),
    );
    final events = <KitchenEvent>[];
    final sub = repository.events().listen(events.add);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await sub.cancel();
    expect(events, [const StreamConnected()]);
  });

  test('stream uzilishi — ConnectionFailure', () async {
    final repository = _repository(
      eventInterval: const Duration(milliseconds: 2),
      disconnectChance: 1,
    );
    await expectLater(
      repository.events(),
      emitsInOrder([
        const StreamConnected(),
        emitsError(isA<ConnectionFailure>()),
        emitsDone,
      ]),
    );
  });
}
