import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:menu_kitchen_app/app/router/app_router.dart';
import 'package:menu_kitchen_app/app/theme/app_theme.dart';
import 'package:menu_kitchen_app/core/di/injection.dart';
import 'package:menu_kitchen_app/features/auth/presentation/cubit/auth_cubit.dart';

class KitchenApp extends StatefulWidget {
  const KitchenApp({super.key});

  @override
  State<KitchenApp> createState() => _KitchenAppState();
}

class _KitchenAppState extends State<KitchenApp> {
  late final AuthCubit _authCubit;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Router va global cubit bir marta yaratiladi — build() da emas
    _authCubit = getIt<AuthCubit>();
    _router = buildRouter(_authCubit);
  }

  @override
  void dispose() {
    _router.dispose();
    // _authCubit — get_it egasi, bu yerda close qilinmaydi
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<AuthCubit>.value(
    value: _authCubit,
    child: MaterialApp.router(
      title: 'Oshxona',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    ),
  );
}
