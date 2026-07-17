import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentMethod { card, cash, tap }

enum TransactionType { sale, refund }

class TransactionItemDetail {
  final String productId;
  final String productName;
  final String sku;
  final double price;
  final int quantity;

  TransactionItemDetail({
    required this.productId,
    required this.productName,
    required this.sku,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'sku': sku,
      'price': price,
      'quantity': quantity,
    };
  }

  factory TransactionItemDetail.fromMap(Map<String, dynamic> map) {
    return TransactionItemDetail(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      sku: map['sku'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      quantity: map['quantity'] ?? 0,
    );
  }
}

class TransactionModel {
  final String id;
  final String orderNumber;
  final String cashierId;
  final String cashierName;
  final int registerNumber;
  final double totalAmount;
  final double taxAmount;
  final double discountAmount;
  final PaymentMethod paymentMethod;
  final TransactionType type;
  final List<TransactionItemDetail> items;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.orderNumber,
    required this.cashierId,
    required this.cashierName,
    required this.registerNumber,
    required this.totalAmount,
    required this.taxAmount,
    required this.discountAmount,
    required this.paymentMethod,
    required this.type,
    required this.items,
    required this.createdAt,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String documentId) {
    PaymentMethod method = PaymentMethod.cash;
    if (map['paymentMethod'] == 'card') {
      method = PaymentMethod.card;
    } else if (map['paymentMethod'] == 'tap') {
      method = PaymentMethod.tap;
    }

    TransactionType tType = TransactionType.sale;
    if (map['type'] == 'refund') {
      tType = TransactionType.refund;
    }

    final rawItems = map['items'] as List<dynamic>? ?? [];
    final parsedItems = rawItems
        .map((e) => TransactionItemDetail.fromMap(e as Map<String, dynamic>))
        .toList();

    return TransactionModel(
      id: documentId,
      orderNumber: map['orderNumber'] ?? '',
      cashierId: map['cashierId'] ?? '',
      cashierName: map['cashierName'] ?? '',
      registerNumber: map['registerNumber'] ?? 1,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (map['taxAmount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (map['discountAmount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: method,
      type: tType,
      items: parsedItems,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderNumber': orderNumber,
      'cashierId': cashierId,
      'cashierName': cashierName,
      'registerNumber': registerNumber,
      'totalAmount': totalAmount,
      'taxAmount': taxAmount,
      'discountAmount': discountAmount,
      'paymentMethod': paymentMethod.name,
      'type': type.name,
      'items': items.map((e) => e.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

