import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String sku;
  final String imageUrl;
  final String categoryId;
  final String description;
  final double price;
  final double costPrice;
  final int stockQuantity;
  final int lowStockThreshold;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.imageUrl,
    required this.categoryId,
    required this.description,
    required this.price,
    required this.costPrice,
    required this.stockQuantity,
    required this.lowStockThreshold,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
  });

  bool get isLowStock => stockQuantity <= lowStockThreshold;

  factory ProductModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ProductModel(
      id: documentId,
      name: map['name'] ?? '',
      sku: map['sku'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      categoryId: map['categoryId'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      costPrice: (map['costPrice'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: map['stockQuantity'] ?? 0,
      lowStockThreshold: map['lowStockThreshold'] ?? 5,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'sku': sku,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
      'description': description,
      'price': price,
      'costPrice': costPrice,
      'stockQuantity': stockQuantity,
      'lowStockThreshold': lowStockThreshold,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  ProductModel copyWith({
    String? name,
    String? sku,
    String? imageUrl,
    String? categoryId,
    String? description,
    double? price,
    double? costPrice,
    int? stockQuantity,
    int? lowStockThreshold,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
