import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../../utils/constants.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];
  double _discountAmount = 0.0;

  List<CartItemModel> get items => _items;
  double get discountAmount => _discountAmount;

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get taxAmount {
    final taxable = subtotal - _discountAmount;
    return (taxable > 0 ? taxable : 0.0) * AppConstants.taxRate;
  }

  double get grandTotal {
    final val = subtotal - _discountAmount + taxAmount;
    return val > 0 ? val : 0.0;
  }

  void addItem(ProductModel product) {
    final existingIndex =
        _items.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      if (_items[existingIndex].quantity < product.stockQuantity) {
        _items[existingIndex].quantity++;
      }
    } else {
      if (product.stockQuantity > 0) {
        _items.add(CartItemModel(product: product, quantity: 1));
      }
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void decreaseQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0 && quantity > 0) {
      if (quantity <= _items[index].product.stockQuantity) {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void setDiscount(double discount) {
    if (discount < 0) {
      _discountAmount = 0.0;
    } else if (discount > subtotal) {
      _discountAmount = subtotal;
    } else {
      _discountAmount = discount;
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _discountAmount = 0.0;
    notifyListeners();
  }
}
