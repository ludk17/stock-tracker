import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/format/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/asset_avatar.dart';
import '../../core/widgets/change_badge.dart';
import '../../core/widgets/confirm_delete.dart';
import '../../core/widgets/form_rows.dart';
import '../../core/widgets/segmented_chips.dart';
import '../../core/widgets/wheel_pickers.dart';
import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../../domain/services/position_engine.dart';
import '../../domain/services/trade_preview.dart';
import '../market/market_data_providers.dart';
import '../portfolio/portfolio_providers.dart';
import 'asset_picker_screen.dart';
import 'transaction_providers.dart';

enum _PriceMode { unit, total }

String movementTypeLabel(MovementType t) => switch (t) {
  MovementType.buy => 'Compra',
  MovementType.sell => 'Venta',
  MovementType.dividend => 'Dividendo',
};

/// Opens the transaction form as a full-screen sheet and confirms with a
/// snackbar once something was recorded.
Future<void> openTransaction(
  BuildContext context, {
  AssetQuote? initial,
  MovementType type = MovementType.buy,
  String? portfolioId,
}) async {
  final saved = await Navigator.of(context).push<MovementType>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => TransactionScreen(
        initial: initial,
        type: type,
        portfolioId: portfolioId,
      ),
    ),
  );
  if (saved == null || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHigh,
      content: Text(
        '${movementTypeLabel(saved)} registrada',
        style: AppTextStyles.body,
      ),
    ),
  );
}

/// Opens a saved buy, sell or dividend to change or delete it (R-43).
Future<void> openEditTransaction(
  BuildContext context, {
  required Asset asset,
  required AssetMovement movement,
}) async {
  final outcome = await Navigator.of(context).push<EditOutcome>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          TransactionScreen(editing: (asset: asset, movement: movement)),
    ),
  );
  if (context.mounted) showEditOutcome(context, outcome);
}

/// A saved movement and its asset, to edit.
typedef TradeEdit = ({Asset asset, AssetMovement movement});

/// Records a buy, sell or dividend, and pops with the [MovementType] saved.
/// With [editing], changes or deletes that movement instead, and pops with
/// an [EditOutcome].
class TransactionScreen extends ConsumerStatefulWidget {
  const TransactionScreen({
    super.key,
    this.initial,
    this.type = MovementType.buy,
    this.portfolioId,
    this.editing,
  });

  /// The movement being edited; null records a new one.
  final TradeEdit? editing;

  /// Preselected asset (from the asset detail); null asks the user to pick.
  final AssetQuote? initial;
  final MovementType type;
  final String? portfolioId;

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends ConsumerState<TransactionScreen> {
  late final TradeEdit? _editing = widget.editing;
  late MovementType _type = _editing?.movement.type ?? widget.type;
  late AssetQuote? _quote = switch (_editing) {
    final e? => AssetQuote(e.asset, e.movement.unitPrice),
    null => widget.initial,
  };
  late String? _portfolioId =
      _editing?.movement.portfolioId ?? widget.portfolioId;
  late DateTime _date = _editing?.movement.occurredAt ?? DateTime.now();
  _PriceMode _mode = _PriceMode.unit;
  bool _saving = false;
  String? _saveError;

  final _qty = TextEditingController();
  final _price = TextEditingController();
  final _fee = TextEditingController();
  final _gross = TextEditingController();
  final _tax = TextEditingController();
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final m = _editing?.movement;
    if (m == null) {
      if (_quote != null) _price.text = _quote!.price.toString();
      return;
    }
    String text(Decimal v) => v == Decimal.zero ? '' : v.toString();
    if (m.type == MovementType.dividend) {
      _gross.text = m.grossDividend.toString();
      _tax.text = text(m.taxWithheld);
    } else {
      _qty.text = m.quantity.toString();
      _price.text = m.unitPrice.toString();
      _fee.text = text(m.fee);
    }
    _note.text = m.note ?? '';
  }

  @override
  void dispose() {
    for (final c in [_qty, _price, _fee, _gross, _tax, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final portfolios = ref.watch(portfoliosProvider).value ?? const [];
    final pid =
        _portfolioId ?? (portfolios.isNotEmpty ? portfolios.first.id : null);
    final quote = _quote;
    final asset = quote?.asset;
    final currency = asset?.currency ?? 'USD';
    final isCrypto = asset?.kind == AssetKind.crypto;
    final types = [
      MovementType.buy,
      MovementType.sell,
      if (!isCrypto) MovementType.dividend,
    ];
    final type = types.contains(_type) ? _type : MovementType.buy;

    final ctx = (asset != null && pid != null)
        ? ref
              .watch(tradeContextProvider((portfolioId: pid, asset: asset)))
              .value
        : null;
    final editing = _editing?.movement;
    // When editing, the movement is checked against all the others.
    final existing = ctx?.movements.where((m) => m.id != editing?.id).toList();
    final candidate = pid == null
        ? null
        : _buildMovement(type, pid, editing?.id ?? 'preview');
    final preview = (candidate != null && ctx != null)
        ? previewTrade(existing!, candidate, ctx.price)
        : null;
    // The cash shown "before" leaves out what the edited movement did.
    final cashBefore = ctx == null
        ? null
        : ctx.cashIn(currency) -
              (editing != null && editing.portfolioId == pid
                  ? cashEffect(editing)
                  : Decimal.zero);
    final canSave =
        candidate != null && preview != null && preview.isValid && !_saving;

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
          editing == null ? 'Registrar operación' : 'Editar operación',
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
              SegmentedChips<MovementType>(
                items: types,
                selected: type,
                labelOf: movementTypeLabel,
                size: ChipsSize.compact,
                onChanged: (t) => setState(() => _type = t),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _padded(
              FormSection(
                children: [
                  FormRow(
                    label: 'Activo',
                    // The asset of a saved movement does not change.
                    onTap: editing == null ? _pickAsset : null,
                    child: _AssetValue(
                      quote: quote,
                      locked: editing != null,
                      logoOf: ref.watch(logoOfProvider),
                    ),
                  ),
                  FormRow(
                    label: 'Fecha',
                    onTap: _pickDate,
                    child: _Chevron(formatDate(_date)),
                  ),
                  FormRow(
                    label: 'Hora',
                    onTap: _pickTime,
                    child: _Chevron(formatTime(_date)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg + AppSpacing.xs,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                'PORTAFOLIO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            if (pid != null)
              SegmentedChips<String>(
                items: [for (final p in portfolios) p.id],
                selected: pid,
                labelOf: (id) => portfolios.firstWhere((p) => p.id == id).name,
                onChanged: (id) => setState(() => _portfolioId = id),
              ),
            const SizedBox(height: AppSpacing.xl),
            if (type == MovementType.dividend)
              _padded(_dividendFields(currency))
            else
              _padded(_tradeFields(type, currency, existing)),
            const SizedBox(height: AppSpacing.xl),
            if (preview != null && candidate != null && cashBefore != null)
              _padded(
                _Summary(
                  movement: candidate,
                  preview: preview,
                  currency: currency,
                  crypto: isCrypto,
                  cashBefore: cashBefore,
                ),
              ),
            if (_saveError != null)
              _padded(
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    _saveError!,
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
            onPressed: canSave ? () => _save(type, pid, asset) : null,
            child: Text(
              editing == null
                  ? 'Registrar ${movementTypeLabel(type).toLowerCase()}'
                  : 'Guardar cambios',
            ),
          ),
        ),
      ),
    );
  }

  Widget _tradeFields(
    MovementType type,
    String currency,
    List<AssetMovement>? existing,
  ) {
    final held = existing == null ? null : heldAt(existing, _date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedChips<_PriceMode>(
          items: _PriceMode.values,
          selected: _mode,
          labelOf: (m) =>
              m == _PriceMode.unit ? 'Precio por unidad' : 'Monto total',
          size: ChipsSize.compact,
          onChanged: _switchMode,
        ),
        const SizedBox(height: AppSpacing.md),
        FormSection(
          children: [
            FormRow(
              label: 'Cantidad',
              helper: type == MovementType.sell && held != null
                  ? GestureDetector(
                      onTap: () => setState(() => _qty.text = held.toString()),
                      child: Text.rich(
                        TextSpan(
                          text: 'Disponible: ${formatQuantity(held)}  ',
                          children: const [
                            TextSpan(
                              text: 'Usar todo',
                              style: TextStyle(color: AppColors.accent),
                            ),
                          ],
                        ),
                        style: AppTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    )
                  : null,
              child: NumberInput(controller: _qty, onChanged: _refresh),
            ),
            FormRow(
              label: _mode == _PriceMode.unit
                  ? 'Precio por unidad'
                  : 'Monto total',
              helper: _mode == _PriceMode.total
                  ? Text(
                      'Sin comisión',
                      style: AppTextStyles.caption.copyWith(fontSize: 12),
                    )
                  : null,
              child: NumberInput(
                controller: _price,
                suffix: currency,
                onChanged: _refresh,
              ),
            ),
            FormRow(
              label: 'Comisión',
              child: NumberInput(
                controller: _fee,
                suffix: currency,
                onChanged: _refresh,
              ),
            ),
            _noteRow(),
          ],
        ),
      ],
    );
  }

  /// Gross and tax are typed; the net (what enters cash) is computed.
  Widget _dividendFields(String currency) {
    final gross = _parse(_gross);
    final tax = _optional(_tax);
    final tooMuchTax =
        gross != null && tax != null && tax > Decimal.zero && tax >= gross;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormSection(
          children: [
            FormRow(
              label: 'Total bruto',
              child: NumberInput(
                controller: _gross,
                suffix: currency,
                onChanged: _refresh,
              ),
            ),
            FormRow(
              label: 'Impuesto retenido',
              child: NumberInput(
                controller: _tax,
                suffix: currency,
                onChanged: _refresh,
              ),
            ),
            _noteRow(),
          ],
        ),
        if (tooMuchTax)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.xs),
            child: Text(
              'El impuesto debe ser menor que el bruto.',
              style: TextStyle(color: AppColors.negative),
            ),
          ),
      ],
    );
  }

  Widget _noteRow() => FormRow(
    label: 'Nota',
    child: TextField(
      controller: _note,
      textAlign: TextAlign.right,
      style: AppTextStyles.body,
      cursorColor: AppColors.accent,
      decoration: InputDecoration(
        isDense: true,
        border: InputBorder.none,
        hintText: 'Opcional',
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
      ),
    ),
  );

  Widget _padded(Widget child) =>
      Padding(padding: AppSpacing.screenPadding, child: child);

  void _refresh(String _) => setState(() => _saveError = null);

  /// Converts the price field between unit price and total amount.
  void _switchMode(_PriceMode mode) {
    final q = _parse(_qty);
    final v = _parse(_price);
    if (q != null && q > Decimal.zero && v != null) {
      _price.text = mode == _PriceMode.total
          ? (q * v).round(scale: 2).toString()
          // Shown with 8 decimals, as before; saving in "total" mode keeps
          // the exact quotient.
          : _divide(v, q).round(scale: 8).toString();
    }
    setState(() => _mode = mode);
  }

  AssetMovement? _buildMovement(MovementType type, String pid, String id) {
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    if (type == MovementType.dividend) {
      final gross = _parse(_gross);
      final tax = _optional(_tax);
      if (gross == null || tax == null) return null;
      final net = gross - tax;
      if (net <= Decimal.zero) return null;
      return AssetMovement.dividend(
        id: id,
        portfolioId: pid,
        occurredAt: _date,
        netAmount: net,
        taxWithheld: tax,
        note: note,
      );
    }
    final q = _parse(_qty);
    final v = _parse(_price);
    if (q == null || q <= Decimal.zero || v == null || v <= Decimal.zero) {
      return null;
    }
    final unit = _mode == _PriceMode.unit ? v : _divide(v, q);
    final fee = _optional(_fee);
    if (fee == null) return null;
    return type == MovementType.buy
        ? AssetMovement.buy(
            id: id,
            portfolioId: pid,
            occurredAt: _date,
            quantity: q,
            unitPrice: unit,
            fee: fee,
            note: note,
          )
        : AssetMovement.sell(
            id: id,
            portfolioId: pid,
            occurredAt: _date,
            quantity: q,
            unitPrice: unit,
            fee: fee,
            note: note,
          );
  }

  Future<void> _save(MovementType type, String? pid, Asset? asset) async {
    if (pid == null || asset == null) return;
    final editing = _editing?.movement;
    final movement = _buildMovement(
      type,
      pid,
      editing?.id ?? 'user-${DateTime.now().microsecondsSinceEpoch}',
    );
    if (movement == null) return;
    setState(() => _saving = true);
    final repo = ref.read(portfolioRepositoryProvider);
    try {
      if (editing != null) {
        await repo.updateMovement(asset, movement);
        invalidatePortfolioData(ref);
        if (mounted) Navigator.of(context).pop(EditOutcome.saved);
        return;
      }
      await repo.addMovement(asset, movement);
      invalidatePortfolioData(ref);
      // A new asset starts being tracked: fetch its price (and, for crypto,
      // its history) without waiting for the next cycle.
      if (ref.read(marketSyncEnabledProvider)) {
        unawaited(ref.read(marketRefreshProvider.notifier).refresh());
      }
      if (mounted) Navigator.of(context).pop(type);
    } on OversellException catch (e) {
      setState(() {
        _saving = false;
        _saveError = 'No alcanza: tenías ${e.held}.';
      });
    }
  }

  Future<void> _delete(AssetMovement movement) async {
    final ok = await confirmDelete(
      context,
      title: 'Eliminar ${movementTypeLabel(movement.type).toLowerCase()}',
      message:
          'Se recalculan la posición, el cash y el P&L. No se puede deshacer.',
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(portfolioRepositoryProvider).deleteMovement(movement.id);
      invalidatePortfolioData(ref);
      if (mounted) Navigator.of(context).pop(EditOutcome.deleted);
    } on OversellException catch (e) {
      setState(() {
        _saving = false;
        _saveError =
            'No se puede eliminar: una venta posterior quedaría sin '
            'suficientes (habría ${e.held}).';
      });
    }
  }

  Future<void> _pickAsset() async {
    final picked = await Navigator.of(context).push<AssetQuote>(
      MaterialPageRoute(builder: (_) => const AssetPickerScreen()),
    );
    if (picked == null) return;
    setState(() {
      _quote = picked;
      _mode = _PriceMode.unit;
      _price.text = picked.price.toString();
    });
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

  /// An optional amount (fee, tax): empty is 0; text that is not a number
  /// ≥ 0 is null, so the form cannot be saved with it.
  static Decimal? _optional(TextEditingController c) {
    if (c.text.trim().isEmpty) return Decimal.zero;
    final v = _parse(c);
    return v == null || v < Decimal.zero ? null : v;
  }

  /// A total over a quantity. 18 decimals: a coin that costs a fraction of a
  /// cent (30 M SHIB for $100) keeps its total exact to far below a cent.
  static Decimal _divide(Decimal a, Decimal b) =>
      (a / b).toDecimal(scaleOnInfinitePrecision: 18);
}

class _AssetValue extends StatelessWidget {
  const _AssetValue({
    required this.quote,
    required this.logoOf,
    this.locked = false,
  });
  final AssetQuote? quote;

  /// No chevron: the asset cannot be changed.
  final bool locked;
  final AssetLogo? Function(Asset) logoOf;

  @override
  Widget build(BuildContext context) {
    final q = quote;
    if (q == null) return const _Chevron('Elegir', color: AppColors.accent);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AssetAvatar(asset: q.asset, logo: logoOf(q.asset), size: 26),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            '${q.asset.symbol} · ${marketLabel(q.asset.market)}',
            style: AppTextStyles.bodyStrong,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!locked)
          const Icon(Icons.chevron_right, color: AppColors.textTertiary),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron(this.text, {this.color = AppColors.textPrimary});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(text, style: AppTextStyles.body.copyWith(color: color)),
      const Icon(Icons.chevron_right, color: AppColors.textTertiary),
    ],
  );
}

/// What the movement will do: totals, realized gain and cash afterwards.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.movement,
    required this.preview,
    required this.currency,
    required this.crypto,
    required this.cashBefore,
  });

  final AssetMovement movement;
  final TradePreview preview;
  final String currency;
  final bool crypto;
  final Decimal cashBefore;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    String money(Decimal v) => formatMoney(v, currency);
    String price(Decimal v) => formatPrice(v, currency, crypto: crypto);
    final cashAfter = cashBefore + preview.cashDelta;
    final amount = m.quantity * m.unitPrice;

    final rows = <Widget>[
      ...switch (m.type) {
        MovementType.buy => [
          _line('Precio por unidad', price(m.unitPrice)),
          _line('Monto', money(amount)),
          _line('Comisión', money(m.fee)),
          _line('Total a pagar', money(amount + m.fee), strong: true),
        ],
        MovementType.sell => [
          _line('Precio por unidad', price(m.unitPrice)),
          _line('Monto', money(amount)),
          _line('Comisión', money(m.fee)),
          _line('Total a recibir', money(amount - m.fee), strong: true),
          if (preview.avgCostAtSale != null)
            _line('Costo promedio', price(preview.avgCostAtSale!)),
          if (preview.realized != null)
            FormRow(
              label: 'Ganancia realizada',
              child: ChangeBadge(
                pct: preview.realizedPct!,
                amount: preview.realized,
                currency: currency,
              ),
            ),
        ],
        MovementType.dividend => [
          _line('Bruto', money(m.grossDividend)),
          _line('Impuesto', money(m.taxWithheld)),
          _line('Neto', money(m.netAmount), strong: true),
        ],
      },
      FormRow(
        label: 'Cash después',
        helper: cashAfter < Decimal.zero
            ? Text(
                'Quedará en negativo',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 12,
                  color: AppColors.negative,
                ),
              )
            : Text(
                'Antes ${money(cashBefore)}',
                style: AppTextStyles.caption.copyWith(fontSize: 12),
              ),
        child: Text(
          money(cashAfter),
          style: AppTextStyles.bodyStrong.copyWith(
            color: cashAfter < Decimal.zero ? AppColors.negative : null,
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (preview.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              preview.error!,
              style: const TextStyle(color: AppColors.negative),
            ),
          ),
        FormSection(title: 'Resumen', children: rows),
      ],
    );
  }

  static Widget _line(String label, String value, {bool strong = false}) =>
      FormRow(
        label: label,
        child: Text(
          value,
          style: strong ? AppTextStyles.bodyStrong : AppTextStyles.body,
        ),
      );
}
