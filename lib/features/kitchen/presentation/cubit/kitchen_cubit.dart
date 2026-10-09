import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_kitchen_app/core/error/failures.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_event.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_order.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_summary.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/entities/order_enums.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/repositories/kitchen_repository.dart';

part 'kitchen_state.dart';

/// Oshxona ekrani: monitoring + buyurtmalar + real-time oqim.
///
/// Oqim uzilsa — backoff bilan qayta ulanadi, ulanguncha har
/// [_pollInterval] da so'rov bilan yangilanadi (fallback polling).
class KitchenCubit extends Cubit<KitchenState> {
  KitchenCubit(
    this._repository, {
    this._pollInterval = const Duration(seconds: 30),
    this._reconnectBase = const Duration(seconds: 1),
    this._reconnectMax = const Duration(seconds: 30),
  }) : super(const KitchenState());

  final KitchenRepository _repository;
  final Duration _pollInterval;
  final Duration _reconnectBase;
  final Duration _reconnectMax;

  static const _activeStatuses = {OrderStatus.accepted, OrderStatus.ready};

  StreamSubscription<KitchenEvent>? _events;
  Timer? _reconnectTimer;
  Timer? _pollTimer;
  int _attempt = 0;
  int _noticeSeq = 0;

  /// Avval oqimga ulanadi — yuklash paytidagi hodisalar ham tushib qolmasin.
  Future<void> start() async {
    _connect();
    await load();
  }

  Future<void> load() async {
    if (state.status != KitchenStatus.success) {
      emit(state.copyWith(status: KitchenStatus.loading));
    }
    await _fetch(silent: false);
  }

  // ------------------------------------------------------------ tayyor

  Future<void> markReady(int orderId) async {
    if (state.processingIds.contains(orderId)) return;
    emit(state.copyWith(processingIds: {...state.processingIds, orderId}));
    final result = await _repository.markReady(orderId);
    if (isClosed) return;
    final processing = {...state.processingIds}..remove(orderId);
    result.match(
      (failure) => _onActionFailure(failure, processingIds: processing),
      (order) {
        emit(
          state.copyWith(
            processingIds: processing,
            orders: _upsert(state.orders, [order]),
            selectedIds: {...state.selectedIds}..remove(orderId),
            notice: _notice('№${order.number} tayyor. Mijozga xabar yuborildi'),
          ),
        );
        _refreshSummary();
      },
    );
  }

  Future<void> markSelectedReady() async {
    final ids = state.selectedIds.toList();
    if (ids.isEmpty || state.bulkSubmitting) return;
    emit(
      state.copyWith(
        bulkSubmitting: true,
        processingIds: {...state.processingIds, ...ids},
      ),
    );
    final result = await _repository.markReadyBulk(ids);
    if (isClosed) return;
    final processing = state.processingIds.difference(ids.toSet());
    result.match(
      (failure) => _onActionFailure(
        failure,
        processingIds: processing,
        bulkSubmitting: false,
      ),
      (orders) {
        emit(
          state.copyWith(
            bulkSubmitting: false,
            processingIds: processing,
            orders: _upsert(state.orders, orders),
            selecting: false,
            selectedIds: const {},
            notice: _notice(
              '${orders.length} ta buyurtma tayyor. '
              'Mijozlarga xabar yuborildi',
            ),
          ),
        );
        _refreshSummary();
      },
    );
  }

  void _onActionFailure(
    Failure failure, {
    required Set<int> processingIds,
    bool? bulkSubmitting,
  }) {
    emit(
      state.copyWith(
        processingIds: processingIds,
        bulkSubmitting: bulkSubmitting,
        notice: _notice(failure.message, isError: true),
      ),
    );
    // 409 — lokal ro'yxat eskirgan (boshqa planshet yoki bekor qilish)
    if (failure is ConflictFailure) _fetch(silent: true);
  }

  // ----------------------------------------------------------- tanlash

  void setFilter(OrderStatus filter) {
    if (filter == state.filter) return;
    // Ko'p tanlash faqat "Qabul qilindi" uchun ma'noli
    emit(
      state.copyWith(filter: filter, selecting: false, selectedIds: const {}),
    );
  }

  void toggleSelecting() =>
      emit(state.copyWith(selecting: !state.selecting, selectedIds: const {}));

  void toggleSelected(int orderId) {
    final order = state.orders.where((o) => o.id == orderId).firstOrNull;
    if (order == null || order.status != OrderStatus.accepted) return;
    final selected = {...state.selectedIds};
    if (!selected.remove(orderId)) selected.add(orderId);
    emit(state.copyWith(selecting: true, selectedIds: selected));
  }

  void selectAllAccepted() => emit(
    state.copyWith(
      selecting: true,
      selectedIds: {
        for (final o in state.orders)
          if (o.status == OrderStatus.accepted) o.id,
      },
    ),
  );

  void clearSelection() =>
      emit(state.copyWith(selecting: false, selectedIds: const {}));

  // ------------------------------------------------------ real-time

  void _connect() {
    _reconnectTimer?.cancel();
    _events?.cancel();
    _events = _repository.events().listen(
      _onEvent,
      onError: (Object _) => _onDisconnected(),
      onDone: _onDisconnected,
      cancelOnError: true,
    );
  }

  void _onDisconnected() {
    if (isClosed) return;
    _events = null;
    emit(state.copyWith(connection: LiveConnection.reconnecting));
    _pollTimer ??= Timer.periodic(_pollInterval, (_) => _fetch(silent: true));
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_backoff(_attempt++), _connect);
  }

  /// 1, 2, 4, 8 ... soniya, [_reconnectMax] dan oshmaydi.
  Duration _backoff(int attempt) {
    final ms = _reconnectBase.inMilliseconds * pow(2, min(attempt, 10));
    return Duration(
      milliseconds: min(ms.toInt(), _reconnectMax.inMilliseconds),
    );
  }

  void _onEvent(KitchenEvent event) {
    if (isClosed) return;
    switch (event) {
      case StreamConnected():
        final wasOffline = state.connection == LiveConnection.reconnecting;
        _attempt = 0;
        _pollTimer?.cancel();
        _pollTimer = null;
        emit(state.copyWith(connection: LiveConnection.online));
        // Uzilish paytida o'tkazib yuborilgan hodisalar o'rniga to'liq yangilash
        if (wasOffline) _fetch(silent: true);
      case OrderCreated(:final order):
        if (!_activeStatuses.contains(order.status)) return;
        emit(state.copyWith(orders: _upsert(state.orders, [order])));
      case OrderCancelled(:final orderId):
        emit(
          state.copyWith(
            orders: state.orders.where((o) => o.id != orderId).toList(),
            selectedIds: {...state.selectedIds}..remove(orderId),
          ),
        );
      case SummaryChanged(:final summary):
        emit(state.copyWith(summary: summary));
    }
  }

  // --------------------------------------------------------- yuklash

  Future<void> _fetch({required bool silent}) async {
    final (summaryResult, ordersResult) = await (
      _repository.getSummary(),
      _repository.getOrders(statuses: _activeStatuses),
    ).wait;
    if (isClosed) return;

    final failure =
        summaryResult.getLeft().toNullable() ??
        ordersResult.getLeft().toNullable();
    final summary = summaryResult.getRight().toNullable();
    final orders = ordersResult.getRight().toNullable();
    if (failure != null || summary == null || orders == null) {
      final message = failure?.message ?? const UnknownFailure().message;
      if (state.status == KitchenStatus.success) {
        // Ekranda ma'lumot bor — uni o'chirmaymiz, faqat xabar
        if (!silent) {
          emit(state.copyWith(notice: _notice(message, isError: true)));
        }
      } else {
        emit(
          state.copyWith(status: KitchenStatus.failure, errorMessage: message),
        );
      }
      return;
    }

    final activeIds = {
      for (final o in orders)
        if (o.status == OrderStatus.accepted) o.id,
    };
    emit(
      state.copyWith(
        status: KitchenStatus.success,
        summary: summary,
        orders: _sorted(orders),
        selectedIds: state.selectedIds.intersection(activeIds),
      ),
    );
  }

  Future<void> _refreshSummary() async {
    final result = await _repository.getSummary();
    if (isClosed) return;
    result.match((_) {}, (summary) => emit(state.copyWith(summary: summary)));
  }

  KitchenNotice _notice(String message, {bool isError = false}) =>
      KitchenNotice(message, isError: isError, id: ++_noticeSeq);

  static List<KitchenOrder> _upsert(
    List<KitchenOrder> current,
    List<KitchenOrder> changed,
  ) {
    final byId = {for (final o in current) o.id: o};
    for (final o in changed) {
      byId[o.id] = o;
    }
    return _sorted(byId.values);
  }

  static List<KitchenOrder> _sorted(Iterable<KitchenOrder> orders) =>
      orders.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  @override
  Future<void> close() {
    _reconnectTimer?.cancel();
    _pollTimer?.cancel();
    _events?.cancel();
    return super.close();
  }
}
