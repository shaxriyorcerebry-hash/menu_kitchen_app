import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_kitchen_app/core/di/injection.dart';
import 'package:menu_kitchen_app/core/services/wakelock_service.dart';
import 'package:menu_kitchen_app/core/widgets/app_error_view.dart';
import 'package:menu_kitchen_app/core/widgets/app_loading.dart';
import 'package:menu_kitchen_app/core/widgets/confirm_dialog.dart';
import 'package:menu_kitchen_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/cubit/kitchen_cubit.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/widgets/bulk_ready_bar.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/widgets/connection_indicator.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/widgets/orders_panel.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/widgets/summary_panel.dart';

class KitchenPage extends StatelessWidget {
  const KitchenPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<KitchenCubit>(
    create: (_) => getIt<KitchenCubit>()..start(),
    child: const _KitchenView(),
  );
}

class _KitchenView extends StatefulWidget {
  const _KitchenView();

  @override
  State<_KitchenView> createState() => _KitchenViewState();
}

class _KitchenViewState extends State<_KitchenView> {
  final WakelockService _wakelock = getIt<WakelockService>();
  bool _bigScreen = false;

  /// Shundan keng bo'lsa monitoring va ro'yxat yonma-yon (planshet/TV).
  static const double _wideBreakpoint = 840;

  @override
  void initState() {
    super.initState();
    // Planshet devorda turadi — ekran ochiq turgan paytda o'chmasin
    _wakelock.enable();
  }

  @override
  void dispose() {
    _wakelock.disable();
    super.dispose();
  }

  Future<void> _confirmLogout() async {
    final auth = context.read<AuthCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Chiqish',
      message: 'Akkauntdan chiqishni istaysizmi?',
      confirmLabel: 'Ha, chiqish',
      cancelLabel: 'Yo\'q',
    );
    // Router redirect login sahifasiga o'zi olib boradi
    if (confirmed) await auth.logout();
  }

  void _showNotice(BuildContext context, KitchenNotice notice) {
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(notice.message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: notice.isError ? scheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<KitchenCubit, KitchenState>(
      listenWhen: (p, c) => c.notice != null && p.notice != c.notice,
      listener: (context, state) => _showNotice(context, state.notice!),
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const Text('Oshxona'),
          actions: [
            ConnectionIndicator(connection: state.connection),
            const SizedBox(width: 8),
            IconButton(
              tooltip: _bigScreen ? 'Oddiy ekran' : 'Katta ekran',
              isSelected: _bigScreen,
              icon: const Icon(Icons.fullscreen),
              selectedIcon: const Icon(Icons.fullscreen_exit),
              onPressed: () => setState(() => _bigScreen = !_bigScreen),
            ),
            IconButton(
              tooltip: 'Chiqish',
              icon: const Icon(Icons.logout),
              onPressed: _confirmLogout,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: switch (state.status) {
          KitchenStatus.initial ||
          KitchenStatus.loading => const AppLoading(message: 'Yuklanmoqda…'),
          KitchenStatus.failure => AppErrorView(
            message: state.errorMessage ?? 'Xatolik yuz berdi.',
            onRetry: context.read<KitchenCubit>().load,
          ),
          KitchenStatus.success => _buildBoard(state),
        },
        bottomNavigationBar: state.selecting
            ? BulkReadyBar(state: state)
            : null,
      ),
    );
  }

  Widget _buildBoard(KitchenState state) {
    final summary = state.summary;
    return LayoutBuilder(
      builder: (context, constraints) {
        final summaryPanel = summary == null
            ? null
            : SummaryPanel(summary: summary, big: _bigScreen);
        if (constraints.maxWidth < _wideBreakpoint) {
          return OrdersPanel(
            state: state,
            big: _bigScreen,
            header: summaryPanel,
          );
        }
        // Katta ekranda sonlar asosiy — chap ustun kengroq
        final summaryWidth = constraints.maxWidth * (_bigScreen ? 0.45 : 0.36);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: summaryWidth,
              child: SingleChildScrollView(child: summaryPanel),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: OrdersPanel(state: state, big: _bigScreen),
            ),
          ],
        );
      },
    );
  }
}
