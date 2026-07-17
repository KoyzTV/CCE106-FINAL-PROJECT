import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/product_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_color_scheme.dart';
import '../theme/app_typography.dart';
import '../utils/helpers.dart';
import '../utils/responsive.dart';
import '../models/transaction_model.dart';
import '../widgets/dialogs/daily_sales_summary_dialog.dart';
import '../widgets/dialogs/low_stock_dialog.dart';
import '../theme/app_shadows.dart';

class ChartDataPoint {
  final String label;
  final double value;
  ChartDataPoint({required this.label, required this.value});
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedTab = 'Monthly';

  @override
  Widget build(BuildContext context) {
    final transProvider = Provider.of<TransactionProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    final sales = transProvider.transactions
        .where((t) => t.type == TransactionType.sale)
        .toList();

    List<ChartDataPoint> dataPoints = [];
    if (_selectedTab == 'Daily') {
      for (int i = 6; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i));
        final label = DateFormat('E').format(date);
        final dayStart = DateTime(date.year, date.month, date.day);
        final dayEnd = dayStart.add(const Duration(days: 1));
        final daySales = sales
            .where((t) =>
                t.createdAt.isAfter(dayStart) && t.createdAt.isBefore(dayEnd))
            .fold(0.0, (sum, t) => sum + t.totalAmount);
        dataPoints.add(ChartDataPoint(label: label, value: daySales));
      }
    } else if (_selectedTab == 'Weekly') {
      for (int i = 3; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i * 7));
        final label = 'Wk ${4 - i}';
        final weekStart = DateTime(date.year, date.month, date.day)
            .subtract(Duration(days: date.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 7));
        final weekSales = sales
            .where((t) =>
                t.createdAt.isAfter(weekStart) && t.createdAt.isBefore(weekEnd))
            .fold(0.0, (sum, t) => sum + t.totalAmount);
        dataPoints.add(ChartDataPoint(label: label, value: weekSales));
      }
    } else {
      for (int i = 5; i >= 0; i--) {
        final date = DateTime.now().subtract(Duration(days: i * 30));
        final label = DateFormat('MMM').format(date);
        final monthStart = DateTime(date.year, date.month, 1);
        final monthEnd = DateTime(date.year, date.month + 1, 1);
        final monthSales = sales
            .where((t) =>
                t.createdAt.isAfter(monthStart) &&
                t.createdAt.isBefore(monthEnd))
            .fold(0.0, (sum, t) => sum + t.totalAmount);
        dataPoints.add(ChartDataPoint(label: label, value: monthSales));
      }
    }

    final double periodTotalRevenue =
        dataPoints.fold(0.0, (sum, p) => sum + p.value);
    double maxVal =
        dataPoints.fold(0.0, (max, p) => p.value > max ? p.value : max);
    if (maxVal == 0.0) maxVal = 1.0;

    bool isUpTrend = true;
    double trendPercent = 0.0;
    if (dataPoints.length >= 2) {
      final lastVal = dataPoints.last.value;
      final prevVal = dataPoints[dataPoints.length - 2].value;
      if (prevVal > 0) {
        trendPercent = ((lastVal - prevVal) / prevVal) * 100;
        isUpTrend = trendPercent >= 0;
      } else {
        trendPercent = lastVal > 0 ? 100.0 : 0.0;
        isUpTrend = true;
      }
    }

    return LayoutBuilder(builder: (context, constraints) {
      final chartHeight = Responsive.valueWidth<double>(
        constraints.maxWidth,
        mobile: 160,
        tablet: 200,
        desktop: 240,
      );

      return SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sales Analytics',
                        style: AppTypography.displayLarge.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Real-time store performance metrics and reports',
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: ['Daily', 'Weekly', 'Monthly'].map((tabName) {
                  final isSelected = _selectedTab == tabName;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedTab = tabName;
                      }),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? context.colors.surfaceContainerLowest
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: context.colors.onSurface
                                        .withOpacity(0.06),
                                    blurRadius: 4,
                                  )
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          tabName,
                          style: AppTypography.labelMedium.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? context.colors.onSurface
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: context.colors.outlineVariant.withOpacity(0.3)),
                boxShadow: AppShadows.softOf(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revenue Trend',
                    style: AppTypography.titleLarge
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  // Revenue Row - FIXED with Expanded
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          Helpers.formatCurrency(periodTotalRevenue),
                          style: AppTypography.displayLarge.copyWith(
                            color: context.colors.primary,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isUpTrend
                                ? context.colors.success.withOpacity(0.12)
                                : context.colors.errorContainer
                                    .withOpacity(0.3),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isUpTrend
                                    ? Icons.trending_up
                                    : Icons.trending_down,
                                color: isUpTrend
                                    ? context.colors.success
                                    : context.colors.error,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${isUpTrend ? '+' : ''}${trendPercent.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color: isUpTrend
                                      ? context.colors.success
                                      : context.colors.error,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    height: chartHeight,
                    child: Stack(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(5, (index) {
                            return Container(
                              height: 1,
                              color: context.colors.outlineVariant
                                  .withOpacity(0.3),
                            );
                          }),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: dataPoints.map((dp) {
                              final pct = dp.value / maxVal;
                              final isCurrent = dp == dataPoints.last;
                              return _buildBar(dp.label, pct,
                                  isCurrent: isCurrent);
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, cardConstraints) {
                final isSmallScreen = cardConstraints.maxWidth < 400;

                if (isSmallScreen) {
                  return Column(
                    children: [
                      _buildHorizontalCard(
                        title: 'Avg. Bill Today',
                        value: Helpers.formatCurrency(
                            transProvider.averageBillToday),
                        icon: Icons.receipt_long,
                        backgroundColor: context.colors.primaryContainer,
                        textColor: context.colors.onPrimary,
                        onTap: () => _showDailySalesSummary(context),
                      ),
                      const SizedBox(height: 12),
                      _buildHorizontalCard(
                        title: 'Low Stock Alerts',
                        value:
                            '${productProvider.lowStockProducts.length} Items',
                        icon: Icons.warning_amber_rounded,
                        backgroundColor:
                            context.colors.errorContainer.withOpacity(0.3),
                        textColor: context.colors.error,
                        hasBorder: true,
                        onTap: () => _showLowStock(context),
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: _buildHorizontalCard(
                        title: 'Avg. Bill Today',
                        value: Helpers.formatCurrency(
                            transProvider.averageBillToday),
                        icon: Icons.receipt_long,
                        backgroundColor: context.colors.primaryContainer,
                        textColor: context.colors.onPrimary,
                        onTap: () => _showDailySalesSummary(context),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildHorizontalCard(
                        title: 'Low Stock Alerts',
                        value:
                            '${productProvider.lowStockProducts.length} Items',
                        icon: Icons.warning_amber_rounded,
                        backgroundColor:
                            context.colors.errorContainer.withOpacity(0.3),
                        textColor: context.colors.error,
                        hasBorder: true,
                        onTap: () => _showLowStock(context),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    });
  }

  void _showDailySalesSummary(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const DailySalesSummaryDialog(),
    );
  }

  void _showLowStock(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const LowStockDialog(),
    );
  }

  Widget _buildBar(String label, double percentage, {bool isCurrent = false}) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: FractionallySizedBox(
              heightFactor: percentage > 0.05 ? percentage : 0.05,
              alignment: Alignment.bottomCenter,
              child: Container(
                width: 24,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isCurrent
                        ? [
                            context.colors.secondary,
                            context.colors.secondaryContainer
                          ]
                        : [
                            context.colors.primary,
                            context.colors.primaryContainer
                          ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTypography.labelMedium
                .copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalCard({
    required String title,
    required String value,
    required IconData icon,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback onTap,
    bool hasBorder = false,
  }) {
    return Material(
      color: hasBorder ? Colors.transparent : backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            border: hasBorder
                ? Border.all(color: context.colors.error.withOpacity(0.3))
                : null,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.softOf(context),
          ),
          child: Row(
            children: [
              // Icon - Small
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: textColor.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: textColor, size: 12),
              ),
              const SizedBox(width: 6),

              // Text - Using Expanded with flex
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(
                        color: textColor.withOpacity(0.8),
                        fontSize: 9,
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleLarge.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              // View Button - Minimal
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: textColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View',
                      style: AppTypography.labelMedium.copyWith(
                        color: textColor.withOpacity(0.9),
                        fontSize: 7,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 8,
                      color: textColor.withOpacity(0.9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
