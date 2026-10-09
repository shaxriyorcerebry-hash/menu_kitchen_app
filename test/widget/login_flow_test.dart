import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menu_kitchen_app/app/app.dart';
import 'package:menu_kitchen_app/core/di/injection.dart';

import '../helpers/app_harness.dart';

void main() {
  tearDown(getIt.reset);

  testWidgets('bo\'sh forma, kuryer bloki, oshxona kiradi va chiqadi', (
    tester,
  ) async {
    final wakelock = setUpTestDependencies();
    await tester.pumpWidget(const KitchenApp());
    await tester.pumpAndSettle();

    // Sessiyasiz — login sahifasi
    expect(find.text('Admin bergan login va parol bilan kiring.'), findsOne);

    // 1. Bo'sh forma yuborilmaydi
    await tester.tap(find.text('Kirish'));
    await tester.pumpAndSettle();
    expect(find.text('Loginni kiriting'), findsOneWidget);
    expect(find.text('Parolni kiriting'), findsOneWidget);

    // 2. Noto'g'ri parol
    await login(tester, password: 'xato');
    expect(find.text('Login yoki parol noto\'g\'ri.'), findsOneWidget);

    // 3. Kuryer — rol bloki
    await tester.enterText(find.widgetWithText(TextFormField, 'Login'), '');
    await login(tester, username: 'courier', password: 'courier123');
    expect(find.text('Bu ilova faqat oshxona xodimlari uchun'), findsOneWidget);
    expect(find.byKey(const Key('connection-indicator')), findsNothing);

    // 4. Oshxona xodimi — monitoring ochiladi, ekran o'chmaydi
    await login(tester);
    expect(find.byKey(const Key('connection-indicator')), findsOneWidget);
    expect(find.text('Onlayn'), findsOneWidget);
    expect(find.byKey(const Key('set-count-1')), findsOneWidget);
    expect(wakelock.enabled, isTrue);

    // 5. Chiqish — tasdiqdan keyin login sahifasi
    await tester.tap(find.byTooltip('Chiqish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ha, chiqish'));
    await tester.pumpAndSettle();
    expect(find.text('Kirish'), findsOneWidget);
    expect(find.byKey(const Key('connection-indicator')), findsNothing);
    expect(wakelock.enabled, isFalse);
  });
}
