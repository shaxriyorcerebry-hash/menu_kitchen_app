import 'package:menu_kitchen_app/core/services/wakelock_service.dart';

/// Testda wakelock plagini yo'q — chaqiruvlar faqat sanaladi.
class FakeWakelock implements WakelockService {
  bool enabled = false;
  int enableCalls = 0;

  @override
  Future<void> enable() async {
    enabled = true;
    enableCalls++;
  }

  @override
  Future<void> disable() async => enabled = false;
}
