import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../format/formatters.dart';
import '../theme/app_theme.dart';

/// A money amount with its currency symbol. The style decides the size.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.currency = 'USD',
    this.style = AppTextStyles.bodyStrong,
    this.textAlign,
  });

  final Decimal amount;
  final String currency;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    formatMoney(amount, currency),
    style: style,
    textAlign: textAlign,
    maxLines: 1,
  );
}
