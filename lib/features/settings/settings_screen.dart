import 'dart:async';
import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/format/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/form_rows.dart';
import '../../data/backup/backup_service.dart';
import '../../data/import/delta_csv.dart';
import '../../data/import/delta_importer.dart';
import '../../data/settings/api_key_store.dart';
import '../../domain/models/models.dart';
import '../../domain/services/position_engine.dart';
import '../market/market_data_providers.dart';
import '../movements/movements_providers.dart';
import '../portfolio/portfolio_providers.dart';
import '../transaction/transaction_providers.dart';
import 'settings_providers.dart';

/// Ajustes: price refresh, exchange rate and the providers' API keys.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      title: const Text('Ajustes', style: AppTextStyles.bodyStrong),
      centerTitle: true,
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        FormSection(
          title: 'Precios',
          children: [
            FormRow(
              label: 'Actualizar cada minuto',
              helper: const Text(
                'Solo con la app abierta y el mercado en horario',
                style: AppTextStyles.caption,
              ),
              child: Switch(
                value: ref.watch(autoRefreshProvider).value ?? true,
                activeTrackColor: AppColors.accent,
                onChanged: (on) =>
                    ref.read(autoRefreshProvider.notifier).set(on),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _FxSection(rate: ref.watch(fxRateProvider).value),
        const SizedBox(height: AppSpacing.xl),
        FormSection(
          title: 'API keys',
          children: [
            for (final id in ApiKeyId.values)
              FormRow(
                label: _info[id]!.name,
                helper: Text(_info[id]!.note, style: AppTextStyles.caption),
                onTap: () => _edit(context, ref, id),
                child: _KeyStatus(ref.watch(apiKeyProvider(id)).value),
              ),
          ],
        ),
        _HistoryLine(
          status: ref.watch(historySyncProvider),
          hasKey: (ref.watch(apiKeyProvider(ApiKeyId.massive)).value ?? '')
              .isNotEmpty,
        ),
        const Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: Text(
            'Las keys se guardan cifradas en este teléfono y solo se envían '
            'al proveedor correspondiente. La BVL no necesita key.',
            style: AppTextStyles.caption,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        FormSection(
          title: 'Datos',
          children: [
            FormRow(
              label: 'Crear respaldo',
              helper: const Text(
                'Portafolios y movimientos, sin API keys',
                style: AppTextStyles.caption,
              ),
              onTap: () => _backup(context, ref),
              child: const Icon(
                Icons.save_alt_outlined,
                color: AppColors.accent,
              ),
            ),
            FormRow(
              label: 'Restaurar respaldo',
              helper: const Text(
                'Reemplaza todos los datos actuales',
                style: AppTextStyles.caption,
              ),
              onTap: () => _restore(context, ref),
              child: const Icon(
                Icons.settings_backup_restore,
                color: AppColors.accent,
              ),
            ),
            FormRow(
              label: 'Importar CSV de Delta',
              helper: const Text(
                'Todo a un portafolio; por defecto, Principal',
                style: AppTextStyles.caption,
              ),
              onTap: () => _importDelta(context, ref),
              child: const Icon(
                Icons.file_upload_outlined,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  static void _say(ScaffoldMessengerState messenger, String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceHigh,
        content: Text(text, style: AppTextStyles.body),
      ),
    );

  /// Saves the backup wherever the user picks (Archivos, iCloud Drive,
  /// Google Drive…).
  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(backupServiceProvider);
    try {
      final json = await service.export();
      final saved = await FilePicker.saveFile(
        fileName: service.fileName(),
        bytes: Uint8List.fromList(utf8.encode(json)),
        mimeType: 'application/json',
        dialogTitle: 'Guardar respaldo',
      );
      if (saved != null) _say(messenger, 'Respaldo guardado');
    } catch (e) {
      _say(messenger, 'No se pudo guardar el respaldo: $e');
    }
  }

  /// Replaces every portfolio and movement with a backup's, after showing
  /// what it holds and asking.
  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(backupServiceProvider);
    final file = await FilePicker.pickFile(dialogTitle: 'Elegir respaldo');
    if (file == null) return;
    final BackupPreview backup;
    try {
      backup = service.read(
        utf8.decode(await file.readAsBytes(), allowMalformed: true),
      );
    } on BackupFormatException catch (e) {
      _say(messenger, 'No se pudo leer el respaldo: $e');
      return;
    }
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => _RestoreDialog(backup: backup, fileName: file.name),
    );
    if (ok != true) return;
    try {
      await service.restore(backup);
    } on OversellException catch (e) {
      _say(
        messenger,
        'No se restauró nada: una venta supera lo que se tenía (${e.held}).',
      );
      return;
    } catch (e) {
      _say(messenger, 'No se restauró nada: $e');
      return;
    }
    ref.read(selectedScopeProvider.notifier).select(const AllPortfolios());
    ref.invalidate(portfoliosProvider);
    ref.invalidate(movementHistoryProvider);
    ref.invalidate(autoRefreshProvider);
    invalidatePortfolioData(ref);
    _say(messenger, 'Respaldo restaurado');
    if (ref.read(marketSyncEnabledProvider)) {
      // The history first: Ajustes must not keep saying "al día" from the
      // run before the restore while the prices load.
      unawaited(ref.read(historySyncProvider.notifier).run(again: true));
      await ref.read(marketRefreshProvider.notifier).refresh(force: true);
    }
  }

  Future<void> _importDelta(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceHigh,
        content: Text(text, style: AppTextStyles.body),
      ),
    );

    final file = await FilePicker.pickFile();
    if (file == null) return;
    final importer = DeltaImporter(
      ref.read(portfolioRepositoryProvider),
      ref.read(marketStoreProvider),
    );
    final DeltaPreview preview;
    try {
      final text = utf8.decode(await file.readAsBytes(), allowMalformed: true);
      preview = await importer.preview(text);
    } on DeltaFormatException catch (e) {
      say('No se pudo leer el archivo: $e');
      return;
    }
    if (!context.mounted) return;
    final portfolioId = await showDialog<String>(
      context: context,
      builder: (_) => _ImportDialog(preview: preview, fileName: file.name),
    );
    if (portfolioId == null) return;
    try {
      await importer.run(preview, portfolioId);
    } on OversellException catch (e) {
      say('No se importó nada: una venta supera lo que se tenía (${e.held}).');
      return;
    }
    ref.invalidate(portfoliosProvider);
    final market = ref.read(marketRefreshProvider.notifier);
    market.invalidateMarketViews();
    say('Importados ${preview.plan.movements.length} movimientos');
    if (ref.read(marketSyncEnabledProvider)) {
      await market.refresh(force: true);
      unawaited(ref.read(historySyncProvider.notifier).run());
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, ApiKeyId id) async {
    final current = await ref.read(apiKeyStoreProvider).read(id);
    if (!context.mounted) return;
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _KeyDialog(title: _info[id]!.name, initial: current),
    );
    if (value == null) return;
    await ref.read(apiKeyStoreProvider).write(id, value);
    ref.invalidate(apiKeyProvider(id));
    // With a new key, the prices that were missing can load now.
    if (ref.read(marketSyncEnabledProvider)) {
      await ref.read(marketRefreshProvider.notifier).refresh(force: true);
      if (id == ApiKeyId.massive) {
        unawaited(ref.read(historySyncProvider.notifier).run());
      }
    }
  }
}

/// USD/PEN: the rate in use, its date and source, plus refresh and manual
/// entry (R-66).
class _FxSection extends ConsumerStatefulWidget {
  const _FxSection({required this.rate});
  final FxRate? rate;

  @override
  ConsumerState<_FxSection> createState() => _FxSectionState();
}

class _FxSectionState extends ConsumerState<_FxSection> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final rate = widget.rate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(
          title: 'Tipo de cambio USD/PEN',
          children: [
            FormRow(
              label: rate == null
                  ? 'Sin tipo de cambio'
                  : 'S/ ${rate.usdPen} por US\$',
              helper: Text(
                rate == null
                    ? 'Toca Actualizar o ingrésalo a mano'
                    : _fxHelper(rate),
                style: AppTextStyles.caption,
              ),
              child: const SizedBox.shrink(),
            ),
            FormRow(
              label: 'Actualizar',
              onTap: _busy ? null : _fetch,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh, color: AppColors.accent),
            ),
            FormRow(
              label: 'Editar manual',
              onTap: _busy ? null : _editManual,
              child: const Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Text(
              _error!,
              style: AppTextStyles.caption.copyWith(color: AppColors.negative),
            ),
          ),
      ],
    );
  }

  /// Source and date of the rate, plus when it was last checked: the BCRP
  /// publishes with a lag, so the date alone looks stale after a refresh.
  static String _fxHelper(FxRate rate) {
    final bcrp = rate.source == FxSource.bcrp;
    final source = bcrp ? 'BCRP, SBS venta' : 'Manual';
    final fetched = rate.fetchedAt;
    if (!bcrp || fetched == null) return '$source · ${formatDate(rate.date)}';
    return '$source · ${formatDate(rate.date)}\n'
        'Consultado ${_whenChecked(fetched, DateTime.now())}';
  }

  static String _whenChecked(DateTime t, DateTime now) =>
      DateUtils.isSameDay(t, now) ? 'hoy, ${formatTime(t)}' : formatDateTime(t);

  Future<void> _fetch() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(marketRefreshProvider.notifier).fetchFx();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.surfaceHigh,
            content: Text(
              result.newer
                  ? 'Tipo de cambio actualizado: S/ ${result.rate.usdPen} '
                        '(${formatDate(result.rate.date)})'
                  : 'El BCRP aún no publica un tipo más reciente '
                        '(último: ${formatDate(result.rate.date)})',
              style: AppTextStyles.body,
            ),
          ),
        );
    } catch (e) {
      _error = '$e';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _editManual() async {
    final typed = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(
        title: 'Soles por dólar',
        initial: widget.rate?.usdPen.toString(),
        hint: '3.477',
        numeric: true,
      ),
    );
    if (typed == null) return;
    final value = Decimal.tryParse(typed.trim().replaceAll(',', '.'));
    if (value == null || value <= Decimal.zero) {
      setState(() => _error = 'Ingresa un número mayor que cero.');
      return;
    }
    await ref.read(marketRefreshProvider.notifier).setManualFx(value);
    setState(() => _error = null);
  }
}

/// A one-field dialog. Pops with the text, or null when cancelled.
class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    this.initial,
    this.hint,
    this.numeric = false,
  });

  final String title;
  final String? initial;
  final String? hint;
  final bool numeric;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.surfaceHigh,
    title: Text(widget.title, style: AppTextStyles.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      keyboardType: widget.numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      style: AppTextStyles.body,
      cursorColor: AppColors.accent,
      decoration: InputDecoration(hintText: widget.hint),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(_controller.text),
        child: const Text('Guardar'),
      ),
    ],
  );
}

const _info = {
  ApiKeyId.finnhub: (
    name: 'Finnhub',
    note: 'Obligatoria para EE. UU. · finnhub.io',
  ),
  ApiKeyId.coingecko: (
    name: 'CoinGecko',
    note: 'Opcional (Demo) · coingecko.com',
  ),
  ApiKeyId.massive: (name: 'Massive', note: 'Historial, gratis · massive.com'),
};

class _KeyStatus extends StatelessWidget {
  const _KeyStatus(this.value);
  final String? value;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final set = v != null && v.isNotEmpty;
    return Text(
      set ? '••••${v.substring(v.length < 4 ? 0 : v.length - 4)}' : 'Sin key',
      maxLines: 1,
      softWrap: false,
      style: AppTextStyles.body.copyWith(
        color: set ? AppColors.textSecondary : AppColors.textTertiary,
      ),
    );
  }
}

/// Pops with the typed key ('' deletes it), or null when cancelled.
class _KeyDialog extends StatefulWidget {
  const _KeyDialog({required this.title, this.initial});
  final String title;
  final String? initial;

  @override
  State<_KeyDialog> createState() => _KeyDialogState();
}

class _KeyDialogState extends State<_KeyDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.surfaceHigh,
    title: Text('API key de ${widget.title}', style: AppTextStyles.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      style: AppTextStyles.body,
      cursorColor: AppColors.accent,
      decoration: const InputDecoration(hintText: 'Pega la key aquí'),
    ),
    actions: [
      if ((widget.initial ?? '').isNotEmpty)
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          child: const Text(
            'Borrar',
            style: TextStyle(color: AppColors.negative),
          ),
        ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(_controller.text),
        child: const Text('Guardar'),
      ),
    ],
  );
}

/// Summary of a Delta import and the portfolio it goes to ("Principal" by
/// default). Pops with the chosen portfolio id, or null when cancelled.
class _RestoreDialog extends StatelessWidget {
  const _RestoreDialog({required this.backup, required this.fileName});

  final BackupPreview backup;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    Widget line(String text, {Color? color}) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(text, style: AppTextStyles.body.copyWith(color: color)),
    );
    final b = backup;
    return AlertDialog(
      backgroundColor: AppColors.surfaceHigh,
      title: const Text('Restaurar respaldo', style: AppTextStyles.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(fileName),
            line('Creado el ${formatDateTime(b.createdAt)}'),
            line(
              '${b.portfolios} '
              '${b.portfolios == 1 ? 'portafolio' : 'portafolios'} · '
              '${b.assets} ${b.assets == 1 ? 'activo' : 'activos'} · '
              '${b.movements} '
              '${b.movements == 1 ? 'movimiento' : 'movimientos'}',
            ),
            line(
              'Reemplaza todos tus portafolios y movimientos actuales. '
              'No se puede deshacer.',
              color: AppColors.negative,
            ),
            line(
              'Las API keys no van en el respaldo: se mantienen las de este '
              'teléfono. Los precios y el historial se vuelven a descargar.',
              color: AppColors.textSecondary,
            ),
          ],
        ),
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
            'Restaurar',
            style: TextStyle(
              color: AppColors.negative,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ImportDialog extends StatefulWidget {
  const _ImportDialog({required this.preview, required this.fileName});

  final DeltaPreview preview;
  final String fileName;

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  late String _portfolioId = widget.preview.defaultPortfolioId;

  @override
  Widget build(BuildContext context) {
    final p = widget.preview;
    final plan = p.plan;
    final name = p.portfolios.firstWhere((x) => x.id == _portfolioId).name;
    Widget line(String text, {Color? color}) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(text, style: AppTextStyles.body.copyWith(color: color)),
    );
    return AlertDialog(
      backgroundColor: AppColors.surfaceHigh,
      title: const Text('Importar de Delta', style: AppTextStyles.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(widget.fileName),
            line(
              '${p.buys} compras · ${p.sells} ventas · ${p.dividends} '
              'dividendos · ${p.cashMovements} movimientos de cash',
            ),
            line(
              plan.cashMatches
                  ? 'Cash final: ${formatMoney(plan.derivedCashUsd, 'USD')}, '
                        'igual que en Delta.'
                  : 'Cash final: ${formatMoney(plan.derivedCashUsd, 'USD')}, '
                        'pero Delta dice '
                        '${formatMoney(plan.deltaCashUsd, 'USD')}.',
              color: plan.cashMatches ? null : AppColors.negative,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'IMPORTAR EN',
              style: AppTextStyles.label.copyWith(fontSize: 12),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final portfolio in p.portfolios)
                  ChoiceChip(
                    label: Text(portfolio.name),
                    selected: portfolio.id == _portfolioId,
                    onSelected: (_) =>
                        setState(() => _portfolioId = portfolio.id),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (p.withData.contains(_portfolioId))
              line(
                '$name ya tiene movimientos: los importados se sumarán a '
                'ellos.',
                color: AppColors.negative,
              ),
            if (p.alreadyImported)
              line(
                'Este archivo ya se importó. Importarlo otra vez duplicaría '
                'todo.',
                color: AppColors.negative,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: p.alreadyImported
              ? null
              : () => Navigator.of(context).pop(_portfolioId),
          child: Text('Importar en $name'),
        ),
      ],
    );
  }
}

/// What the price history download is doing, under the API keys.
class _HistoryLine extends StatelessWidget {
  const _HistoryLine({required this.status, required this.hasKey});
  final HistoryStatus status;
  final bool hasKey;

  @override
  Widget build(BuildContext context) {
    if (!hasKey) return const SizedBox.shrink();
    final s = status;
    final (text, color) = switch (s) {
      HistoryStatus(running: true, total: 0) => (
        'Historial: revisando…',
        AppColors.textSecondary,
      ),
      HistoryStatus(running: true) => (
        'Historial: ${s.done} de ${s.total} activos…',
        AppColors.textSecondary,
      ),
      HistoryStatus(error: final e?) => (
        'Historial: $e. Se reintenta al abrir la app.',
        AppColors.negative,
      ),
      HistoryStatus(at: _?) => (
        'Historial de precios al día.',
        AppColors.textSecondary,
      ),
      _ => ('', AppColors.textSecondary),
    };
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        0,
      ),
      child: Text(text, style: AppTextStyles.caption.copyWith(color: color)),
    );
  }
}
