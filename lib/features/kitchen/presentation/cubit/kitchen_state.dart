part of 'kitchen_cubit.dart';

enum KitchenStatus { initial, loading, success, failure }

/// Real-time oqim holati — ekranda kichik indikator.
enum LiveConnection { connecting, online, reconnecting }

/// Bir martalik xabar (snackbar). [id] — bir xil matn ketma-ket kelsa ham
/// listener ishlashi uchun.
final class KitchenNotice extends Equatable {
  const KitchenNotice(this.message, {required this.id, this.isError = false});

  final String message;
  final bool isError;
  final int id;

  @override
  List<Object?> get props => [message, isError, id];
}

final class KitchenState extends Equatable {
  const KitchenState({
    this.status = KitchenStatus.initial,
    this.summary,
    this.orders = const [],
    this.filter = OrderStatus.accepted,
    this.selecting = false,
    this.selectedIds = const {},
    this.processingIds = const {},
    this.bulkSubmitting = false,
    this.connection = LiveConnection.connecting,
    this.errorMessage,
    this.notice,
  });

  final KitchenStatus status;
  final KitchenSummary? summary;

  /// Bugungi `accepted` + `ready` buyurtmalar, eskisi birinchi (navbat).
  final List<KitchenOrder> orders;

  /// Ro'yxat tabi: Qabul qilindi / Tayyor.
  final OrderStatus filter;

  /// Ko'p tanlash rejimi (checkbox'lar ko'rinadi).
  final bool selecting;
  final Set<int> selectedIds;

  /// "Tayyor" so'rovi ketayotgan buyurtmalar — tugma bloklanadi.
  final Set<int> processingIds;
  final bool bulkSubmitting;
  final LiveConnection connection;
  final String? errorMessage;
  final KitchenNotice? notice;

  List<KitchenOrder> get visibleOrders =>
      orders.where((o) => o.status == filter).toList();

  int countOf(OrderStatus status) =>
      orders.where((o) => o.status == status).length;

  KitchenState copyWith({
    KitchenStatus? status,
    KitchenSummary? summary,
    List<KitchenOrder>? orders,
    OrderStatus? filter,
    bool? selecting,
    Set<int>? selectedIds,
    Set<int>? processingIds,
    bool? bulkSubmitting,
    LiveConnection? connection,
    String? errorMessage,
    KitchenNotice? notice,
  }) => KitchenState(
    status: status ?? this.status,
    summary: summary ?? this.summary,
    orders: orders ?? this.orders,
    filter: filter ?? this.filter,
    selecting: selecting ?? this.selecting,
    selectedIds: selectedIds ?? this.selectedIds,
    processingIds: processingIds ?? this.processingIds,
    bulkSubmitting: bulkSubmitting ?? this.bulkSubmitting,
    connection: connection ?? this.connection,
    // `??` yo'q — xato va xabar keyingi state'da tozalanishi kerak
    errorMessage: errorMessage,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    summary,
    orders,
    filter,
    selecting,
    selectedIds,
    processingIds,
    bulkSubmitting,
    connection,
    errorMessage,
    notice,
  ];
}
