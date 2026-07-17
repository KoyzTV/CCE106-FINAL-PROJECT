import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import 'cart_provider.dart';
import 'product_provider.dart';

class TransactionProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  List<TransactionModel> get transactionsToday {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return _transactions.where((t) => t.createdAt.isAfter(todayStart)).toList();
  }

  double get totalRevenueToday {
    return transactionsToday.fold(0.0, (sum, t) {
      if (t.type == TransactionType.sale) {
        return sum + t.totalAmount;
      } else {
        return sum - t.totalAmount;
      }
    });
  }

  int get transactionsCountToday {
    return transactionsToday
        .where((t) => t.type == TransactionType.sale)
        .length;
  }

  double get averageBillToday {
    final count = transactionsCountToday;
    if (count == 0) return 0.0;
    return totalSalesToday / count;
  }

  List<TransactionModel> get salesToday {
    final sales =
        transactionsToday.where((t) => t.type == TransactionType.sale).toList();
    sales.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sales;
  }

  double get totalSalesToday {
    return salesToday.fold(0.0, (sum, t) => sum + t.totalAmount);
  }

  double get highestSaleToday {
    final sales = salesToday;
    if (sales.isEmpty) return 0.0;
    return sales.map((t) => t.totalAmount).reduce(max);
  }

  double get lowestSaleToday {
    final sales = salesToday;
    if (sales.isEmpty) return 0.0;
    return sales.map((t) => t.totalAmount).reduce(min);
  }

  List<String> get cashierNames {
    final names = _transactions.map((t) => t.cashierName).toSet().toList()
      ..sort();
    return names;
  }

  /// Aggregates sold quantity per product across all sales, newest data first.
  /// Used by the "top selling products" reporting surfaces.
  List<MapEntry<String, int>> get topSellingProducts {
    final counts = <String, int>{};
    for (final t in _transactions) {
      if (t.type != TransactionType.sale) continue;
      for (final item in t.items) {
        counts[item.productName] =
            (counts[item.productName] ?? 0) + item.quantity;
      }
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  TransactionProvider() {
    _loadTransactions();
  }

  void _loadTransactions() {
    _isLoading = true;
    _firestoreService.getTransactions().listen((list) {
      _transactions = list;
      _isLoading = false;
      notifyListeners();
    });
  }

  void refreshTransactions() {
    _loadTransactions();
  }

  Future<bool> checkout({
    required CartProvider cart,
    required ProductProvider productProvider,
    required String cashierId,
    required String cashierName,
    required PaymentMethod paymentMethod,
    required int registerNumber,
  }) async {
    if (cart.items.isEmpty) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyMMdd').format(now);
      final randomDigits = (1000 + Random().nextInt(9000)).toString();
      final orderNumber = 'ORD-$dateStr-$randomDigits';

      final details = cart.items.map((item) {
        return TransactionItemDetail(
          productId: item.product.id,
          productName: item.product.name,
          sku: item.product.sku,
          price: item.product.price,
          quantity: item.quantity,
        );
      }).toList();

      final transaction = TransactionModel(
        id: '',
        orderNumber: orderNumber,
        cashierId: cashierId,
        cashierName: cashierName,
        registerNumber: registerNumber,
        totalAmount: cart.grandTotal,
        taxAmount: cart.taxAmount,
        discountAmount: cart.discountAmount,
        paymentMethod: paymentMethod,
        type: TransactionType.sale,
        items: details,
        createdAt: DateTime.now(),
      );
      await _firestoreService.runCheckoutTransaction(transaction);

      cart.clearCart();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Checkout error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> refundTransaction(
      TransactionModel original, ProductProvider productProvider) async {
    _isLoading = true;
    notifyListeners();
    try {
      final refNumber = original.orderNumber.replaceAll('ORD', 'REF');
      final refund = TransactionModel(
        id: '',
        orderNumber: refNumber,
        cashierId: original.cashierId,
        cashierName: original.cashierName,
        registerNumber: original.registerNumber,
        totalAmount: original.totalAmount,
        taxAmount: original.taxAmount,
        discountAmount: original.discountAmount,
        paymentMethod: original.paymentMethod,
        type: TransactionType.refund,
        items: original.items,
        createdAt: DateTime.now(),
      );

      await _firestoreService.runRefundTransaction(refund);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Refund error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
