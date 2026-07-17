import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/cards/recent_activity_card.dart';
import '../../../theme/app_color_scheme.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/helpers.dart';
import '../../../models/transaction_model.dart';

class AdminDashboardScreen extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const AdminDashboardScreen({
    super.key,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final transProvider = Provider.of<TransactionProvider>(context);
    final totalProducts = productProvider.products.length;
    final totalCategories = categoryProvider.categories.length;
    final todaySales = transProvider.totalRevenueToday;
    final todayTransCount = transProvider.transactionsCountToday;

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
            'Overview',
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
            todaySales: todaySales,
            todayTransCount: todayTransCount,
            monthlyRevenue: monthlyRevenue,
            totalCategories: totalCategories,
          ),
          const SizedBox(height: 20),

          // Quick actions - REMOVED Sales for Admin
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
                  label: 'Products',
                  icon: Icons.inventory_2_outlined,
                  color: context.colors.primary,
                  onTap: () => onNavigateToTab(1),
                ),
                _buildQuickActionItem(
                  context: context,
                  label: 'Reports',
                  icon: Icons.analytics_outlined,
                  color: context.colors.tertiary,
                  onTap: () => onNavigateToTab(2),
                ),
                _buildQuickActionItem(
                  context: context,
                  label: 'Users',
                  icon: Icons.people_outline,
                  color: context.colors.onSurface,
                  onTap: () => onNavigateToTab(3),
                ),
                _buildQuickActionItem(
                  context: context,
                  label: 'Profile',
                  icon: Icons.person_outline,
                  color: context.colors.secondary,
                  onTap: () => onNavigateToTab(4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Recent Activity with Pagination (5 items per page)
          RecentActivityCard(
            title: 'Recent Transactions',
            onViewAll: () => onNavigateToTab(2), // go to reports
          ),
        ],
      ),
    );
  }

  Widget _buildStatCardsGrid({
    required BuildContext context,
    required int totalProducts,
    required double todaySales,
    required int todayTransCount,
    required double monthlyRevenue,
    required int totalCategories,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.6,
      children: [
        // Card 1: Products
        _buildSmallStatCard(
          context: context,
          title: 'Products',
          value: totalProducts.toString(),
          icon: Icons.inventory_2_outlined,
          color: context.colors.primary,
          subtitle: '$totalCategories categories',
        ),
        // Card 2: Today's Sales
        _buildSmallStatCard(
          context: context,
          title: "Today's Sales",
          value: Helpers.formatCurrency(todaySales),
          icon: Icons.point_of_sale,
          color: context.colors.success,
          subtitle: '$todayTransCount transactions',
          isHighlighted: true,
        ),
        // Card 3: Revenue (Monthly)
        _buildSmallStatCard(
          context: context,
          title: 'Revenue',
          value: Helpers.formatCurrency(monthlyRevenue),
          icon: Icons.account_balance,
          color: context.colors.tertiary,
          subtitle: 'This Month',
        ),
        // Card 4: Categories
        _buildSmallStatCard(
          context: context,
          title: 'Categories',
          value: totalCategories.toString(),
          icon: Icons.category_outlined,
          color: context.colors.secondary,
          subtitle: 'Active',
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
