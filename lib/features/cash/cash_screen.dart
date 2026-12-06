import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/format/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/form_rows.dart';
import '../../core/widgets/segmented_chips.dart';
import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../portfolio/portfolio_providers.dart';
import '../transaction/transaction_providers.dart';

/// Currencies of the v1 (R-06).
const cashCurrencies = ['USD', 'PEN'];

String cashMovementLabel(CashMovementType t) => switch (t) {
  CashMovementType.deposit => 'Depósito',
  CashMovementType.withdrawal => 'Retiro',
  CashMovementType.exchange => 'Cambio',
};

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

/// Records a deposit, a withdrawal or a currency exchange (R-20 to R-23).
/// Pops with the [CashMovementType] saved.
class CashScreen extends ConsumerStatefulWidget {
  const CashScreen({
    super.key,
    this.portfolioId,
    this.type = CashMovementType.deposit,
  });

  final String? portfolioId;
  final CashMovementType type;

  @override
  ConsumerState<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends ConsumerState<CashScreen> {
  late CashMovementType _type = widget.type;
  late String? _portfolioId = widget.portfolioId;
  String _currency = 'USD';
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error;

  final _amount = TextEditingController();
  final _received = TextEditingController();
  final _note = TextEditingController();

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
    final cash = pid == null
        ? null
        : ref.watch(portfolioCashProvider(pid)).value;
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
        title: const Text('Mover cash', style: AppTextStyles.bodyStrong),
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
                    child: Text(
                      formatDateTime(_date),
                      style: AppTextStyles.body,
                    ),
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
            child: Text('Registrar ${cashMovementLabel(_type).toLowerCase()}'),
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
      id: 'new',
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
      await ref.read(portfolioRepositoryProvider).addCashMovement(movement);
      invalidatePortfolioData(ref);
      if (mounted) Navigator.of(context).pop(movement.type);
    } catch (e) {
      setState(() {
        _saving = false;
        _error = 'No se pudo guardar: $e';
      });
    }
  }

  Future<void> _pickDate() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    final picked = DateTime(
      day.year,
      day.month,
      day.day,
      time?.hour ?? _date.hour,
      time?.minute ?? _date.minute,
    );
    final now = DateTime.now();
    // Today at a later hour would be a movement in the future.
    setState(() => _date = picked.isAfter(now) ? now : picked);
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
