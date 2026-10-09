import 'package:equatable/equatable.dart';

/// Bitta set bo'yicha pishiriladigan porsiyalar soni.
final class SetCount extends Equatable {
  const SetCount({
    required this.setSlot,
    required this.setName,
    required this.count,
  });

  final int setSlot;
  final String setName;
  final int count;

  @override
  List<Object?> get props => [setSlot, setName, count];
}

/// `GET /kitchen/summary` — bugungi monitoring.
///
/// Sonlar **porsiya** (set × son), bekor qilinganlar kirmaydi.
class KitchenSummary extends Equatable {
  const KitchenSummary({
    required this.date,
    required this.totalPortions,
    required this.ordersCount,
    required this.readyCount,
    required this.dailyPortions,
    required this.packagePortions,
    required this.sets,
    required this.isClosed,
  });

  /// Server bo'yicha "bugun" (BR-1), `YYYY-MM-DD`.
  final String date;
  final int totalPortions;
  final int ordersCount;

  /// Tayyor bo'lgan buyurtmalar soni (porsiya emas).
  final int readyCount;
  final int dailyPortions;
  final int packagePortions;
  final List<SetCount> sets;

  /// Deadline o'tdi — sonlar yakuniy. Faqat server hal qiladi,
  /// qurilma soatiga qaralmaydi (BR-1).
  final bool isClosed;

  @override
  List<Object?> get props => [
    date,
    totalPortions,
    ordersCount,
    readyCount,
    dailyPortions,
    packagePortions,
    sets,
    isClosed,
  ];
}
