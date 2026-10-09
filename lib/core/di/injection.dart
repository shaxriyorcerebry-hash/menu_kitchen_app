import 'dart:math';

import 'package:get_it/get_it.dart';
import 'package:menu_kitchen_app/core/services/wakelock_service.dart';
import 'package:menu_kitchen_app/features/auth/data/datasources/auth_data_source.dart';
import 'package:menu_kitchen_app/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:menu_kitchen_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:menu_kitchen_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:menu_kitchen_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:menu_kitchen_app/features/kitchen/data/datasources/kitchen_data_source.dart';
import 'package:menu_kitchen_app/features/kitchen/data/datasources/kitchen_mock_data_source.dart';
import 'package:menu_kitchen_app/features/kitchen/data/datasources/mock_server_clock.dart';
import 'package:menu_kitchen_app/features/kitchen/data/repositories/kitchen_repository_impl.dart';
import 'package:menu_kitchen_app/features/kitchen/domain/repositories/kitchen_repository.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/cubit/kitchen_cubit.dart';

final GetIt getIt = GetIt.instance;

/// Qo'lda ro'yxatdan o'tkazish (injectable/codegen hozircha yo'q).
///
/// Testlarda kechikish `Duration.zero`, mock hodisalar o'chiq
/// (`mockEventInterval: Duration.zero`), wakelock — fake.
void configureDependencies({
  Duration mockLatency = const Duration(milliseconds: 400),
  Duration mockEventInterval = const Duration(seconds: 8),
  double mockDisconnectChance = 0,
  DateTime Function()? mockServerNow,
  int? mockRandomSeed,
  Duration pollInterval = const Duration(seconds: 30),
  WakelockService wakelock = const WakelockPlusService(),
}) {
  getIt
    ..registerSingleton<WakelockService>(wakelock)
    // Backend tayyor bo'lganda faqat shu ikki datasource almashadi
    ..registerLazySingleton<AuthDataSource>(
      () => AuthMockDataSource(delay: mockLatency),
    )
    ..registerLazySingleton<KitchenDataSource>(
      () => KitchenMockDataSource(
        serverNow: mockServerNow ?? tashkentServerClock(),
        latency: mockLatency,
        eventInterval: mockEventInterval,
        disconnectChance: mockDisconnectChance,
        random: mockRandomSeed == null ? null : Random(mockRandomSeed),
      ),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()))
    ..registerLazySingleton<KitchenRepository>(
      () => KitchenRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(getIt()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerFactory<KitchenCubit>(
      () => KitchenCubit(getIt(), pollInterval: pollInterval),
    );
}
