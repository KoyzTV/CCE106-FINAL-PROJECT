import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../models/transaction_model.dart';
import '../../../theme/app_color_scheme.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/helpers.dart';

class CashierDashboardScreen extends StatefulWidget {
  final Function(int) onNavigateToTab;

  const CashierDashboardScreen({
    super.key,
    required this.onNavigateToTab,
  });

  @override
  State<CashierDashboardScreen> createState() => _CashierDashboardScreenState();
}

class _CashierDashboardScreenState extends State<CashierDashboardScreen> {
  int _recentTransactionsPage = 1;
  static const int _pageSize = 10;

  @override
  Widget build(BuildContext context) {
    final transProvider = Provider.of<TransactionProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final cashierId = context.select<AuthProvider, String?>(
      (a) => a.currentUserModel?.id,
    );

    final todaySales = transProvider.totalRevenueToday;
    final todayTransCount = transProvider.transactionsCountToday;
    final avgBill = transProvider.averageBillToday;
    final totalProducts = productProvider.products.length;
    final totalCategories = categoryProvider.categories.length;

    // Monthly revenue
    final monthlyRevenue = transProvider.transactions.fold(0.0, (sum, t) {
      final now = DateTime.now();
      if (t.createdAt.month == now.month && t.createdAt.year == now.year) {
        return sum +
            (t.type == TransactionType.sale ? t.totalAmount : -t.totalAmount);
      }
      return sum;
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section: Overview title
          Text(
            'Cashier Dashboard',
            style: AppTypography.titleLarge.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 12),
          _buildStatCardsGrid(
            context: context,
            totalProducts: totalProducts,
            totalCategories: totalCategories,
            todaySales: todaySales,
            todayTransCount: todayTransCount,
            monthlyRevenue: monthlyRevenue,
            avgBill: avgBill,
          ),
          const SizedBox(height: 20),

          // Quick actions - Cashier Theme
          Text(
            'Quick Actions',
            style: AppTypography.titleLarge.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildQuickActionItem(
                  context: context,
                  label: 'POS',
                  icon: Icons.point_of_sale,
                  color: context.colors.secondary,
                  onTap: () => widget.onNavigateToTab(1),
                ),
                _buildQuickActionItem(
                  context: context,
                  label: 'Products',
                  icon: Icons.inventory_2_outlined,
                  color: context.colors.primary,
                  onTap: () => widget.onNavigateToTab(1),
                ),
                _buildQuickActionItem(
                  context: context,
                  label: 'Transactions',
                  icon: Icons.receipt_long_outlined,
                  color: context.colors.tertiary,
                  onTap: () => widget.onNavigateToTab(2),
                ),
                _buildQuickActionItem(
                  context: context,
                  label: 'Profile',
                  icon: Icons.person_outline,
                  color: context.colors.onSurface,
                  onTap: () => widget.onNavigateToTab(3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildRecentTransactionsWithPagination(
            context: context,
            transProvider: transProvider,
            cashierId: cashierId,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsWithPagination({
    required BuildContext context,
    required TransactionProvider transProvider,
    required String? cashierId,
  }) {
    // Get all transactions for this cashier
    final allTransactions = transProvider.transactions
        .where((t) => cashierId == null || t.cashierId == cashierId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Calculate pagination
    final totalPages = allTransactions.isEmpty
        ? 1
        : (allTransactions.length / _pageSize).ceil();

    if (_recentTransactionsPage > totalPages) {
      _recentTransactionsPage = totalPages;
    }

    final startIndex = (_recentTransactionsPage - 1) * _pageSize;
    final endIndex = (startIndex + _pageSize).clamp(0, allTransactions.length);
    final paginatedTransactions = allTransactions.isEmpty
        ? <TransactionModel>[]
        : allTransactions.sublist(startIndex, endIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title with View All
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: AppTypography.titleLarge.copyWith(
                color: context.colors.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            TextButton(
              onPressed: () => widget.onNavigateToTab(2),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (allTransactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.colors.outlineVariant.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: context.colors.outline.withOpacity(0.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'No transactions yet',
                  style: AppTypography.titleMedium.copyWith(
                    color: context.colors.outline,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Complete a sale to see it here',
                  style: AppTypography.bodyMedium.copyWith(
                    color: context.colors.outline,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.colors.outlineVariant.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                // ===== TRANSACTION LIST =====
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: paginatedTransactions.length,
                  separatorBuilder: (context, index) => Divider(
                    color: context.colors.outlineVariant.withOpacity(0.2),
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final transaction = paginatedTransactions[index];
                    return _buildTransactionItem(
                      context: context,
                      transaction: transaction,
                    );
                  },
                ),

                // ===== PAGINATION CONTROLS =====
                if (totalPages > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${startIndex + 1}-${endIndex} of ${allTransactions.length}',
                          style: AppTypography.labelSmall.copyWith(
                            color: context.colors.outline,
                            fontSize: 10,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Previous button
                            _buildPaginationButton(
                              context: context,
                              icon: Icons.chevron_left,
                              onPressed: _recentTransactionsPage > 1
                                  ? () {
                                      setState(() {
                                        _recentTransactionsPage--;
                                      });
                                    }
                                  : null,
                            ),
                            const SizedBox(width: 4),
                            // Page indicator
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color:
                                      context.colors.primary.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '$_recentTransactionsPage / $totalPages',
                                style: AppTypography.labelSmall.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: context.colors.primary,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            // Next button
                            _buildPaginationButton(
                              context: context,
                              icon: Icons.chevron_right,
                              onPressed: _recentTransactionsPage < totalPages
                                  ? () {
                                      setState(() {
                                        _recentTransactionsPage++;
                                      });
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTransactionItem({
    required BuildContext context,
    required TransactionModel transaction,
  }) {
    final isSale = transaction.type == TransactionType.sale;
    final icon = isSale ? Icons.arrow_upward : Icons.arrow_downward;
    final color = isSale ? context.colors.success : context.colors.error;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 14,
            ),
          ),
          const SizedBox(width: 10),
          // Transaction info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '#${transaction.orderNumber}',
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        transaction.type.name,
                        style: AppTypography.labelSmall.copyWith(
                          color: color,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      transaction.items.length.toString(),
                      style: AppTypography.labelSmall.copyWith(
                        color: context.colors.outline,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 2,
                      height: 2,
                      decoration: BoxDecoration(
                        color: context.colors.outline,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      transaction.paymentMethod.name.toUpperCase(),
                      style: AppTypography.labelSmall.copyWith(
                        color: context.colors.primary,
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 2,
                      height: 2,
                      decoration: BoxDecoration(
                        color: context.colors.outline,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      Helpers.formatDateTime(transaction.createdAt),
                      style: AppTypography.labelSmall.copyWith(
                        color: context.colors.outline,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Amount
          Text(
            '${isSale ? '' : '-'}${Helpers.formatCurrency(transaction.totalAmount)}',
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: isSale ? context.colors.success : context.colors.error,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: onPressed != null
              ? context.colors.primary
              : context.colors.outline.withOpacity(0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: onPressed != null
              ? context.colors.primary
              : context.colors.outline.withOpacity(0.5),
          size: 16,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        constraints: const BoxConstraints(),
        splashRadius: 14,
      ),
    );
  }

  Widget _buildStatCardsGrid({
    required BuildContext context,
    required int totalProducts,
    required int totalCategories,
    required double todaySales,
    required int todayTransCount,
    required double monthlyRevenue,
    required double avgBill,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.6,
      children: [
        // Card 1: My Sales Today
        _buildSmallStatCard(
          context: context,
          title: 'My Sales Today',
          value: Helpers.formatCurrency(todaySales),
          icon: Icons.payments,
          color: context.colors.secondary,
          subtitle: '$todayTransCount transactions',
          isHighlighted: true,
        ),
        // Card 2: Average Bill
        _buildSmallStatCard(
          context: context,
          title: 'Average Bill',
          value: Helpers.formatCurrency(avgBill),
          icon: Icons.calculate,
          color: context.colors.tertiary,
          subtitle: 'Per transaction',
        ),
        // Card 3: Monthly Revenue
        _buildSmallStatCard(
          context: context,
          title: 'Monthly Revenue',
          value: Helpers.formatCurrency(monthlyRevenue),
          icon: Icons.account_balance,
          color: context.colors.primary,
          subtitle: 'This Month',
        ),
        // Card 4: Products
        _buildSmallStatCard(
          context: context,
          title: 'Products',
          value: totalProducts.toString(),
          icon: Icons.inventory_2_outlined,
          color: context.colors.onSurface,
          subtitle: '$totalCategories categories',
        ),
      ],
    );
  }

  Widget _buildSmallStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
    bool isHighlighted = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isHighlighted ? color : context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: isHighlighted
            ? null
            : Border.all(
                color: context.colors.outlineVariant.withOpacity(0.2),
                width: 0.5,
              ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: color.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : [
                BoxShadow(
                  color: context.colors.onSurface.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? color.withOpacity(0.2)
                      : color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: isHighlighted ? context.colors.onPrimary : color,
                  size: 14,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.labelMedium.copyWith(
                    color: isHighlighted
                        ? context.colors.onPrimary.withOpacity(0.85)
                        : context.colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.displayLarge.copyWith(
              color: isHighlighted
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTypography.labelSmall.copyWith(
                color: isHighlighted
                    ? context.colors.onPrimary.withOpacity(0.7)
                    : context.colors.outline,
                fontSize: 9,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: context.colors.onSurface.withOpacity(0.04),
                    blurRadius: 4,
                  )
                ],
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: context.colors.onSurfaceVariant,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
