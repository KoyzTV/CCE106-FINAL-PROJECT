// Unit tests for MiniMarket POS core logic.
//
// These intentionally avoid pumping the full `MyApp`: the app's startup path
// depends on Firebase platform channels (via AuthProvider -> AuthService ->
// FirebaseAuth.instance), which are unavailable in a plain `flutter test` host
// and leave the app on an indeterminate loading spinner (so `pumpAndSettle`
// never settles). Instead we test the pure, Firebase-free business logic.

import 'package:flutter_test/flutter_test.dart';

import 'package:mini_market_pos/models/product_model.dart';
import 'package:mini_market_pos/providers/cart_provider.dart';
import 'package:mini_market_pos/utils/responsive.dart';
import 'package:mini_market_pos/utils/helpers.dart';

ProductModel _product({
  String id = 'p1',
  double price = 100.0,
  int stock = 10,
}) {
  final now = DateTime(2024, 1, 1);
  return ProductModel(
    id: id,
    name: 'Test $id',
    sku: 'SKU-$id',
    imageUrl: '',
    categoryId: 'c1',
    description: '',
    price: price,
    costPrice: 50.0,
    stockQuantity: stock,
    lowStockThreshold: 5,
    createdAt: now,
    updatedAt: now,
    isActive: true,
  );
}

void main() {
  group('Responsive breakpoints', () {
    test('classifies widths into mobile / tablet / desktop', () {
      // mobile: < 600
      expect(Responsive.isMobileWidth(320), isTrue);
      expect(Responsive.isMobileWidth(599.9), isTrue);
      expect(Responsive.isMobileWidth(600), isFalse);

      // tablet: 600 – 1024
      expect(Responsive.isTabletWidth(600), isTrue);
      expect(Responsive.isTabletWidth(1023.9), isTrue);
      expect(Responsive.isTabletWidth(1024), isFalse);

      // desktop: >= 1024
      expect(Responsive.isDesktopWidth(1024), isTrue);
      expect(Responsive.isDesktopWidth(1440), isTrue);
    });

    test('valueWidth returns the value for the matching tier', () {
      int columns(double w) =>
          Responsive.valueWidth<int>(w, mobile: 1, tablet: 2, desktop: 4);

      expect(columns(360), 1);
      expect(columns(768), 2);
      expect(columns(1440), 4);
    });
  });

  group('CartProvider math', () {
    test('subtotal, 12% tax and grand total compute correctly', () {
      final cart = CartProvider();
      cart.addItem(_product(price: 100.0, stock: 10)); // qty 1

      expect(cart.subtotal, 100.0);
      expect(cart.taxAmount, closeTo(12.0, 0.0001));
      expect(cart.grandTotal, closeTo(112.0, 0.0001));
    });

    test('addItem never exceeds available stock', () {
      final cart = CartProvider();
      final p = _product(id: 'x', price: 10.0, stock: 2);
      cart.addItem(p);
      cart.addItem(p);
      cart.addItem(p); // would exceed stock of 2

      expect(cart.totalItems, 2);
    });

    test('does not add an out-of-stock product', () {
      final cart = CartProvider();
      cart.addItem(_product(id: 'z', stock: 0));

      expect(cart.items, isEmpty);
    });

    test('setDiscount is clamped between 0 and subtotal', () {
      final cart = CartProvider();
      cart.addItem(_product(price: 100.0, stock: 10)); // subtotal 100

      cart.setDiscount(-5);
      expect(cart.discountAmount, 0.0);

      cart.setDiscount(250);
      expect(cart.discountAmount, 100.0); // clamped down to subtotal

      cart.setDiscount(30);
      expect(cart.discountAmount, 30.0);
      // (100 - 30) + tax(70 * 0.12 = 8.4) = 78.4
      expect(cart.grandTotal, closeTo(78.4, 0.0001));
    });

    test('clearCart empties items and resets discount', () {
      final cart = CartProvider();
      cart.addItem(_product());
      cart.setDiscount(10);

      cart.clearCart();

      expect(cart.items, isEmpty);
      expect(cart.discountAmount, 0.0);
      expect(cart.grandTotal, 0.0);
    });
  });

  group('Helpers.formatCurrency', () {
    test('includes the peso symbol and two decimal places', () {
      final formatted = Helpers.formatCurrency(1234.5);
      expect(formatted.contains('₱'), isTrue);
      expect(formatted.contains('.50'), isTrue);
    });
  });
}
