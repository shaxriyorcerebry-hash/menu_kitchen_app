import 'package:flutter/material.dart';
import 'package:menu_kitchen_app/app/app.dart';
import 'package:menu_kitchen_app/core/di/injection.dart';
import 'package:menu_kitchen_app/features/kitchen/data/datasources/mock_server_clock.dart';

/// Demo sozlamalari (faqat mock uchun):
/// `--dart-define=MOCK_SERVER_TIME=12:58` — mock server soati shu vaqtdan
/// boshlanadi (deadline banner'ini ko'rish uchun);
/// `--dart-define=MOCK_FLAKY=true` — oqim vaqti-vaqti bilan uziladi.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const serverTime = String.fromEnvironment('MOCK_SERVER_TIME');
  const flaky = bool.fromEnvironment('MOCK_FLAKY');
  configureDependencies(
    mockServerNow: tashkentServerClock(
      startAt: serverTime.isEmpty ? null : serverTime,
    ),
    mockDisconnectChance: flaky ? 0.15 : 0,
  );
  runApp(const KitchenApp());
}
