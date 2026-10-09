import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/cubit/kitchen_cubit.dart';

/// Ko'p tanlash rejimida pastki panel: "Tayyor (n)".
class BulkReadyBar extends StatelessWidget {
  const BulkReadyBar({required this.state, super.key});

  final KitchenState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KitchenCubit>();
    final count = state.selectedIds.length;
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Tanlashni bekor qilish',
                icon: const Icon(Icons.close),
                onPressed: cubit.clearSelection,
              ),
              Expanded(
                child: Text(
                  'Tanlandi: $count',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Hammasini tanlash',
                icon: const Icon(Icons.select_all),
                onPressed: cubit.selectAllAccepted,
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const Key('bulk-ready'),
                style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
                onPressed: count == 0 || state.bulkSubmitting
                    ? null
                    : cubit.markSelectedReady,
                icon: const Icon(Icons.done_all),
                label: Text('Tayyor ($count)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
