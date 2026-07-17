import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';
import '../../models/transaction_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/helpers.dart';
import '../../utils/constants.dart';
import '../../utils/responsive.dart';
import '../../widgets/common/pagination_controls.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _discountController = TextEditingController();
  final _cashPaidController = TextEditingController();
  final _transactionSearchController = TextEditingController();

  int _posCurrentPage = 1;
  int _transactionPage = 1;
  static const int _posPageSize = 8;
  static const int _transactionPageSize = 5;

  String _selectedTransactionFilter = 'All';
  late TabController _tabController;
  bool _isCartPanelVisible = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(_onSearchChanged);
    _transactionSearchController.addListener(_onTransactionSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false)
          .refreshTransactions();
    });
  }

  void _onSearchChanged() {
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    productProvider.setSearchQuery(_searchController.text);
    setState(() => _posCurrentPage = 1);
  }

  void _onTransactionSearchChanged() {
    setState(() => _transactionPage = 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _discountController.dispose();
    _cashPaidController.dispose();
    _transactionSearchController.removeListener(_onTransactionSearchChanged);
    _transactionSearchController.dispose();
    super.dispose();
  }

  void _showCheckoutDialog(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cart is empty. Add items before checkout.'),
          backgroundColor: context.colors.error,
        ),
      );
      return;
    }

    setState(() => _isCartPanelVisible = false);

    PaymentMethod selectedMethod = PaymentMethod.cash;
    double cashPaid = 0.0;
    _cashPaidController.clear();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final change = cashPaid - cart.grandTotal;
            final isCashInsufficient =
                selectedMethod == PaymentMethod.cash && change < 0;

            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.point_of_sale, color: context.colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Checkout',
                    style: AppTypography.titleLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: Responsive.dialogWidth(context, 400),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              context.colors.primary,
                              context.colors.primary.withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'TOTAL DUE',
                              style: AppTypography.labelMedium.copyWith(
                                color:
                                    context.colors.onPrimary.withOpacity(0.8),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Helpers.formatCurrency(cart.grandTotal),
                              style: AppTypography.displayLarge.copyWith(
                                color: context.colors.onPrimary,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Select Payment Method',
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMethodButton(
                              label: 'Cash',
                              icon: Icons.payments_outlined,
                              isSelected: selectedMethod == PaymentMethod.cash,
                              onTap: () => setDialogState(
                                () => selectedMethod = PaymentMethod.cash,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMethodButton(
                              label: 'Card',
                              icon: Icons.credit_card_outlined,
                              isSelected: selectedMethod == PaymentMethod.card,
                              onTap: () => setDialogState(
                                () => selectedMethod = PaymentMethod.card,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMethodButton(
                              label: 'Tap',
                              icon: Icons.contactless_outlined,
                              isSelected: selectedMethod == PaymentMethod.tap,
                              onTap: () => setDialogState(
                                () => selectedMethod = PaymentMethod.tap,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (selectedMethod == PaymentMethod.cash) ...[
                        const SizedBox(height: 20),
                        Text(
                          'Cash Received',
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _cashPaidController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: AppTypography.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            prefixText: '₱ ',
                            hintText: '0.00',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (val) {
                            setDialogState(() {
                              cashPaid = double.tryParse(val) ?? 0.0;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Change:',
                              style: AppTypography.bodyLarge.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              Helpers.formatCurrency(
                                  change >= 0 ? change : 0.0),
                              style: AppTypography.titleLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: change >= 0
                                    ? context.colors.success
                                    : context.colors.error,
                              ),
                            ),
                          ],
                        ),
                        if (isCashInsufficient) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: context.colors.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: context.colors.error,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Insufficient cash amount. Please enter a valid amount.',
                                    style: AppTypography.labelMedium.copyWith(
                                      color: context.colors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isCashInsufficient
                      ? null
                      : () => _processCheckout(
                            dialogContext,
                            selectedMethod,
                            cashPaid,
                            change >= 0 ? change : 0.0,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCashInsufficient
                        ? context.colors.onSurfaceVariant
                        : context.colors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Complete Sale'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMethodButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primaryContainer
              : context.colors.surfaceContainerLow,
          border: Border.all(
            color: isSelected
                ? context.colors.primary
                : context.colors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? context.colors.onPrimaryContainer
                  : context.colors.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: isSelected
                    ? context.colors.onPrimaryContainer
                    : context.colors.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processCheckout(
    BuildContext dialogContext,
    PaymentMethod method,
    double cashPaid,
    double change,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    final transProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    Navigator.pop(dialogContext);

    if (cart.items.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Cart is empty. Cannot proceed with checkout.'),
          backgroundColor: context.colors.error,
        ),
      );
      return;
    }

    final cashierId = auth.currentUserModel?.id ?? 'Guest';
    final cashierName = auth.currentUserModel?.name ?? 'Cashier';
    final receiptData = _prepareReceiptData(cart);

    try {
      final success = await transProvider.checkout(
        cart: cart,
        productProvider: productProvider,
        cashierId: cashierId,
        cashierName: cashierName,
        paymentMethod: method,
        registerNumber: 2,
      );

      if (!mounted) return;

      if (success) {
        messenger.showSnackBar(
          SnackBar(
            content: const Text('✅ Transaction completed successfully!'),
            backgroundColor: context.colors.success,
            duration: const Duration(seconds: 2),
          ),
        );

        _showReceiptPreview(
          context: context,
          items: receiptData['items'] as List<CartItemModel>,
          subtotal: receiptData['subtotal'] as double,
          discount: receiptData['discount'] as double,
          tax: receiptData['tax'] as double,
          total: receiptData['total'] as double,
          cashier: cashierName,
          method: method,
          amountPaid: method == PaymentMethod.cash
              ? cashPaid
              : receiptData['total'] as double,
          change: method == PaymentMethod.cash ? change : 0.0,
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content:
                const Text('❌ Failed to complete checkout. Please try again.'),
            backgroundColor: context.colors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('An error occurred during checkout: ${e.toString()}'),
          backgroundColor: context.colors.error,
        ),
      );
    }
  }

  void _showReceiptPreview({
    required BuildContext context,
    required List<CartItemModel> items,
    required double subtotal,
    required double discount,
    required double tax,
    required double total,
    required String cashier,
    required PaymentMethod method,
    required double amountPaid,
    required double change,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          title: Center(
            child: Column(
              children: [
                Icon(Icons.receipt_long,
                    color: context.colors.primary, size: 40),
                const SizedBox(height: 8),
                Text(
                  'Sales Receipt',
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          content: SizedBox(
            width: Responsive.dialogWidth(context, 320),
            height: 500,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    'MINI MARKET POS',
                    style: AppTypography.titleLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    'Supermarket Terminal #2',
                    style: AppTypography.labelMedium.copyWith(
                      color: context.colors.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Divider(thickness: 1, color: context.colors.outlineVariant),
                  const SizedBox(height: 8),
                  _buildReceiptRow(
                    'Date & Time',
                    DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
                  ),
                  _buildReceiptRow('Cashier', cashier),
                  _buildReceiptRow('Payment', method.name.toUpperCase()),
                  const SizedBox(height: 8),
                  Divider(thickness: 1, color: context.colors.outlineVariant),
                  const SizedBox(height: 8),
                  ...items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.product.name} x${item.quantity}',
                              style: AppTypography.bodyMedium,
                            ),
                          ),
                          Text(Helpers.formatCurrency(item.totalPrice)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  Divider(thickness: 1, color: context.colors.outlineVariant),
                  const SizedBox(height: 8),
                  _buildReceiptRow(
                      'Subtotal', Helpers.formatCurrency(subtotal)),
                  _buildReceiptRow(
                      'Discount', '- ${Helpers.formatCurrency(discount)}'),
                  _buildReceiptRow(
                    'Sales Tax (${(AppConstants.taxRate * 100).toInt()}%)',
                    Helpers.formatCurrency(tax),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Grand Total',
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        Helpers.formatCurrency(total),
                        style: AppTypography.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Divider(thickness: 1, color: context.colors.outlineVariant),
                  const SizedBox(height: 8),
                  _buildReceiptRow(
                      'Amount Tendered', Helpers.formatCurrency(amountPaid)),
                  _buildReceiptRow(
                      'Change Due', Helpers.formatCurrency(change)),
                  const SizedBox(height: 16),
                  Text(
                    'Thank you for shopping with us!',
                    style: AppTypography.bodyMedium.copyWith(
                      fontStyle: FontStyle.italic,
                      color: context.colors.outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.print),
              label: const Text('Print'),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primary,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: context.colors.outline,
            ),
          ),
          Text(
            value,
            style: AppTypography.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _prepareReceiptData(CartProvider cart) {
    return {
      'items': List<CartItemModel>.from(cart.items),
      'subtotal': cart.subtotal,
      'discount': cart.discountAmount,
      'tax': cart.taxAmount,
      'total': cart.grandTotal,
    };
  }

  void _showDiscountDialog(BuildContext context, CartProvider cart) {
    _discountController.text = cart.discountAmount.toString();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Apply Discount',
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter discount amount',
                style: AppTypography.bodyMedium.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _discountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  prefixText: '₱ ',
                  labelText: 'Discount Value',
                  hintText: '0.00',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(_discountController.text) ?? 0.0;
                if (amt < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Discount cannot be negative.'),
                      backgroundColor: context.colors.error,
                    ),
                  );
                  return;
                }
                if (amt > cart.subtotal) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Discount cannot exceed subtotal.'),
                      backgroundColor: context.colors.error,
                    ),
                  );
                  return;
                }
                cart.setDiscount(amt);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primary,
              ),
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  void _showTransactionDetails(
      BuildContext context, TransactionModel transaction) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                transaction.type == TransactionType.sale
                    ? Icons.receipt
                    : Icons.receipt_long,
                color: context.colors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Transaction Details',
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            height: 400,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Transaction ID', transaction.id),
                  _buildDetailRow(
                      'Type', transaction.type.toString().split('.').last),
                  _buildDetailRow('Cashier', transaction.cashierName),
                  _buildDetailRow(
                    'Payment',
                    transaction.paymentMethod.toString().split('.').last,
                  ),
                  _buildDetailRow(
                    'Date',
                    DateFormat('MMM dd, yyyy hh:mm a')
                        .format(transaction.createdAt),
                  ),
                  const Divider(),
                  const Text('Items:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...transaction.items.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${item.productName} x${item.quantity}'),
                            Text(Helpers.formatCurrency(
                                item.price * item.quantity)),
                          ],
                        ),
                      )),
                  const Divider(),
                  _buildDetailRow(
                    'Total',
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
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                final cartItems = transaction.items.map((item) {
                  return CartItemModel(
                    product: ProductModel(
                      id: item.productId,
                      name: item.productName,
                      price: item.price,
                      stockQuantity: 0,
                      sku: '',
                      description: '',
                      imageUrl: '',
                      categoryId: '',
                      costPrice: 0.0,
                      lowStockThreshold: 0,
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      isActive: true,
                    ),
                    quantity: item.quantity,
                  );
                }).toList();

                _showReceiptPreview(
                  context: context,
                  items: cartItems,
                  subtotal: transaction.totalAmount,
                  discount: 0.0,
                  tax: 0.0,
                  total: transaction.totalAmount,
                  cashier: transaction.cashierName,
                  method: transaction.paymentMethod,
                  amountPaid: transaction.totalAmount,
                  change: 0.0,
                );
              },
              icon: const Icon(Icons.print),
              label: const Text('Print'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Label - may limit sa width
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                color: isBold ? null : context.colors.outline,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 8), // Space between label and value
          // Value - naka-align sa right
          Expanded(
            flex: 1,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final transactionProvider = Provider.of<TransactionProvider>(context);

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: Column(
        children: [
          // MODERN APP BAR WITH CART ICON
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: context.colors.surface,
              boxShadow: [
                BoxShadow(
                  color: context.colors.onSurface.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.point_of_sale,
                    color: context.colors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'POS Terminal',
                        style: AppTypography.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Register #2 • ${DateFormat('EEEE, MMM d').format(DateTime.now())}',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.colors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (cart.items.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  const Text('Cart is empty. Add items first.'),
                              backgroundColor: context.colors.warning,
                            ),
                          );
                        } else {
                          setState(() {
                            _isCartPanelVisible = !_isCartPanelVisible;
                          });
                        }
                      },
                      icon: Icon(
                        Icons.shopping_cart_outlined,
                        color: context.colors.primary,
                        size: 28,
                      ),
                    ),
                    if (cart.totalItems > 0)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: context.colors.error,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            '${cart.totalItems}',
                            style: TextStyle(
                              color: context.colors.onError,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: context.colors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: context.colors.onPrimary,
              unselectedLabelColor: context.colors.onSurfaceVariant,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              tabs: const [
                Tab(text: '🛒 POS'),
                Tab(text: '📋 History'),
              ],
            ),
          ),

          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPOSLayout(productProvider, categoryProvider, cart),
                _buildTransactionHistory(transactionProvider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPOSLayout(
    ProductProvider productProvider,
    CategoryProvider categoryProvider,
    CartProvider cart,
  ) {
    return LayoutBuilder(builder: (context, constraints) {
      final isWideScreen = Responsive.isDesktopWidth(constraints.maxWidth);

      return Stack(
        children: [
          // Main POS Content
          Positioned.fill(
            child: isWideScreen
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildPOSCatalogGrid(
                            productProvider, categoryProvider, cart, true),
                      ),
                      const VerticalDivider(width: 1),
                      // Cart Panel (Always visible on wide screen)
                      SizedBox(
                        width: 380,
                        child: _buildCartPanel(cart, true),
                      ),
                    ],
                  )
                : _buildPOSCatalogGrid(
                    productProvider, categoryProvider, cart, false),
          ),
          if (!isWideScreen && _isCartPanelVisible)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isCartPanelVisible = false),
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                  child: GestureDetector(
                    onTap: () {}, // Prevent closing when tapping inside
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.7,
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.colors.onSurface.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Drag Handle
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: context.colors.outlineVariant,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            // Close Button
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                onPressed: () =>
                                    setState(() => _isCartPanelVisible = false),
                                icon: Icon(
                                  Icons.close,
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            // Cart Panel
                            Expanded(
                              child: _buildCartPanel(cart, false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildPOSCatalogGrid(
    ProductProvider productProvider,
    CategoryProvider categoryProvider,
    CartProvider cart,
    bool isWideScreen,
  ) {
    final filteredPOSProducts = productProvider.filteredProducts;
    final totalPOSPages = filteredPOSProducts.isEmpty
        ? 1
        : (filteredPOSProducts.length / _posPageSize).ceil();

    if (_posCurrentPage > totalPOSPages) {
      _posCurrentPage = totalPOSPages;
    }

    final posStartIndex = (_posCurrentPage - 1) * _posPageSize;
    final posEndIndex =
        (posStartIndex + _posPageSize).clamp(0, filteredPOSProducts.length);
    final paginatedPOSProducts = filteredPOSProducts.isEmpty
        ? <ProductModel>[]
        : filteredPOSProducts.sublist(posStartIndex, posEndIndex);

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.colors.outlineVariant.withOpacity(0.2),
              ),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '🔍 Search products...',
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          productProvider.setSearchQuery('');
                          setState(() => _posCurrentPage = 1);
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Category Chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categoryProvider.categories.length + 1,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildCategoryChip(
                    context,
                    label: 'All',
                    isSelected: productProvider.selectedCategoryId.isEmpty,
                    onTap: () {
                      productProvider.selectCategory('');
                      setState(() => _posCurrentPage = 1);
                    },
                  );
                }
                final category = categoryProvider.categories[index - 1];
                return _buildCategoryChip(
                  context,
                  label: category.name,
                  isSelected: productProvider.selectedCategoryId == category.id,
                  onTap: () {
                    productProvider.selectCategory(category.id);
                    setState(() => _posCurrentPage = 1);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filteredPOSProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 5,
                          color: context.colors.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: AppTypography.titleMedium.copyWith(
                            color: context.colors.outline,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search',
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.colors.outline,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isWideScreen ? 4 : 2,
                            crossAxisSpacing: isWideScreen ? 12 : 8,
                            mainAxisSpacing: isWideScreen ? 12 : 8,
                            childAspectRatio: isWideScreen ? 0.9 : 0.85,
                          ),
                          itemCount: paginatedPOSProducts.length,
                          itemBuilder: (context, index) {
                            final p = paginatedPOSProducts[index];
                            return _buildModernProductCard(context, p, cart);
                          },
                        ),
                      ),
                      if (totalPOSPages > 1)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: PaginationControls(
                            currentPage: _posCurrentPage,
                            totalPages: totalPOSPages,
                            onPageChanged: (page) {
                              setState(() => _posCurrentPage = page);
                            },
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primary
              : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? context.colors.primary
                : context.colors.outlineVariant.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isSelected
                ? context.colors.onPrimary
                : context.colors.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildModernProductCard(
    BuildContext context,
    ProductModel product,
    CartProvider cart,
  ) {
    final hasStock = product.stockQuantity > 0;
    final cartIndex =
        cart.items.indexWhere((item) => item.product.id == product.id);
    final quantityInCart = cartIndex >= 0 ? cart.items[cartIndex].quantity : 0;
    final canAddMore = hasStock && (quantityInCart < product.stockQuantity);

    return GestureDetector(
      onTap: () {
        if (canAddMore) {
          // AUTO-ADD TO CART
          cart.addItem(product);

          // Show feedback
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${product.name} added to cart'),
              duration: const Duration(milliseconds: 600),
              backgroundColor: context.colors.success,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
            ),
          );
        } else {
          // Show why can't add
          if (!hasStock) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${product.name} is out of stock'),
                backgroundColor: context.colors.error,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
              ),
            );
          } else if (quantityInCart >= product.stockQuantity) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Max stock reached for ${product.name}'),
                backgroundColor: context.colors.warning,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
              ),
            );
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.colors.outlineVariant.withOpacity(0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: context.colors.onSurface.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    product.imageUrl.isNotEmpty
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: context.colors.surfaceContainerLow,
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: context.colors.outline,
                                  size: 32,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: context.colors.surfaceContainerLow,
                            child: Icon(
                              Icons.image,
                              color: context.colors.outline,
                              size: 32,
                            ),
                          ),
                    if (product.isLowStock && hasStock)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.error,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Low Stock',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.colors.onError,
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    if (!hasStock)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.5),
                          child: Center(
                            child: Text(
                              'OUT OF STOCK',
                              style: AppTypography.labelMedium.copyWith(
                                color: context.colors.onError,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Show quantity in cart badge
                    if (quantityInCart > 0 && hasStock)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '$quantityInCart in cart',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.colors.onPrimary,
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(3.19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: AppTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Helpers.formatCurrency(product.price),
                          style: AppTypography.titleSmall.copyWith(
                            color: context.colors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${product.stockQuantity}',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.colors.onSurfaceVariant,
                              fontSize: 9,
                            ),
                          ),
                        ),
                        if (canAddMore)
                          GestureDetector(
                            onTap: () {
                              cart.addItem(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('✅ ${product.name} added'),
                                  duration: const Duration(milliseconds: 400),
                                  backgroundColor: context.colors.success,
                                  behavior: SnackBarBehavior.floating,
                                  margin: const EdgeInsets.all(16),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: context.colors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add,
                                color: context.colors.onPrimary,
                                size: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartPanel(CartProvider cart, bool isWideScreen) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        border: isWideScreen
            ? Border(
                left: BorderSide(
                  color: context.colors.outlineVariant.withOpacity(0.2),
                ),
              )
            : null,
      ),
      child: Column(
        children: [
          // Cart Header - REMOVED the close button from here
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.shopping_cart,
                        color: context.colors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Cart',
                      style: AppTypography.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${cart.totalItems} items',
                    style: AppTypography.labelMedium.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Cart Items with EDIT QUANTITY
          Expanded(
            child: cart.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 48,
                          color: context.colors.outline.withOpacity(0.5),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cart is empty',
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.colors.outline,
                          ),
                        ),
                        Text(
                          'Tap products to add',
                          style: AppTypography.labelSmall.copyWith(
                            color: context.colors.outline,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: cart.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return _buildEditableCartItem(item, cart);
                    },
                  ),
          ),
          // Cart Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              border: Border(
                top: BorderSide(
                  color: context.colors.outlineVariant.withOpacity(0.2),
                ),
              ),
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                    context, 'Subtotal', Helpers.formatCurrency(cart.subtotal)),
                const SizedBox(height: 4),
                _buildSummaryRow(
                  context,
                  'Discount',
                  '-${Helpers.formatCurrency(cart.discountAmount)}',
                  isDiscount: true,
                ),
                const SizedBox(height: 4),
                _buildSummaryRow(
                  context,
                  'Tax (${(AppConstants.taxRate * 100).toInt()}%)',
                  Helpers.formatCurrency(cart.taxAmount),
                ),
                const SizedBox(height: 8),
                Divider(color: context.colors.outlineVariant.withOpacity(0.3)),
                const SizedBox(height: 8),
                _buildSummaryRow(
                  context,
                  'Total',
                  Helpers.formatCurrency(cart.grandTotal),
                  isTotal: true,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: cart.items.isEmpty
                            ? null
                            : () => _showDiscountDialog(context, cart),
                        icon: const Icon(Icons.discount_outlined, size: 18),
                        label: const Text('Discount'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: cart.items.isEmpty
                            ? null
                            : () => _showCheckoutDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.colors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Checkout',
                          style: TextStyle(
                            color: context.colors.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableCartItem(CartItemModel item, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 40,
              height: 40,
              color: context.colors.surfaceContainerLowest,
              child: item.product.imageUrl.isNotEmpty
                  ? Image.network(
                      item.product.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.image,
                          color: context.colors.outline,
                          size: 20,
                        );
                      },
                    )
                  : Icon(
                      Icons.image,
                      color: context.colors.outline,
                      size: 20,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  Helpers.formatCurrency(item.product.price),
                  style: AppTypography.labelSmall.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Quantity Controls
          Row(
            children: [
              // Minus Button
              GestureDetector(
                onTap: () {
                  if (item.quantity > 1) {
                    cart.updateQuantity(item.product.id, item.quantity - 1);
                  } else {
                    cart.removeItem(item.product.id);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: context.colors.onSurfaceVariant,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${item.quantity}',
                style: AppTypography.labelMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              // Plus Button
              GestureDetector(
                onTap: () {
                  if (item.quantity < item.product.stockQuantity) {
                    cart.updateQuantity(item.product.id, item.quantity + 1);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('Max stock reached for ${item.product.name}'),
                        backgroundColor: context.colors.warning,
                        duration: const Duration(milliseconds: 800),
                      ),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.add,
                    color: context.colors.onPrimary,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Delete Button
              GestureDetector(
                onTap: () {
                  cart.removeItem(item.product.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Removed ${item.product.name}'),
                      backgroundColor: context.colors.error,
                      duration: const Duration(milliseconds: 500),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.delete_outline,
                    color: context.colors.error,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold)
              : AppTypography.bodyMedium.copyWith(
                  color: isDiscount
                      ? context.colors.success
                      : context.colors.onSurfaceVariant,
                ),
        ),
        Text(
          value,
          style: isTotal
              ? AppTypography.titleLarge.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.bold,
                )
              : AppTypography.bodyMedium.copyWith(
                  color: isDiscount
                      ? context.colors.success
                      : context.colors.onSurfaceVariant,
                  fontWeight: isDiscount ? FontWeight.w600 : FontWeight.normal,
                ),
        ),
      ],
    );
  }

  Widget _buildTransactionHistory(TransactionProvider transactionProvider) {
    final allTransactions = transactionProvider.transactions;

    String searchQuery = _transactionSearchController.text.toLowerCase();
    var filteredTransactions = allTransactions.where((t) {
      if (searchQuery.isEmpty) return true;
      return t.cashierName.toLowerCase().contains(searchQuery) ||
          t.id.toLowerCase().contains(searchQuery) ||
          t.items.any(
              (item) => item.productName.toLowerCase().contains(searchQuery));
    }).toList();

    if (_selectedTransactionFilter != 'All') {
      filteredTransactions = filteredTransactions.where((t) {
        if (_selectedTransactionFilter == 'Sales') {
          return t.type == TransactionType.sale;
        } else if (_selectedTransactionFilter == 'Returns') {
          return t.type == TransactionType.refund;
        }
        return true;
      }).toList();
    }

    filteredTransactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final totalTransactions = filteredTransactions.length;
    const int itemsPerPage = _transactionPageSize;
    final totalPages =
        totalTransactions > 0 ? (totalTransactions / itemsPerPage).ceil() : 1;

    if (_transactionPage > totalPages && totalPages > 0) {
      _transactionPage = totalPages;
    }

    final startIndex = (_transactionPage - 1) * itemsPerPage;
    final endIndex = (startIndex + itemsPerPage) > totalTransactions
        ? totalTransactions
        : startIndex + itemsPerPage;

    final paginatedTransactions = filteredTransactions.isEmpty
        ? <TransactionModel>[]
        : filteredTransactions.sublist(startIndex, endIndex);

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // Search and Filter
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: context.colors.outlineVariant.withOpacity(0.2),
                    ),
                  ),
                  child: TextField(
                    controller: _transactionSearchController,
                    decoration: InputDecoration(
                      hintText: '🔍 Search transactions...',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      suffixIcon: _transactionSearchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _transactionSearchController.clear();
                                setState(() => _transactionPage = 1);
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: context.colors.outlineVariant.withOpacity(0.2),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedTransactionFilter,
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All')),
                      DropdownMenuItem(value: 'Sales', child: Text('Sales')),
                      DropdownMenuItem(
                          value: 'Returns', child: Text('Returns')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedTransactionFilter = value!;
                        _transactionPage = 1;
                      });
                    },
                    style: TextStyle(
                      color: context.colors.onSurface,
                      fontSize: 13,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    icon: Icon(
                      Icons.arrow_drop_down,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Transaction List
          Expanded(
            child: transactionProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : paginatedTransactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: context.colors.outline,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No transactions found',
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
                      )
                    : ListView.separated(
                        itemCount: paginatedTransactions.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final transaction = paginatedTransactions[index];
                          return _buildTransactionCard(
                            context,
                            transaction,
                          );
                        },
                      ),
          ),

          // Pagination
          if (totalPages > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _transactionPage > 1
                        ? () {
                            setState(() => _transactionPage--);
                          }
                        : null,
                    icon: Icon(
                      Icons.chevron_left,
                      color: _transactionPage > 1
                          ? context.colors.onSurface
                          : context.colors.outline,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_transactionPage / $totalPages',
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _transactionPage < totalPages
                        ? () {
                            setState(() => _transactionPage++);
                          }
                        : null,
                    icon: Icon(
                      Icons.chevron_right,
                      color: _transactionPage < totalPages
                          ? context.colors.onSurface
                          : context.colors.outline,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(
    BuildContext context,
    TransactionModel transaction,
  ) {
    final isSale = transaction.type == TransactionType.sale;

    return GestureDetector(
      onTap: () => _showTransactionDetails(context, transaction),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: context.colors.outlineVariant.withOpacity(0.15),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSale
                    ? context.colors.success.withOpacity(0.1)
                    : context.colors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSale ? Icons.arrow_upward : Icons.arrow_downward,
                color: isSale ? context.colors.success : context.colors.error,
                size: 10,
              ),
            ),
            const SizedBox(width: 6),

            // Transaction Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Row 1: ID + Amount
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${isSale ? 'Sale' : 'Return'} #${transaction.id.substring(0, 6)}',
                          style: AppTypography.labelSmall.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Helpers.formatCurrency(transaction.totalAmount),
                        style: AppTypography.labelSmall.copyWith(
                          color: isSale
                              ? context.colors.success
                              : context.colors.error,
                          fontWeight: FontWeight.bold,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(
                              transaction.paymentMethod
                                  .toString()
                                  .split('.')
                                  .last,
                              style: AppTypography.labelSmall.copyWith(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 7,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                transaction.cashierName,
                                style: AppTypography.labelSmall.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                  fontSize: 7,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '${transaction.items.length}',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.colors.onSurfaceVariant,
                              fontSize: 7,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Container(
                            width: 2,
                            height: 2,
                            decoration: BoxDecoration(
                              color: context.colors.outline,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            DateFormat('MM/dd').format(transaction.createdAt),
                            style: AppTypography.labelSmall.copyWith(
                              color: context.colors.outline,
                              fontSize: 7,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(
              Icons.chevron_right,
              color: context.colors.outline,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
