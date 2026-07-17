import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../../utils/constants.dart';
import '../../utils/responsive.dart';
import '../common/app_loading.dart';
import '../common/empty_state.dart';
import '../common/status_badge.dart';

enum LowStockSort { lowestStock, productName, category }

extension on LowStockSort {
  String get label => switch (this) {
        LowStockSort.lowestStock => 'Lowest stock',
        LowStockSort.productName => 'Product name',
        LowStockSort.category => 'Category',
      };
}

/// Lists every product at or below its low-stock threshold, with a suggested
/// restock quantity. Backed by the live Firestore product stream.
class LowStockDialog extends StatefulWidget {
  const LowStockDialog({super.key});

  @override
  State<LowStockDialog> createState() => _LowStockDialogState();
}

class _LowStockDialogState extends State<LowStockDialog> {
  LowStockSort _sort = LowStockSort.lowestStock;

  String _categoryName(List<CategoryModel> categories, String categoryId) {
    for (final c in categories) {
      if (c.id == categoryId) return c.name;
    }
    return 'Uncategorised';
  }

  List<ProductModel> _sorted(
    List<ProductModel> products,
    List<CategoryModel> categories,
  ) {
    final list = [...products];
    switch (_sort) {
      case LowStockSort.lowestStock:
        list.sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
      case LowStockSort.productName:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case LowStockSort.category:
        list.sort((a, b) {
          final ca = _categoryName(categories, a.categoryId).toLowerCase();
          final cb = _categoryName(categories, b.categoryId).toLowerCase();
          final byCategory = ca.compareTo(cb);
          return byCategory != 0 ? byCategory : a.name.compareTo(b.name);
        });
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final categories = context.watch<CategoryProvider>().categories;
    final lowStock = _sorted(productProvider.lowStockProducts, categories);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: context.colors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Low Stock Alerts',
              style: AppTypography.titleLarge
                  .copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 560),
        child: productProvider.isLoading
            ? const SizedBox(height: 180, child: AppLoading())
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${lowStock.length} product(s) need restocking',
                    style: AppTypography.bodyMedium
                        .copyWith(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  _buildSortSelector(),
                  const SizedBox(height: 12),
                  if (lowStock.isEmpty)
                    const EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'Stock levels are healthy',
                      message: 'No products are below their threshold.',
                      compact: true,
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: lowStock.length,
                        separatorBuilder: (_, __) => const Divider(height: 20),
                        itemBuilder: (context, index) {
                          final product = lowStock[index];
                          return _LowStockRow(
                            product: product,
                            categoryName:
                                _categoryName(categories, product.categoryId),
                          );
                        },
                      ),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }

  Widget _buildSortSelector() {
    return Row(
      children: [
        Text(
          'Sort by',
          style: AppTypography.labelMedium
              .copyWith(color: context.colors.onSurfaceVariant),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<LowStockSort>(
            value: _sort,
            isExpanded: true,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: LowStockSort.values
                .map(
                  (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _sort = value);
            },
          ),
        ),
      ],
    );
  }
}

class _LowStockRow extends StatelessWidget {
  final ProductModel product;
  final String categoryName;

  const _LowStockRow({required this.product, required this.categoryName});

  /// Suggests topping stock up to a multiple of the threshold, never below 1.
  int get _restockQty {
    final target = product.lowStockThreshold * AppConstants.restockMultiplier;
    final needed = target - product.stockQuantity;
    return needed > 0 ? needed : 1;
  }

  @override
  Widget build(BuildContext context) {
    final isOut = product.stockQuantity <= 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 52,
            height: 52,
            child: product.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => ColoredBox(
                      color: context.colors.surfaceContainerLow,
                    ),
                    errorWidget: (_, __, ___) => ColoredBox(
                      color: context.colors.surfaceContainerLow,
                      child: const Icon(Icons.image_not_supported_outlined,
                          size: 18),
                    ),
                  )
                : ColoredBox(
                    color: context.colors.surfaceContainerLow,
                    child: const Icon(Icons.inventory_2_outlined, size: 20),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: AppTypography.bodyLarge
                    .copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                'SKU ${product.sku} · $categoryName',
                style: AppTypography.labelMedium
                    .copyWith(color: context.colors.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(
                    label: isOut
                        ? 'OUT OF STOCK'
                        : '${product.stockQuantity} left',
                    isError: isOut,
                    isWarning: !isOut,
                  ),
                  Text(
                    'Restock +$_restockQty',
                    style: AppTypography.labelMedium.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
