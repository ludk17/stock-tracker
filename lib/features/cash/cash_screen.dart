import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/format/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/confirm_delete.dart';
import '../../core/widgets/form_rows.dart';
import '../../core/widgets/segmented_chips.dart';
import '../../core/widgets/wheel_pickers.dart';
import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../portfolio/portfolio_providers.dart';
import '../transaction/transaction_providers.dart';

/// Currencies of the v1 (R-06).
const cashCurrencies = ['USD', 'PEN'];

/// Opens the cash form and confirms with a snackbar once something was
/// recorded.
Future<void> openCashOperation(
  BuildContext context, {
  String? portfolioId,
  CashMovementType type = CashMovementType.deposit,
}) async {
  final saved = await Navigator.of(context).push<CashMovementType>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => CashScreen(portfolioId: portfolioId, type: type),
    ),
  );
  if (saved == null || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHigh,
      content: Text(
        '${cashMovementLabel(saved)} registrado',
        style: AppTextStyles.body,
      ),
    ),
  );
}

/// Opens a saved deposit, withdrawal or exchange to change or delete it
/// (R-43).
Future<void> openEditCash(BuildContext context, CashMovement movement) async {
  final outcome = await Navigator.of(context).push<EditOutcome>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => CashScreen(editing: movement),
    ),
  );
  if (context.mounted) showEditOutcome(context, outcome);
}

/// Records a deposit, a withdrawal or a currency exchange (R-20 to R-23),
/// and pops with the [CashMovementType] saved. With [editing], changes or
/// deletes that movement instead, and pops with an [EditOutcome].
class CashScreen extends ConsumerStatefulWidget {
  const CashScreen({
    super.key,
    this.portfolioId,
    this.type = CashMovementType.deposit,
    this.editing,
  });

  /// The movement being edited; null records a new one.
  final CashMovement? editing;

  final String? portfolioId;
  final CashMovementType type;

  @override
  ConsumerState<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends ConsumerState<CashScreen> {
  late final CashMovement? _editing = widget.editing;
  late CashMovementType _type = _editing?.type ?? widget.type;
  late String? _portfolioId = _editing?.portfolioId ?? widget.portfolioId;
  late String _currency = _editing?.currency ?? 'USD';
  late DateTime _date = _editing?.occurredAt ?? DateTime.now();
  bool _saving = false;
  String? _error;

  final _amount = TextEditingController();
  final _received = TextEditingController();
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final m = _editing;
    if (m == null) return;
    _amount.text = m.amount.toString();
    _received.text = m.counterAmount?.toString() ?? '';
    _note.text = m.note ?? '';
  }

  @override
  void dispose() {
    for (final c in [_amount, _received, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _other => _currency == 'USD' ? 'PEN' : 'USD';

  @override
  Widget build(BuildContext context) {
    final portfolios = ref.watch(portfoliosProvider).value ?? const [];
    final pid =
        _portfolioId ?? (portfolios.isNotEmpty ? portfolios.first.id : null);
    final editing = _editing;
    final saved = pid == null
        ? null
        : ref.watch(portfolioCashProvider(pid)).value;
    // The cash shown "before" leaves out what the edited movement did.
    final cash = saved == null || editing == null || editing.portfolioId != pid
        ? saved
        : [
            ...saved,
            for (final e in editing.effects)
              CashBalance(currency: e.currency, amount: -e.amount),
          ];
    final movement = pid == null ? null : _build(pid);
    final exchange = _type == CashMovementType.exchange;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          editing == null ? 'Mover cash' : 'Editar movimiento',
          style: AppTextStyles.bodyStrong,
        ),
        actions: [
          if (editing != null)
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              color: AppColors.negative,
              onPressed: _saving ? null : () => _delete(editing),
            ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            _padded(
              SegmentedChips<CashMovementType>(
                items: CashMovementType.values,
                selected: _type,
                labelOf: cashMovementLabel,
                size: ChipsSize.compact,
                onChanged: (t) => setState(() {
                  _type = t;
                  _error = null;
                }),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _Label('PORTAFOLIO'),
            if (pid != null)
              SegmentedChips<String>(
                items: [for (final p in portfolios) p.id],
                selected: pid,
                labelOf: (id) => portfolios.firstWhere((p) => p.id == id).name,
                onChanged: (id) => setState(() => _portfolioId = id),
              ),
            const SizedBox(height: AppSpacing.lg),
            _Label(exchange ? 'ENTREGAS' : 'MONEDA'),
            _padded(
              SegmentedChips<String>(
                items: cashCurrencies,
                selected: _currency,
                labelOf: (c) => c,
                size: ChipsSize.compact,
                onChanged: (c) => setState(() => _currency = c),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _padded(
              FormSection(
                children: [
                  FormRow(
                    label: exchange ? 'Entregas' : 'Monto',
                    child: NumberInput(
                      controller: _amount,
                      suffix: _currency,
                      onChanged: (_) => setState(() => _error = null),
                    ),
                  ),
                  if (exchange)
                    FormRow(
                      label: 'Recibes',
                      child: NumberInput(
                        controller: _received,
                        suffix: _other,
                        onChanged: (_) => setState(() => _error = null),
                      ),
                    ),
                  FormRow(
                    label: 'Fecha',
                    onTap: _pickDate,
                    child: Text(formatDate(_date), style: AppTextStyles.body),
                  ),
                  FormRow(
                    label: 'Hora',
                    onTap: _pickTime,
                    child: Text(formatTime(_date), style: AppTextStyles.body),
                  ),
                  FormRow(
                    label: 'Nota',
                    child: TextField(
                      controller: _note,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.body,
                      cursorColor: AppColors.accent,
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'Opcional',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (movement != null && cash != null)
              _padded(_Summary(movement: movement, cash: cash)),
            if (_error != null)
              _padded(
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.negative),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: SizedBox(
          height: 52,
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
            onPressed: movement != null && !_saving
                ? () => _save(movement)
                : null,
            child: Text(
              editing == null
                  ? 'Registrar ${cashMovementLabel(_type).toLowerCase()}'
                  : 'Guardar cambios',
            ),
          ),
        ),
      ),
    );
  }

  /// The movement as typed, or null while it is incomplete.
  CashMovement? _build(String pid) {
    final amount = _parse(_amount);
    if (amount == null || amount <= Decimal.zero) return null;
    final exchange = _type == CashMovementType.exchange;
    final received = exchange ? _parse(_received) : null;
    if (exchange && (received == null || received <= Decimal.zero)) {
      return null;
    }
    final note = _note.text.trim();
    return CashMovement(
      id: _editing?.id ?? 'new',
      portfolioId: pid,
      type: _type,
      occurredAt: _date,
      currency: _currency,
      amount: amount,
      counterCurrency: exchange ? _other : null,
      counterAmount: received,
      note: note.isEmpty ? null : note,
    );
  }

  Future<void> _save(CashMovement movement) async {
    setState(() => _saving = true);
    try {
      final repo = ref.read(portfolioRepositoryProvider);
      if (_editing != null) {
        await repo.updateCashMovement(movement);
        invalidatePortfolioData(ref);
        if (mounted) Navigator.of(context).pop(EditOutcome.saved);
        return;
      }
      await repo.addCashMovement(movement);
      invalidatePortfolioData(ref);
      if (mounted) Navigator.of(context).pop(movement.type);
    } catch (e) {
      setState(() {
        _saving = false;
        _error = 'No se pudo guardar: $e';
      });
    }
  }

  Future<void> _delete(CashMovement movement) async {
    final ok = await confirmDelete(
      context,
      title: 'Eliminar ${cashMovementLabel(movement.type).toLowerCase()}',
      message: 'Se recalcula el cash del portafolio. No se puede deshacer.',
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(portfolioRepositoryProvider).deleteMovement(movement.id);
      invalidatePortfolioData(ref);
      if (mounted) Navigator.of(context).pop(EditOutcome.deleted);
    } catch (e) {
      setState(() {
        _saving = false;
        _error = 'No se pudo eliminar: $e';
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showWheelDatePicker(context, initial: _date);
    if (picked == null) return;
    // Keep the chosen time; only the day changes.
    _setDate(
      DateTime(picked.year, picked.month, picked.day, _date.hour, _date.minute),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showWheelTimePicker(
      context,
      initial: TimeOfDay.fromDateTime(_date),
    );
    if (picked == null) return;
    _setDate(
      DateTime(_date.year, _date.month, _date.day, picked.hour, picked.minute),
    );
  }

  /// Today at a later hour would be a movement in the future: capped at now.
  void _setDate(DateTime at) {
    final now = DateTime.now();
    setState(() => _date = at.isAfter(now) ? now : at);
  }

  static Decimal? _parse(TextEditingController c) {
    var t = c.text.trim();
    if (t.isEmpty) return null;
    t = t.contains('.') ? t.replaceAll(',', '') : t.replaceAll(',', '.');
    return Decimal.tryParse(t);
  }

  static Widget _padded(Widget child) =>
      Padding(padding: AppSpacing.screenPadding, child: child);
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg + AppSpacing.xs,
      0,
      AppSpacing.lg,
      AppSpacing.sm,
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    ),
  );
}

/// The cash of each affected currency before and after, the rate of an
/// exchange, and a warning when a balance goes negative (R-25).
class _Summary extends StatelessWidget {
  const _Summary({required this.movement, required this.cash});

  final CashMovement movement;
  final List<CashBalance> cash;

  @override
  Widget build(BuildContext context) {
    Decimal before(String currency) => cash
        .where((c) => c.currency == currency)
        .fold(Decimal.zero, (sum, c) => sum + c.amount);
    final m = movement;
    final rows = <Widget>[
      if (m.type == CashMovementType.exchange)
        FormRow(
          label: 'Tipo de cambio',
          child: Text(_rate(m), style: AppTextStyles.body),
        ),
      for (final e in m.effects)
        _CashAfter(
          currency: e.currency,
          before: before(e.currency),
          after: before(e.currency) + e.amount,
        ),
    ];
    return FormSection(title: 'Resumen', children: rows);
  }

  /// Soles per dollar, whichever way the exchange went.
  static String _rate(CashMovement m) {
    final usd = m.currency == 'USD' ? m.amount : m.counterAmount!;
    final pen = m.currency == 'PEN' ? m.amount : m.counterAmount!;
    final rate = (pen / usd).toDecimal(scaleOnInfinitePrecision: 6);
    return '${rate.round(scale: 4)} ${currencySymbol('PEN')} por US\$';
  }
}

class _CashAfter extends StatelessWidget {
  const _CashAfter({
    required this.currency,
    required this.before,
    required this.after,
  });

  final String currency;
  final Decimal before;
  final Decimal after;

  @override
  Widget build(BuildContext context) {
    final negative = after < Decimal.zero;
    return FormRow(
      label: 'Cash $currency después',
      helper: Text(
        negative
            ? 'Quedará en negativo'
            : 'Antes ${formatMoney(before, currency)}',
        style: AppTextStyles.caption.copyWith(
          fontSize: 12,
          color: negative ? AppColors.negative : null,
        ),
      ),
      child: Text(
        formatMoney(after, currency),
        style: AppTextStyles.bodyStrong.copyWith(
          color: negative ? AppColors.negative : null,
        ),
      ),
    );
  }
}
