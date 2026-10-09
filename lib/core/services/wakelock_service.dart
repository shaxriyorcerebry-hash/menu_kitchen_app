import 'package:wakelock_plus/wakelock_plus.dart';

/// Ekran o'chmasligi — oshxonadagi planshet/TV doim ko'rinib turishi kerak.
///
/// Interfeys orqasida: testlarda plagin yo'q, soxta (fake) beriladi.
abstract interface class WakelockService {
  Future<void> enable();
  Future<void> disable();
}

class WakelockPlusService implements WakelockService {
  const WakelockPlusService();

  // Wakelock — qulaylik, asosiy funksiya emas: platforma qo'llamasa
  // ilova yiqilmasligi kerak, shuning uchun xato yutiladi.
  @override
  Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } on Object catch (_) {}
  }

  @override
  Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } on Object catch (_) {}
  }
}
