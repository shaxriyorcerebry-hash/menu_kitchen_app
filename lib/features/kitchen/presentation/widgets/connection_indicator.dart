import 'package:flutter/material.dart';
import 'package:menu_kitchen_app/app/theme/app_colors.dart';
import 'package:menu_kitchen_app/features/kitchen/presentation/cubit/kitchen_cubit.dart';

/// Real-time oqim holati: onlayn / ulanmoqda / qayta ulanmoqda.
class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({required this.connection, super.key});

  final LiveConnection connection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color, hint) = switch (connection) {
      LiveConnection.online => ('Onlayn', AppColors.online, 'Sonlar jonli'),
      LiveConnection.connecting => (
        'Ulanmoqda…',
        theme.colorScheme.outline,
        'Serverga ulanmoqda',
      ),
      LiveConnection.reconnecting => (
        'Qayta ulanmoqda',
        AppColors.reconnecting,
        'Aloqa uzildi — ulanguncha har 30 soniyada yangilanadi',
      ),
    };
    return Tooltip(
      message: hint,
      child: Container(
        key: const Key('connection-indicator'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (connection == LiveConnection.online)
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              )
            else
              SizedBox.square(
                dimension: 12,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
