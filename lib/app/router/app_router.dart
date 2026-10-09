import 'package:go_router/go_router.dart';
import 'package:menu_kitchen_app/app/router/app_routes.dart';
import 'package:menu_kitchen_app/core/utils/stream_listenable.dart';
import 'package:menu_kitchen_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:menu_kitchen_app/features/auth/presentation/pages/login_page.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/pages/kitchen_page.dart';

/// Sessiyasiz faqat login; login qilingan bo'lsa login sahifasi yopiq.
GoRouter buildRouter(AuthCubit authCubit) => GoRouter(
  initialLocation: AppRoutes.kitchen,
  refreshListenable: StreamListenable(authCubit.stream),
  redirect: (context, state) {
    final loggedIn = authCubit.state.isAuthenticated;
    final atLogin = state.matchedLocation == AppRoutes.login;
    if (!loggedIn) return atLogin ? null : AppRoutes.login;
    if (atLogin) return AppRoutes.kitchen;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.kitchen,
      builder: (context, state) => const KitchenPage(),
    ),
  ],
);
