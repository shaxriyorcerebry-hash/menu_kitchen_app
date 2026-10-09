import 'package:flutter/material.dart';

/// Ha/Yo'q tasdiq oynasi. Faqat [confirmLabel] bosilsa `true` qaytaradi.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Bekor qilish',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: dialogButtonStyle,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Global `filledButtonTheme` tugmani to'liq kenglikka cho'zadi — dialogda ixcham.
final ButtonStyle dialogButtonStyle = FilledButton.styleFrom(
  minimumSize: const Size(64, 40),
);
