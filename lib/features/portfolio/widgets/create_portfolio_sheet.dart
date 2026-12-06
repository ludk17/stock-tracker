import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/portfolio_repository.dart';
import '../../../domain/models/models.dart';

/// Asks for a name and creates an empty portfolio with [create]. Returns it,
/// or null if the sheet was dismissed.
Future<Portfolio?> showCreatePortfolioSheet(
  BuildContext context, {
  required Future<Portfolio> Function(String name) create,
}) => showModalBottomSheet<Portfolio>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (_) => _CreatePortfolioSheet(create: create),
);

class _CreatePortfolioSheet extends StatefulWidget {
  const _CreatePortfolioSheet({required this.create});

  final Future<Portfolio> Function(String name) create;

  @override
  State<_CreatePortfolioSheet> createState() => _CreatePortfolioSheetState();
}

class _CreatePortfolioSheetState extends State<_CreatePortfolioSheet> {
  final _name = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _name.text.trim().isNotEmpty && !_saving;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Nuevo portafolio', style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Cada portafolio lleva su propio cash y sus propias posiciones.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => canSave ? _save() : null,
              style: AppTextStyles.body,
              cursorColor: AppColors.accent,
              decoration: InputDecoration(
                hintText: 'Nombre, p. ej. Largo plazo',
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textTertiary,
                ),
                errorText: _error,
                filled: true,
                fillColor: AppColors.surfaceHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.textPrimary,
                  foregroundColor: AppColors.background,
                  disabledBackgroundColor: AppColors.surfaceHigh,
                  disabledForegroundColor: AppColors.textTertiary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: canSave ? _save : null,
                child: const Text('Crear portafolio'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    String error;
    try {
      final portfolio = await widget.create(_name.text);
      if (mounted) Navigator.of(context).pop(portfolio);
      return;
    } on DuplicatePortfolioException catch (e) {
      error = 'Ya existe un portafolio llamado "${e.name}".';
    } catch (e) {
      error = 'No se pudo crear: $e';
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = error;
    });
  }
}
