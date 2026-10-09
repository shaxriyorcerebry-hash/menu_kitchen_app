import 'dart:async';
import 'dart:math';

import 'package:menu_kitchen_app/core/error/exceptions.dart';
import 'package:menu_kitchen_app/features/kitchen/data/datasources/kitchen_data_source.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_event_model.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_order_model.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/kitchen_summary_model.dart';
import 'package:menu_kitchen_app/features/kitchen/data/models/order_enums_json.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';

/// Backend hali yo'q — oshxona serverining simulyatsiyasi.
///
/// Ma'lumot server kabi JSON ko'rinishida saqlanadi va har javobda
/// `fromJson` dan o'tadi: modellar mapping'i shu yerda ham sinaladi.
class KitchenMockDataSource implements KitchenDataSource {
  KitchenMockDataSource({
    required this._serverNow,
    this.latency = const Duration(milliseconds: 300),
    this.eventInterval = const Duration(seconds: 8),
    this.disconnectChance = 0,
    int seedOrders = 20,
    Random? random,
  }) : _random = random ?? Random() {
    _seed(seedOrders);
    _wasClosed = _isClosed;
  }

  static const set1Name = 'Set 1 — Osh + salat';
  static const set2Name = 'Set 2 — Lag\'mon + somsa';
  static const _deadlineMinutes = 13 * 60; // BR-2: 13:00

  /// Server vaqti (Asia/Tashkent devor soati).
  final DateTime Function() _serverNow;
  final Duration latency;

  /// Yangi buyurtma/bekor qilish hodisasi oralig'i. `Duration.zero` —
  /// hodisa yo'q (testlar uchun).
  final Duration eventInterval;

  /// Har hodisada oqim uzilish ehtimoli (0..1) — qayta ulanishni ko'rish uchun.
  final double disconnectChance;
  final Random _random;

  final List<Map<String, dynamic>> _orders = [];
  final Set<String> _usedNumbers = {};
  int _nextId = 1001;
  late bool _wasClosed;

  bool get _isClosed {
    final now = _serverNow();
    return now.hour * 60 + now.minute >= _deadlineMinutes;
  }

  String get _today {
    final now = _serverNow();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  // ---------------------------------------------------------------- API

  @override
  Future<KitchenSummaryModel> getSummary() async {
    await Future<void>.delayed(latency);
    return KitchenSummaryModel.fromJson(_summaryJson());
  }

  @override
  Future<List<KitchenOrderModel>> getOrders({
    required Set<OrderStatus> statuses,
  }) async {
    await Future<void>.delayed(latency);
    final wanted = statuses.map(orderStatusToJson).toSet();
    return [
      for (final o in _orders)
        if (wanted.contains(o['status'])) KitchenOrderModel.fromJson(o),
    ];
  }

  @override
  Future<KitchenOrderModel> markReady(int orderId) async {
    await Future<void>.delayed(latency);
    final order = _find(orderId);
    _ensureAccepted(order);
    order['status'] = 'ready';
    return KitchenOrderModel.fromJson(order);
  }

  @override
  Future<List<KitchenOrderModel>> markReadyBulk(List<int> orderIds) async {
    await Future<void>.delayed(latency);
    // Tranzaksiya kabi: avval hammasi tekshiriladi, keyin o'zgartiriladi
    final orders = orderIds.map(_find).toList();
    orders.forEach(_ensureAccepted);
    for (final o in orders) {
      o['status'] = 'ready';
    }
    return orders.map(KitchenOrderModel.fromJson).toList();
  }

  @override
  Stream<KitchenEvent> events() {
    Timer? timer;
    late final StreamController<KitchenEvent> controller;
    controller = StreamController<KitchenEvent>(
      onListen: () {
        _emit(controller, {'type': 'hello'});
        if (eventInterval > Duration.zero) {
          timer = Timer.periodic(eventInterval, (t) {
            if (_random.nextDouble() < disconnectChance) {
              t.cancel();
              controller
                ..addError(const StreamDisconnectedException('mock uzilish'))
                ..close();
              return;
            }
            _tick(controller);
          });
        }
      },
      // `close()` qaytarilmaydi: done yetkazilishi onCancel'ni kutadi —
      // o'zaro kutish (deadlock) bo'lardi
      onCancel: () => timer?.cancel(),
    );
    return controller.stream;
  }

  // ------------------------------------------------------------ ichki

  Map<String, dynamic> _find(int id) =>
      _orders.where((o) => o['id'] == id).firstOrNull ??
      (throw const ServerException(404, 'Buyurtma topilmadi.'));

  /// BR-14: oshxona faqat `accepted → ready` qila oladi.
  void _ensureAccepted(Map<String, dynamic> order) {
    final number = order['number'];
    switch (order['status']) {
      case 'accepted':
        return;
      case 'ready':
        throw ServerException(409, '№$number allaqachon tayyor.');
      case 'cancelled':
        throw ServerException(409, '№$number bekor qilingan.');
      default:
        throw ServerException(
          409,
          '№$number holatini o\'zgartirib bo\'lmaydi.',
        );
    }
  }

  void _emit(StreamController<KitchenEvent> c, Map<String, dynamic> json) {
    final event = KitchenEventModel.fromJson(json);
    if (event != null && !c.isClosed) c.add(event);
  }

  void _tick(StreamController<KitchenEvent> c) {
    final closed = _isClosed;
    if (closed) {
      // Deadline o'tdi: yangi buyurtma ham, bekor qilish ham yo'q (BR-3, BR-4).
      // Faqat yopilgan payt bir marta xabar beriladi.
      if (!_wasClosed) _emit(c, _summaryEvent());
      _wasClosed = true;
      return;
    }
    _wasClosed = false;

    final cancellable = _orders
        .where((o) => o['status'] == 'accepted' && o['order_type'] == 'daily')
        .toList();
    if (cancellable.isNotEmpty && _random.nextDouble() < 0.2) {
      final order = cancellable[_random.nextInt(cancellable.length)];
      order['status'] = 'cancelled';
      _emit(c, {'type': 'order.cancelled', 'order_id': order['id']});
    } else {
      final order = _newOrder(_serverNow());
      _orders.add(order);
      _emit(c, {'type': 'order.created', 'order': order});
    }
    _emit(c, _summaryEvent());
  }

  Map<String, dynamic> _summaryEvent() => {
    'type': 'summary.changed',
    'summary': _summaryJson(),
  };

  Map<String, dynamic> _summaryJson() {
    final active = _orders.where((o) => o['status'] != 'cancelled');
    var daily = 0;
    var package = 0;
    final bySet = {1: 0, 2: 0};
    for (final o in active) {
      for (final item in (o['items'] as List).cast<Map<String, dynamic>>()) {
        final qty = item['qty'] as int;
        bySet.update(item['set_slot'] as int, (v) => v + qty);
        if (o['order_type'] == 'package') {
          package += qty;
        } else {
          daily += qty;
        }
      }
    }
    return {
      'date': _today,
      'total_portions': daily + package,
      'orders_count': active.length,
      'ready_count': active.where((o) => o['status'] == 'ready').length,
      'by_type': {'daily': daily, 'package': package},
      'by_set': [
        {'set_slot': 1, 'set_name': set1Name, 'count': bySet[1]},
        {'set_slot': 2, 'set_name': set2Name, 'count': bySet[2]},
      ],
      'is_closed': _isClosed,
    };
  }

  /// Bugungi boshlang'ich buyurtmalar: 08:00 dan har ~13 daqiqada bittadan.
  /// Eng eskilari tayyor, bittasi bekor qilingan.
  void _seed(int count) {
    final now = _serverNow();
    final start = DateTime.utc(now.year, now.month, now.day, 8);
    for (var i = 0; i < count; i++) {
      final order = _newOrder(start.add(Duration(minutes: 13 * i)));
      if (i < count ~/ 5) order['status'] = 'ready';
      if (i == count ~/ 2 && order['order_type'] == 'daily') {
        order['status'] = 'cancelled';
      }
      _orders.add(order);
    }
  }

  Map<String, dynamic> _newOrder(DateTime tashkentTime) {
    final isPackage = _random.nextDouble() < 0.3;
    final List<Map<String, dynamic>> items;
    if (isPackage) {
      // BR-10: paketda bitta set, kuniga bitta porsiya
      final slot = _random.nextInt(2) + 1;
      items = [_item(slot, 1)];
    } else {
      final slots = switch (_random.nextInt(3)) {
        0 => [1],
        1 => [2],
        _ => [1, 2],
      };
      items = [for (final s in slots) _item(s, _random.nextInt(3) + 1)];
    }
    return {
      'id': _nextId++,
      'number': _uniqueNumber(),
      'order_type': isPackage ? 'package' : 'daily',
      'payment_type': isPackage
          ? 'prepaid'
          : (_random.nextBool() ? 'cash' : 'card_transfer'),
      'status': 'accepted',
      'items': items,
      'created_at':
          '${tashkentTime.toIso8601String().replaceAll('Z', '')}'
          '+05:00',
    };
  }

  Map<String, dynamic> _item(int slot, int qty) => {
    'set_slot': slot,
    'set_name': slot == 1 ? set1Name : set2Name,
    'qty': qty,
  };

  /// BR-5: 7 xonali, kun ichida noyob.
  String _uniqueNumber() {
    while (true) {
      final n = (1000000 + _random.nextInt(9000000)).toString();
      if (_usedNumbers.add(n)) return n;
    }
  }
}
