import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:erp_fi/theme/app_colors.dart';

void showSuccess(BuildContext context, String message) {
  _show(context, message, AppColors.success);
}

/// Shows [fallback], plus the database's own reason when it rejected a change
/// (for example "Commission shares ... add up to 110 percent").
void showFailure(BuildContext context, String fallback, Object error) {
  final detail = switch (error) {
    PostgrestException e when e.code == '23514' || e.code == 'P0001' =>
      e.message,
    PostgrestException e when e.code == '42501' =>
      'You do not have permission to do this.',
    PostgrestException e when e.code == '23505' => 'That entry already exists.',
    StorageException e => e.message,
    PostgrestException e => e.message,
    _ => null,
  };
  _show(
    context,
    detail == null ? fallback : '$fallback $detail',
    AppColors.danger,
  );
}

void _show(BuildContext context, String message, Color color) {
  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: color,
      content: Text(message),
    ),
  );
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
