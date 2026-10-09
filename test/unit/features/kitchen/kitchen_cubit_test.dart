import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:menu_kitchen_app/core/error/failures.dart';
import 'package:menu_kitchen_app/core/utils/typedefs.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_summary.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/repositories/kitchen_repository.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/cubit/kitchen_cubit.dart';

KitchenOrder _order(int id, {OrderStatus status = OrderStatus.accepted}) =>
    KitchenOrder(
      id: id,
      number: '${1000000 + id}',
      orderType: OrderType.daily,
      paymentType: PaymentType.cash,
      status: status,
      items: const [OrderItem(setSlot: 1, setName: 'Set 1', qty: 1)],
      createdAt: DateTime.utc(2026, 10, 9, 9, id),
    );

KitchenSummary _summary({int total = 3, bool closed = false}) => KitchenSummary(
  date: '2026-10-09',
  totalPortions: total,
  ordersCount: total,
  readyCount: 0,
  dailyPortions: total,
  packagePortions: 0,
  sets: [SetCount(setSlot: 1, setName: 'Set 1', count: total)],
  isClosed: closed,
);

/// Boshqariladigan soxta repository: oqimni test o'zi to'ldiradi.
class _FakeRepository implements KitchenRepository {
  _FakeRepository(this.orders);

  List<KitchenOrder> orders;
  KitchenSummary summary = _summary();
  Failure? readyFailure;
  int fetchCalls = 0;
  int summaryCalls = 0;
  final streams = <StreamController<KitchenEvent>>[];

  @override
  ResultFuture<KitchenSummary> getSummary() async {
    summaryCalls++;
    return Right(summary);
  }

  @override
  ResultFuture<List<KitchenOrder>> getOrders({
    required Set<OrderStatus> statuses,
  }) async {
    fetchCalls++;
    return Right(orders.where((o) => statuses.contains(o.status)).toList());
  }

  @override
  ResultFuture<KitchenOrder> markReady(int orderId) async {
    final failure = readyFailure;
    if (failure != null) return Left(failure);
    final order = orders
        .firstWhere((o) => o.id == orderId)
        .copyWith(status: OrderStatus.ready);
    orders = [for (final o in orders) o.id == orderId ? order : o];
    return Right(order);
  }

  @override
  ResultFuture<List<KitchenOrder>> markReadyBulk(List<int> orderIds) async {
    final failure = readyFailure;
    if (failure != null) return Left(failure);
    final updated = <KitchenOrder>[];
    for (final id in orderIds) {
      updated.add((await markReady(id)).getOrElse((_) => fail('kutilmagan')));
    }
    return Right(updated);
  }

  @override
  Stream<KitchenEvent> events() {
    final controller = StreamController<KitchenEvent>();
    streams.add(controller);
    return controller.stream;
  }
}

Future<void> _wait([int ms = 0]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  late _FakeRepository repository;
  late KitchenCubit cubit;

  setUp(() {
    repository = _FakeRepository([
      _order(1),
      _order(2),
      _order(3, status: OrderStatus.ready),
    ]);
    cubit = KitchenCubit(
      repository,
      pollInterval: const Duration(milliseconds: 20),
      reconnectBase: const Duration(milliseconds: 60),
    );
  });

  tearDown(() => cubit.close());

  test('start — yuklanadi, hello kelgach onlayn', () async {
    await cubit.start();
    expect(cubit.state.status, KitchenStatus.success);
    expect(cubit.state.summary?.totalPortions, 3);
    expect(cubit.state.visibleOrders.map((o) => o.id), [1, 2]);
    expect(cubit.state.connection, LiveConnection.connecting);

    repository.streams.single.add(const StreamConnected());
    await _wait();
    expect(cubit.state.connection, LiveConnection.online);
  });

  test('real-time: yangi buyurtma, bekor qilish, summary', () async {
    await cubit.start();
    final stream = repository.streams.single;
    cubit.toggleSelected(2);

    stream
      ..add(OrderCreated(_order(4)))
      ..add(const OrderCancelled(2))
      ..add(SummaryChanged(_summary(total: 4)));
    await _wait();

    expect(cubit.state.visibleOrders.map((o) => o.id), [1, 4]);
    expect(cubit.state.selectedIds, isEmpty);
    expect(cubit.state.summary?.totalPortions, 4);
  });

  test('markReady — tayyorga o\'tadi, xabar, summary yangilanadi', () async {
    await cubit.start();
    final summaryCalls = repository.summaryCalls;
    await cubit.markReady(1);
    await _wait();

    expect(
      cubit.state.orders.firstWhere((o) => o.id == 1).status,
      OrderStatus.ready,
    );
    expect(cubit.state.visibleOrders.map((o) => o.id), [2]);
    expect(cubit.state.processingIds, isEmpty);
    expect(repository.summaryCalls, summaryCalls + 1);
  });

  test('markReady — notice "Mijozga xabar yuborildi"', () async {
    await cubit.start();
    final notice = expectLater(
      cubit.stream.map((s) => s.notice?.message),
      emitsThrough(contains('Mijozga xabar yuborildi')),
    );
    await cubit.markReady(1);
    await notice;
  });

  test('markReady 409 — xato xabari va ro\'yxat qayta olinadi', () async {
    await cubit.start();
    final fetches = repository.fetchCalls;
    repository.readyFailure = const ConflictFailure('№1000001 bekor qilingan.');
    final notice = expectLater(
      cubit.stream.map((s) => s.notice),
      emitsThrough(
        isA<KitchenNotice>()
            .having((n) => n.isError, 'isError', isTrue)
            .having((n) => n.message, 'message', '№1000001 bekor qilingan.'),
      ),
    );
    await cubit.markReady(1);
    await notice;
    await _wait();
    expect(repository.fetchCalls, fetches + 1);
    expect(cubit.state.processingIds, isEmpty);
  });

  test('bulk — tanlanganlar tayyor, tanlash rejimi yopiladi', () async {
    await cubit.start();
    cubit
      ..toggleSelected(1)
      ..toggleSelected(2)
      ..toggleSelected(3); // tayyor buyurtma tanlanmaydi
    expect(cubit.state.selecting, isTrue);
    expect(cubit.state.selectedIds, {1, 2});

    await cubit.markSelectedReady();
    expect(cubit.state.countOf(OrderStatus.ready), 3);
    expect(cubit.state.selecting, isFalse);
    expect(cubit.state.selectedIds, isEmpty);
    expect(cubit.state.bulkSubmitting, isFalse);
  });

  test('bulk 409 — tanlov saqlanadi, xato xabari', () async {
    await cubit.start();
    cubit.selectAllAccepted();
    repository.readyFailure = const ConflictFailure();
    await cubit.markSelectedReady();
    expect(cubit.state.notice?.isError, isTrue);
    expect(cubit.state.countOf(OrderStatus.ready), 1);
    expect(cubit.state.bulkSubmitting, isFalse);
  });

  test('filtr almashsa tanlov tozalanadi', () async {
    await cubit.start();
    cubit
      ..toggleSelected(1)
      ..setFilter(OrderStatus.ready);
    expect(cubit.state.visibleOrders.map((o) => o.id), [3]);
    expect(cubit.state.selecting, isFalse);
    expect(cubit.state.selectedIds, isEmpty);
  });

  test(
    'uzilish → qayta ulanmoqda + polling, backoff\'dan keyin ulanadi',
    () async {
      await cubit.start();
      repository.streams.single.add(const StreamConnected());
      await _wait();

      repository.streams.single.addError(const ConnectionFailure());
      await _wait();
      expect(cubit.state.connection, LiveConnection.reconnecting);

      // Polling (20 ms): yangi buyurtma so'rov orqali keladi
      final fetches = repository.fetchCalls;
      repository.orders = [...repository.orders, _order(5)];
      await _wait(30);
      expect(repository.fetchCalls, greaterThan(fetches));
      expect(cubit.state.visibleOrders.map((o) => o.id), contains(5));

      // Backoff (60 ms) dan keyin yangi ulanish
      await _wait(50);
      expect(repository.streams.length, 2);
      repository.streams.last.add(const StreamConnected());
      await _wait();
      expect(cubit.state.connection, LiveConnection.online);

      // Onlayn — polling to'xtaydi
      final afterOnline = repository.fetchCalls;
      await _wait(50);
      expect(repository.fetchCalls, afterOnline);
    },
  );

  test('server oqimni yopsa (done) — qayta ulanadi', () async {
    await cubit.start();
    await repository.streams.single.close();
    await _wait();
    expect(cubit.state.connection, LiveConnection.reconnecting);
  });
}
