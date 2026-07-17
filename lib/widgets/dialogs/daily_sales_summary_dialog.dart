import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/helpers.dart';
import '../../utils/responsive.dart';
import '../common/app_loading.dart';
import '../common/empty_state.dart';

class DailySalesSummaryDialog extends StatelessWidget {
  const DailySalesSummaryDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final sales = provider.salesToday;

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Today's Sales Summary",
            style:
                AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
            style: AppTypography.labelMedium
                .copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 480),
        child: provider.isLoading
            ? const SizedBox(height: 180, child: AppLoading())
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatTile(
                      icon: Icons.receipt_long_outlined,
                      label: 'Total Transactions',
                      value: '${provider.transactionsCountToday}',
                    ),
                    _StatTile(
                      icon: Icons.payments_outlined,
                      label: 'Total Sales Today',
                      value: Helpers.formatCurrency(provider.totalSalesToday),
                      emphasise: true,
                    ),
                    _StatTile(
                      icon: Icons.calculate_outlined,
                      label: 'Average Bill',
                      value: Helpers.formatCurrency(provider.averageBillToday),
                    ),
                    _StatTile(
                      icon: Icons.trending_up,
                      label: 'Highest Sale',
                      value: Helpers.formatCurrency(provider.highestSaleToday),
                      valueColor: context.colors.success,
                    ),
                    _StatTile(
                      icon: Icons.trending_down,
                      label: 'Lowest Sale',
                      value: Helpers.formatCurrency(provider.lowestSaleToday),
                      valueColor: context.colors.tertiary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Transactions',
                      style: AppTypography.bodyLarge
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (sales.isEmpty)
                      const EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'No sales yet today',
                        message: 'Completed sales will appear here.',
                        compact: true,
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: sales.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) =>
                              _TransactionRow(transaction: sales[index]),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool emphasise;
  final Color? valueColor;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.emphasise = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium
                  .copyWith(color: context.colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style:
                (emphasise ? AppTypography.titleLarge : AppTypography.bodyLarge)
                    .copyWith(
              fontWeight: FontWeight.bold,
              color: valueColor ??
                  (emphasise
                      ? context.colors.primary
                      : context.colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final TransactionModel transaction;

  const _TransactionRow({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.orderNumber,
                  style: AppTypography.bodyMedium
                      .copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${Helpers.formatTime(transaction.createdAt)} · '
                  '${transaction.cashierName} · '
                  '${transaction.paymentMethod.name.toUpperCase()}',
                  style: AppTypography.labelMedium
                      .copyWith(color: context.colors.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Helpers.formatCurrency(transaction.totalAmount),
            style:
                AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
