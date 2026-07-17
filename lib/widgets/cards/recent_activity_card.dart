import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/helpers.dart';

class RecentActivityCard extends StatefulWidget {
  final String title;
  final String? cashierId;
  final VoidCallback onViewAll;

  const RecentActivityCard({
    super.key,
    required this.title,
    this.cashierId,
    required this.onViewAll,
  });

  @override
  State<RecentActivityCard> createState() => _RecentActivityCardState();
}

class _RecentActivityCardState extends State<RecentActivityCard> {
  int _currentPage = 1;
  static const int _pageSize = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final transactionProvider =
          Provider.of<TransactionProvider>(context, listen: false);
      transactionProvider.refreshTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);

    // Get transactions - filter by cashierId if provided
    var transactions = transactionProvider.transactions;

    if (widget.cashierId != null) {
      transactions =
          transactions.where((t) => t.cashierId == widget.cashierId).toList();
    }

    transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final saleTransactions =
        transactions.where((t) => t.type == TransactionType.sale).toList();

    final totalTransactions = saleTransactions.length;
    final totalPages =
        totalTransactions > 0 ? (totalTransactions / _pageSize).ceil() : 1;

    if (_currentPage > totalPages) {
      _currentPage = totalPages > 0 ? totalPages : 1;
    }

    final startIndex = (_currentPage - 1) * _pageSize;
    final endIndex = (startIndex + _pageSize) > totalTransactions
        ? totalTransactions
        : startIndex + _pageSize;

    final displayTransactions = startIndex < totalTransactions
        ? saleTransactions.sublist(startIndex, endIndex)
        : <TransactionModel>[];

    // Check if loading
    if (transactionProvider.isLoading) {
      return Card(
        elevation: 0,
        color: context.colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.colors.outlineVariant),
        ),
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Card(
      elevation: 0,
      color: context.colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: AppTypography.titleMedium.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: widget.onViewAll,
                  child: Text(
                    'View All',
                    style: AppTypography.labelMedium.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (displayTransactions.isEmpty)
              _buildEmptyState(context)
            else
              Column(
                children: [
                  ...displayTransactions.map((transaction) =>
                      _buildTransactionItem(context, transaction)),
                  if (totalPages > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: _currentPage > 1
                                ? () {
                                    setState(() {
                                      _currentPage--;
                                    });
                                  }
                                : null,
                            icon: Icon(
                              Icons.chevron_left,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            'Page $_currentPage of $totalPages',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          IconButton(
                            onPressed: _currentPage < totalPages
                                ? () {
                                    setState(() {
                                      _currentPage++;
                                    });
                                  }
                                : null,
                            icon: Icon(
                              Icons.chevron_right,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: context.colors.outline,
          ),
          const SizedBox(height: 12),
          Text(
            'No recent transactions',
            style: AppTypography.titleMedium.copyWith(
              color: context.colors.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete a sale to see it here',
            style: AppTypography.bodyMedium.copyWith(
              color: context.colors.outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
      BuildContext context, TransactionModel transaction) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: context.colors.outlineVariant,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.colors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt,
              color: context.colors.primary,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.cashierName,
                  style: AppTypography.labelMedium.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${transaction.items.length} items',
                  style: AppTypography.labelSmall.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Helpers.formatCurrency(transaction.totalAmount),
                style: AppTypography.labelMedium.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                DateFormat('MMM d, hh:mm a').format(transaction.createdAt),
                style: AppTypography.labelSmall.copyWith(
                  color: context.colors.outline,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
