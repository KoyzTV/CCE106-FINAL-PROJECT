import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/transaction_model.dart';
import '../../models/user_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/helpers.dart';
import '../../utils/constants.dart';
import '../../utils/responsive.dart';
import '../../widgets/dialogs/confirm_dialog.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/responsive_data_table.dart';
import '../../widgets/common/search_bar_widget.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/cards/transaction_list_card.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();
  TransactionType? _selectedTypeFilter;
  PaymentMethod? _selectedPaymentFilter;
  String? _selectedCashier;
  DateTime? _selectedDate;
  int _currentPage = 1;
  static const int _pageSize = 10;

  bool get _hasActiveFilters =>
      _selectedTypeFilter != null ||
      _selectedPaymentFilter != null ||
      _selectedCashier != null ||
      _selectedDate != null ||
      _searchController.text.isNotEmpty;

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedTypeFilter = null;
      _selectedPaymentFilter = null;
      _selectedCashier = null;
      _selectedDate = null;
      _currentPage = 1;
    });
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showTransactionDetails(
    BuildContext context,
    TransactionModel transaction,
    bool isAdminOrManager,
  ) {
    final transProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) {
        final isRefund = transaction.type == TransactionType.refund;
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Details',
                style: AppTypography.titleLarge
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              StatusBadge(
                label: transaction.type.name,
                isSuccess: !isRefund,
                isError: isRefund,
              ),
            ],
          ),
          content: SizedBox(
            width: Responsive.dialogWidth(context, 400),
            height: 450,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailItem(
                      'Order Number', '#${transaction.orderNumber}'),
                  _buildDetailItem('Date & Time',
                      Helpers.formatDateTime(transaction.createdAt)),
                  _buildDetailItem('Cashier', transaction.cashierName),
                  _buildDetailItem('Register Terminal',
                      'Register ${transaction.registerNumber}'),
                  _buildDetailItem('Payment Method',
                      transaction.paymentMethod.name.toUpperCase()),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    'Items',
                    style: AppTypography.bodyLarge
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transaction.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = transaction.items[index];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${item.productName} (x${item.quantity})',
                              style: AppTypography.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: Text(
                              Helpers.formatCurrency(
                                  item.price * item.quantity),
                              textAlign: TextAlign.right,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  _buildDetailItem('Discount Applied',
                      '- ${Helpers.formatCurrency(transaction.discountAmount)}'),
                  _buildDetailItem(
                      'Sales Tax (${(AppConstants.taxRate * 100).toInt()}%)',
                      Helpers.formatCurrency(transaction.taxAmount)),
                  _buildDetailItem(
                    'Grand Total',
                    Helpers.formatCurrency(transaction.totalAmount),
                    isBold: true,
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
            if (isAdminOrManager && !isRefund)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => ConfirmDialog(
                      title: 'Refund Transaction',
                      content:
                          'Are you sure you want to issue a refund for Order #${transaction.orderNumber}? This will restock the inventory.',
                      confirmText: 'Refund',
                      isDestructive: true,
                      onConfirm: () async {
                        final success = await transProvider.refundTransaction(
                          transaction,
                          productProvider,
                        );
                        if (success && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  const Text('Refund processed successfully!'),
                              backgroundColor: context.colors.success,
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.error,
                  foregroundColor: context.colors.onError,
                ),
                child: const Text('Issue Refund'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDetailItem(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                color: context.colors.onSurfaceVariant,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: Text(
              value,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color:
                    isBold ? context.colors.primary : context.colors.onSurface,
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transProvider = Provider.of<TransactionProvider>(context);
    final user = Provider.of<AuthProvider>(context).currentUserModel;

    final isAdminOrManager =
        user?.role == UserRole.admin || user?.role == UserRole.manager;

    final query = _searchController.text.trim().toLowerCase();

    final filteredList = transProvider.transactions.where((t) {
      final matchesSearch = query.isEmpty ||
          t.orderNumber.toLowerCase().contains(query) ||
          t.cashierName.toLowerCase().contains(query);
      final matchesType =
          _selectedTypeFilter == null || t.type == _selectedTypeFilter;
      final matchesPayment = _selectedPaymentFilter == null ||
          t.paymentMethod == _selectedPaymentFilter;
      final matchesCashier =
          _selectedCashier == null || t.cashierName == _selectedCashier;
      final matchesDate =
          _selectedDate == null || _isSameDay(t.createdAt, _selectedDate!);
      return matchesSearch &&
          matchesType &&
          matchesPayment &&
          matchesCashier &&
          matchesDate;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final totalPages =
        filteredList.isEmpty ? 1 : (filteredList.length / _pageSize).ceil();

    if (_currentPage > totalPages) _currentPage = totalPages;

    final startIndex = (_currentPage - 1) * _pageSize;
    final endIndex = (startIndex + _pageSize).clamp(0, filteredList.length);
    final paginatedTransactions = filteredList.isEmpty
        ? <TransactionModel>[]
        : filteredList.sublist(startIndex, endIndex);

    final totalRevenueToday = transProvider.totalRevenueToday;
    final transactionsCountToday = transProvider.transactionsCountToday;
    final isLoading = transProvider.isLoading;

    return LayoutBuilder(builder: (context, constraints) {
      final isMobile = Responsive.isMobileWidth(constraints.maxWidth);

      return Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Revenue Card
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                      color: context.colors.outlineVariant.withOpacity(0.3)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Revenue Today',
                              style: AppTypography.titleLarge.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                  fontSize: isMobile ? 14 : 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Helpers.formatCurrency(totalRevenueToday),
                              style: AppTypography.displayLarge.copyWith(
                                color: context.colors.primary,
                                fontSize: isMobile ? 20 : 28,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$transactionsCountToday Sales Transactions',
                              style: AppTypography.bodyMedium.copyWith(
                                  color: context.colors.outline,
                                  fontSize: isMobile ? 11 : 13),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: isMobile ? 44 : 56,
                        height: isMobile ? 44 : 56,
                        decoration: BoxDecoration(
                          color:
                              context.colors.primaryContainer.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.trending_up,
                            color: context.colors.primary,
                            size: isMobile ? 22 : 28),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Filters
              Text(
                'Transaction History',
                style: AppTypography.headlineMediumMobile.copyWith(
                    fontWeight: FontWeight.bold, fontSize: isMobile ? 18 : 22),
              ),
              const SizedBox(height: 12),

              _buildFilters(isMobile, transProvider.cashierNames),
              const SizedBox(height: 12),

              // Transaction Table Container
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.colors.outlineVariant.withOpacity(0.3),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.onSurface.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isLoading && filteredList.isEmpty
                      ? const Center(child: AppLoading())
                      : filteredList.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: EmptyState(
                                  icon: Icons.receipt_long_outlined,
                                  title: 'No transactions found',
                                  message: _hasActiveFilters
                                      ? 'Try adjusting or clearing your filters.'
                                      : 'Completed sales will appear here.',
                                  action: _hasActiveFilters
                                      ? TextButton.icon(
                                          onPressed: _clearFilters,
                                          icon: const Icon(
                                              Icons.filter_alt_off_outlined,
                                              size: 18),
                                          label: const Text('Clear filters'),
                                        )
                                      : null,
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                // Header
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Showing ${startIndex + 1}-${endIndex} of ${filteredList.length} transactions',
                                          style: AppTypography.labelMedium
                                              .copyWith(
                                            color: context.colors.outline,
                                            fontWeight: FontWeight.w500,
                                            fontSize: isMobile ? 10 : 12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: context.colors.primary
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Page $_currentPage of $totalPages',
                                          style:
                                              AppTypography.labelSmall.copyWith(
                                            color: context.colors.primary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: isMobile ? 9 : 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1),

                                // Table/List
                                Expanded(
                                  flex: 3,
                                  child: isMobile
                                      ? ListView.builder(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          itemCount:
                                              paginatedTransactions.length,
                                          itemBuilder: (context, index) {
                                            final t =
                                                paginatedTransactions[index];
                                            return TransactionListCard(
                                              transaction: t,
                                              compact: true,
                                              onTap: () =>
                                                  _showTransactionDetails(
                                                context,
                                                t,
                                                isAdminOrManager,
                                              ),
                                            );
                                          },
                                        )
                                      : ResponsiveDataTable(
                                          columns: const [
                                            DataColumn(
                                                label: Text('Date & Time')),
                                            DataColumn(label: Text('Order ID')),
                                            DataColumn(label: Text('Cashier')),
                                            DataColumn(label: Text('Type')),
                                            DataColumn(label: Text('Payment')),
                                            DataColumn(label: Text('Amount')),
                                            DataColumn(label: Text('Actions')),
                                          ],
                                          rows: paginatedTransactions.map((t) {
                                            final isRefund = t.type ==
                                                TransactionType.refund;
                                            return DataRow(
                                              cells: [
                                                DataCell(Text(
                                                    Helpers.formatDateTime(
                                                        t.createdAt))),
                                                DataCell(
                                                  Text(
                                                    '#${t.orderNumber}',
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                                DataCell(Text(t.cashierName)),
                                                DataCell(
                                                  StatusBadge(
                                                    label: t.type.name,
                                                    isSuccess: !isRefund,
                                                    isError: isRefund,
                                                  ),
                                                ),
                                                DataCell(Text(t
                                                    .paymentMethod.name
                                                    .toUpperCase())),
                                                DataCell(
                                                  Text(
                                                    '${isRefund ? '-' : ''}${Helpers.formatCurrency(t.totalAmount)}',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isRefund
                                                          ? context.colors.error
                                                          : context
                                                              .colors.onSurface,
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  Row(
                                                    children: [
                                                      IconButton(
                                                        icon: Icon(
                                                            Icons
                                                                .visibility_outlined,
                                                            color: context
                                                                .colors.primary,
                                                            size: 20),
                                                        onPressed: () =>
                                                            _showTransactionDetails(
                                                          context,
                                                          t,
                                                          isAdminOrManager,
                                                        ),
                                                        tooltip: 'View Details',
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            );
                                          }).toList(),
                                        ),
                                ),

                                const Divider(height: 1),

                                // Pagination
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10.0,
                                    horizontal: 16,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        flex: 1,
                                        child: Text(
                                          '${filteredList.length} total',
                                          style:
                                              AppTypography.labelSmall.copyWith(
                                            color: context.colors.outline,
                                            fontSize: isMobile ? 9 : 11,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: _currentPage > 1
                                                    ? context.colors.primary
                                                    : context.colors.outline
                                                        .withOpacity(0.3),
                                                width: 1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: IconButton(
                                              onPressed: _currentPage > 1
                                                  ? () {
                                                      setState(() {
                                                        _currentPage--;
                                                      });
                                                    }
                                                  : null,
                                              icon: Icon(
                                                Icons.chevron_left,
                                                color: _currentPage > 1
                                                    ? context.colors.primary
                                                    : context.colors.outline
                                                        .withOpacity(0.5),
                                                size: isMobile ? 16 : 20,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6),
                                              constraints:
                                                  const BoxConstraints(),
                                              splashRadius: 16,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: context.colors.primary
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: context.colors.primary
                                                    .withOpacity(0.2),
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              '$_currentPage/$totalPages',
                                              style: AppTypography.labelSmall
                                                  .copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: context.colors.primary,
                                                fontSize: isMobile ? 9 : 11,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: _currentPage < totalPages
                                                    ? context.colors.primary
                                                    : context.colors.outline
                                                        .withOpacity(0.3),
                                                width: 1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: IconButton(
                                              onPressed:
                                                  _currentPage < totalPages
                                                      ? () {
                                                          setState(() {
                                                            _currentPage++;
                                                          });
                                                        }
                                                      : null,
                                              icon: Icon(
                                                Icons.chevron_right,
                                                color: _currentPage < totalPages
                                                    ? context.colors.primary
                                                    : context.colors.outline
                                                        .withOpacity(0.5),
                                                size: isMobile ? 16 : 20,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6),
                                              constraints:
                                                  const BoxConstraints(),
                                              splashRadius: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ========== FILTERS ==========
  Widget _buildFilters(bool isMobile, List<String> cashiers) {
    return Column(
      children: [
        SearchBarWidget(
          controller: _searchController,
          hintText: '🔍 Search order number or cashier...',
          onChanged: (_) => setState(() => _currentPage = 1),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildTypeFilter(isMobile),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildPaymentFilter(isMobile),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildCashierFilter(cashiers, isMobile),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildDateFilter(isMobile),
            ),
          ],
        ),
        if (_hasActiveFilters) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
              label: Text(
                'Clear all filters',
                style: TextStyle(fontSize: isMobile ? 11 : 13),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTypeFilter(bool isMobile) {
    return DropdownButtonFormField<TransactionType?>(
      value: _selectedTypeFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Type',
        labelStyle: TextStyle(fontSize: isMobile ? 11 : 13),
        prefixIcon: const Icon(Icons.filter_alt_outlined, size: 18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: const OutlineInputBorder(),
        isDense: true,
        filled: true,
        fillColor: context.colors.surfaceContainerLowest,
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('All types')),
        ...TransactionType.values.map(
          (t) => DropdownMenuItem(
            value: t,
            child: Text(t.name.toUpperCase()),
          ),
        ),
      ],
      onChanged: (val) => setState(() {
        _selectedTypeFilter = val;
        _currentPage = 1;
      }),
    );
  }

  Widget _buildPaymentFilter(bool isMobile) {
    return DropdownButtonFormField<PaymentMethod?>(
      value: _selectedPaymentFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Payment',
        labelStyle: TextStyle(fontSize: isMobile ? 11 : 13),
        prefixIcon: const Icon(Icons.payments_outlined, size: 18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: const OutlineInputBorder(),
        isDense: true,
        filled: true,
        fillColor: context.colors.surfaceContainerLowest,
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('All payments')),
        ...PaymentMethod.values.map(
          (m) => DropdownMenuItem(
            value: m,
            child: Text(m.name.toUpperCase()),
          ),
        ),
      ],
      onChanged: (val) => setState(() {
        _selectedPaymentFilter = val;
        _currentPage = 1;
      }),
    );
  }

  Widget _buildCashierFilter(List<String> cashiers, bool isMobile) {
    final value = cashiers.contains(_selectedCashier) ? _selectedCashier : null;

    return DropdownButtonFormField<String?>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Cashier',
        labelStyle: TextStyle(fontSize: isMobile ? 11 : 13),
        prefixIcon: const Icon(Icons.person_outline, size: 18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: const OutlineInputBorder(),
        isDense: true,
        filled: true,
        fillColor: context.colors.surfaceContainerLowest,
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('All cashiers')),
        ...cashiers.map(
          (c) => DropdownMenuItem(value: c, child: Text(c)),
        ),
      ],
      onChanged: (val) => setState(() {
        _selectedCashier = val;
        _currentPage = 1;
      }),
    );
  }

  Widget _buildDateFilter(bool isMobile) {
    final label = _selectedDate == null
        ? 'Any date'
        : DateFormat('MMM dd, yyyy').format(_selectedDate!);

    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Date',
        labelStyle: TextStyle(fontSize: isMobile ? 11 : 13),
        prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: const OutlineInputBorder(),
        isDense: true,
        filled: true,
        fillColor: context.colors.surfaceContainerLowest,
      ),
      child: InkWell(
        onTap: _pickDate,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  color: _selectedDate == null
                      ? context.colors.onSurfaceVariant
                      : context.colors.onSurface,
                ),
              ),
            ),
            if (_selectedDate != null)
              InkWell(
                onTap: () => setState(() {
                  _selectedDate = null;
                  _currentPage = 1;
                }),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _currentPage = 1;
      });
    }
  }
}
