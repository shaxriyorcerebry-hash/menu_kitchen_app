import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menu_kitchen_app/core/di/injection.dart';

import 'fake_wakelock.dart';

/// Testlar uchun DI: kechikishsiz, mock hodisalarsiz, server soati qotirilgan.
FakeWakelock setUpTestDependencies({int serverHour = 11}) {
  final wakelock = FakeWakelock();
  configureDependencies(
    mockLatency: Duration.zero,
    mockEventInterval: Duration.zero,
    mockServerNow: () => DateTime.utc(2026, 10, 9, serverHour, 15),
    mockRandomSeed: 7,
    wakelock: wakelock,
  );
  return wakelock;
}

Future<void> login(
  WidgetTester tester, {
  String username = 'kitchen',
  String password = 'kitchen123',
}) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Login'), username);
  await tester.enterText(find.widgetWithText(TextFormField, 'Parol'), password);
  await tester.tap(find.text('Kirish'));
  await tester.pumpAndSettle();
}

/// Kaliti [prefix] bilan boshlanadigan widget'lar (`ready-button-1003` ...).
Finder byKeyPrefix(String prefix) => find.byWidgetPredicate((w) {
  final key = w.key;
  return key is ValueKey<String> && key.value.startsWith(prefix);
});

int idFromKey(WidgetTester tester, Finder finder, String prefix) {
  final key = tester.widget(finder).key! as ValueKey<String>;
  return int.parse(key.value.substring(prefix.length));
}

/// Planshet/TV o'lchami — monitoring va ro'yxat yonma-yon.
void useTabletSize(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1400, 1000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
