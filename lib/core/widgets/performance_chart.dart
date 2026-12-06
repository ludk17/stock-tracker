import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'change_badge.dart';
import '../../domain/models/models.dart';

/// Line chart of a value series. Dragging a finger over it reports the
/// touched point through [onScrub] (null when the finger lifts).
class PerformanceChart extends StatefulWidget {
  const PerformanceChart({
    super.key,
    required this.points,
    required this.onScrub,
    this.change,
    this.height = 200,
  });

  final List<PricePoint> points;
  final ValueChanged<PricePoint?> onScrub;

  /// The change the header shows, which picks the color. Without it, the
  /// last value minus the first; a portfolio passes its change net of
  /// deposits, so a deposit does not paint the chart green.
  final Decimal? change;
  final double height;

  @override
  State<PerformanceChart> createState() => _PerformanceChartState();
}

class _PerformanceChartState extends State<PerformanceChart> {
  int? _lastIndex;

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    if (points.length < 2) return SizedBox(height: widget.height);

    final values = [for (final p in points) p.value.toDouble()];
    final first = values.first;
    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final pad = (maxV - minV) == 0 ? 1.0 : (maxV - minV) * 0.12;
    final color = changeColor(
      widget.change ?? points.last.value - points.first.value,
    );

    return SizedBox(
      height: widget.height,
      child: LineChart(
        duration: Duration.zero,
        LineChartData(
          minX: 0,
          maxX: (values.length - 1).toDouble(),
          minY: minV - pad,
          maxY: maxV + pad,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: first,
                color: AppColors.textTertiary.withValues(alpha: 0.5),
                strokeWidth: 1,
                dashArray: [2, 4],
              ),
            ],
          ),
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            touchSpotThreshold: double.infinity,
            getTouchedSpotIndicator: (bar, indexes) => [
              for (final _ in indexes)
                TouchedSpotIndicatorData(
                  FlLine(color: AppColors.textTertiary, strokeWidth: 1),
                  FlDotData(
                    getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                      radius: 4,
                      color: color,
                      strokeWidth: 2,
                      strokeColor: AppColors.background,
                    ),
                  ),
                ),
            ],
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => [for (final _ in spots) null],
            ),
            touchCallback: (event, response) {
              final spots = response?.lineBarSpots;
              if (!event.isInterestedForInteractions ||
                  spots == null ||
                  spots.isEmpty) {
                _lastIndex = null;
                widget.onScrub(null);
                return;
              }
              final index = spots.first.spotIndex;
              if (index != _lastIndex) {
                _lastIndex = index;
                HapticFeedback.selectionClick();
                widget.onScrub(points[index]);
              }
            },
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < values.length; i++)
                  FlSpot(i.toDouble(), values[i]),
              ],
              isCurved: true,
              curveSmoothness: 0.15,
              preventCurveOverShooting: true,
              color: color,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withValues(alpha: 0.22),
                    color.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Same height as [PerformanceChart], for when there is no history yet.
class ChartPlaceholder extends StatelessWidget {
  const ChartPlaceholder({super.key, required this.message, this.height = 200});

  final String message;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Text(
          message,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
