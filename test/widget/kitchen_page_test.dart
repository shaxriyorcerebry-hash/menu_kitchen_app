import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menu_kitchen_app/app/app.dart';
import 'package:menu_kitchen_app/core/di/injection.dart';

import '../helpers/app_harness.dart';

const _readyPrefix = 'ready-button-';

void main() {
  tearDown(getIt.reset);

  testWidgets('bitta "Tayyor" — snackbar, buyurtma Tayyor tabiga o\'tadi', (
    tester,
  ) async {
    useTabletSize(tester);
    setUpTestDependencies();
    await tester.pumpWidget(const KitchenApp());
    await tester.pumpAndSettle();
    await login(tester);

    // Keng ekran: monitoring va ro'yxat yonma-yon, qabul ochiq
    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.byKey(const Key('closed-banner')), findsNothing);

    final button = byKeyPrefix(_readyPrefix).first;
    final id = idFromKey(tester, button, _readyPrefix);
    final number = tester
        .widget<Text>(find.byKey(Key('order-number-$id')))
        .data!;

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mijozga xabar yuborildi'), findsOneWidget);
    expect(find.byKey(Key('$_readyPrefix$id')), findsNothing);

    await tester.tap(find.textContaining('Tayyor ('));
    await tester.pumpAndSettle();
    expect(find.text(number), findsOneWidget);
  });

  testWidgets('uzoq bosish → ko\'p tanlash → "Tayyor (2)"', (tester) async {
    useTabletSize(tester);
    setUpTestDependencies();
    await tester.pumpWidget(const KitchenApp());
    await tester.pumpAndSettle();
    await login(tester);

    final firstId = idFromKey(
      tester,
      byKeyPrefix(_readyPrefix).at(0),
      _readyPrefix,
    );
    final secondId = idFromKey(
      tester,
      byKeyPrefix(_readyPrefix).at(1),
      _readyPrefix,
    );

    await tester.longPress(find.byKey(Key('order-number-$firstId')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('select-$firstId')), findsOneWidget);
    // Tanlash rejimida bitta-bitta tugmalar yashiriladi
    expect(byKeyPrefix(_readyPrefix), findsNothing);

    await tester.tap(find.byKey(Key('select-$secondId')));
    await tester.pumpAndSettle();
    expect(find.text('Tayyor (2)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('bulk-ready')));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 ta buyurtma tayyor'), findsOneWidget);
    expect(find.byKey(const Key('bulk-ready')), findsNothing);
    expect(find.byKey(Key('order-number-$firstId')), findsNothing);
    expect(find.byKey(Key('order-number-$secondId')), findsNothing);
  });

  testWidgets('deadline o\'tgan (server 13:15) — yakuniy son banneri', (
    tester,
  ) async {
    setUpTestDependencies(serverHour: 13);
    await tester.pumpWidget(const KitchenApp());
    await tester.pumpAndSettle();
    await login(tester);

    expect(find.byKey(const Key('closed-banner')), findsOneWidget);
    expect(find.text('Qabul yopildi — yakuniy son'), findsOneWidget);
    // Tor ekran (800 px) — yonma-yon emas
    expect(find.byType(VerticalDivider), findsNothing);
  });

  testWidgets('katta ekran rejimi — raqamlar kattalashadi', (tester) async {
    useTabletSize(tester);
    setUpTestDependencies();
    await tester.pumpWidget(const KitchenApp());
    await tester.pumpAndSettle();
    await login(tester);

    final setCard = find.byKey(const Key('set-count-1'));
    final before = tester.getSize(setCard).height;
    await tester.tap(find.byTooltip('Katta ekran'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Oddiy ekran'), findsOneWidget);
    expect(tester.getSize(setCard).height, greaterThan(before));
  });

  testWidgets(
    'telefon o\'lchami — katta ekran va tanlash rejimida toshib ketmaydi',
    (tester) async {
      tester.view
        ..physicalSize = const Size(360, 740)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      setUpTestDependencies();
      await tester.pumpWidget(const KitchenApp());
      await tester.pumpAndSettle();
      await login(tester);

      await tester.tap(find.byTooltip('Katta ekran'));
      await tester.pumpAndSettle();
      // Tor ekranda monitoring ro'yxat tepasida — filtrgacha suriladi
      await tester.scrollUntilVisible(
        find.byTooltip('Bir nechtasini tanlash'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byTooltip('Bir nechtasini tanlash'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Bir nechtasini tanlash'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hammasini tanlash'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bulk-ready')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
