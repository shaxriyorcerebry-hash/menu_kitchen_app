import 'package:menu_kitchen_app/features/kitchen/domain/entities/kitchen_summary.dart';

/// `GET /kitchen/summary` javobi.
class KitchenSummaryModel extends KitchenSummary {
  const KitchenSummaryModel({
    required super.date,
    required super.totalPortions,
    required super.ordersCount,
    required super.readyCount,
    required super.dailyPortions,
    required super.packagePortions,
    required super.sets,
    required super.isClosed,
  });

  factory KitchenSummaryModel.fromJson(Map<String, dynamic> json) {
    final byType = json['by_type'] as Map<String, dynamic>;
    return KitchenSummaryModel(
      date: json['date'] as String,
      totalPortions: json['total_portions'] as int,
      ordersCount: json['orders_count'] as int,
      readyCount: json['ready_count'] as int,
      dailyPortions: byType['daily'] as int,
      packagePortions: byType['package'] as int,
      sets: [
        for (final s in json['by_set'] as List<dynamic>)
          SetCount(
            setSlot: (s as Map<String, dynamic>)['set_slot'] as int,
            setName: s['set_name'] as String,
            count: s['count'] as int,
          ),
      ],
      isClosed: json['is_closed'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date,
    'total_portions': totalPortions,
    'orders_count': ordersCount,
    'ready_count': readyCount,
    'by_type': {'daily': dailyPortions, 'package': packagePortions},
    'by_set': [
      for (final s in sets)
        {'set_slot': s.setSlot, 'set_name': s.setName, 'count': s.count},
    ],
    'is_closed': isClosed,
  };
}
