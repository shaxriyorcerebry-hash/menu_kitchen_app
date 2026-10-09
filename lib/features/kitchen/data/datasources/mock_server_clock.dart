/// Mock server soati — Asia/Tashkent (UTC+5, yozgi vaqt yo'q).
///
/// Faqat **mock server** ichida ishlatiladi: haqiqiy backendda deadline'ni
/// server hal qiladi, ilova `is_closed` ga qaraydi (BR-1).
///
/// [startAt] (`HH:mm`) — demo uchun: server soati shu vaqtdan boshlanib
/// real tezlikda yuradi (masalan `12:58` → 2 daqiqadan keyin qabul yopiladi).
DateTime Function() tashkentServerClock({String? startAt}) {
  DateTime realNow() => DateTime.now().toUtc().add(const Duration(hours: 5));

  final offset = _offsetFor(startAt, realNow());
  return () => realNow().add(offset);
}

Duration _offsetFor(String? startAt, DateTime now) {
  final parts = startAt?.split(':');
  if (parts == null || parts.length != 2) return Duration.zero;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return Duration.zero;
  final target = DateTime.utc(now.year, now.month, now.day, hour, minute);
  return target.difference(now);
}
