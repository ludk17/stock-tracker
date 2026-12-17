import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Asks before deleting something. Returns true only if the user confirms.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surfaceHigh,
      title: Text(title, style: AppTextStyles.title.copyWith(fontSize: 19)),
      content: Text(
        message,
        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(
            'Eliminar',
            style: TextStyle(
              color: AppColors.negative,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// What an edit form did, for the snackbar of whoever opened it.
enum EditOutcome { saved, deleted }

void showEditOutcome(BuildContext context, EditOutcome? outcome) {
  if (outcome == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceHigh,
        content: Text(
          outcome == EditOutcome.saved
              ? 'Cambios guardados'
              : 'Movimiento eliminado',
          style: AppTextStyles.body,
        ),
      ),
    );
}
