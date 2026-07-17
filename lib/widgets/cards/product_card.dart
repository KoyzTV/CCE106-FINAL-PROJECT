import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/product_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/helpers.dart';
import '../../theme/app_shadows.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;
  final bool hideAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddTap,
    this.hideAddToCart = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: context.colors.outlineVariant.withOpacity(0.15),
            width: 0.5,
          ),
          boxShadow: AppShadows.softOf(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 100,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  product.imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrl,
                          fit: BoxFit.contain, // Makikita ang buong image
                          placeholder: (context, url) => Container(
                            color: context.colors.surfaceContainerLow,
                            child: const Center(
                              child:
                                  CircularProgressIndicator(strokeWidth: 1.5),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: context.colors.surfaceContainerLow,
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: context.colors.outlineVariant,
                              size: 30,
                            ),
                          ),
                        )
                      : Container(
                          color: context.colors.surfaceContainerLow,
                          child: Icon(
                            Icons.image_outlined,
                            color: context.colors.outlineVariant,
                            size: 30,
                          ),
                        ),
                  // SKU Badge
                  Positioned(
                    top: 4, // Reduced from 8
                    left: 4, // Reduced from 8
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4, // Reduced from 6
                        vertical: 2, // Reduced from 3
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLowest
                            .withOpacity(0.9),
                        borderRadius:
                            BorderRadius.circular(3), // Reduced from 4
                      ),
                      child: Text(
                        product.sku,
                        style: AppTypography.labelMedium.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 8, // Reduced from 9
                        ),
                      ),
                    ),
                  ),
                  // Low Stock Badge
                  if (product.isLowStock)
                    Positioned(
                      top: 4, // Reduced from 8
                      right: 4, // Reduced from 8
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4, // Reduced from 6
                          vertical: 2, // Reduced from 3
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.error,
                          borderRadius:
                              BorderRadius.circular(3), // Reduced from 4
                          boxShadow: [
                            BoxShadow(
                              color: context.colors.onSurface.withOpacity(0.18),
                              blurRadius: 3, // Reduced from 4
                            )
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.warning,
                              color: context.colors.onError,
                              size: 6, // Reduced from 8
                            ),
                            const SizedBox(width: 1), // Reduced from 2
                            Text(
                              'Low',
                              style: AppTypography.labelMedium.copyWith(
                                color: context.colors.onError,
                                fontWeight: FontWeight.bold,
                                fontSize: 6, // Reduced from 8
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Info panel - MAS MAIIKLING PADDING
            Padding(
              padding: const EdgeInsets.all(6.0), // Reduced from 8
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name,
                    style: AppTypography.titleLarge.copyWith(
                      fontSize: 10, // Reduced from 12
                      fontWeight: FontWeight.w600,
                      height: 1.0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1), // Reduced from 2

                  // Price
                  Text(
                    Helpers.formatCurrency(product.price),
                    style: AppTypography.headlineSmall.copyWith(
                      color: context.colors.primary,
                      fontSize: 11, // Reduced from 13
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 1), // Reduced from 2

                  // Stock and Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 8, // Reduced from 10
                              color: product.isLowStock
                                  ? context.colors.error
                                  : context.colors.outline,
                            ),
                            const SizedBox(width: 1), // Reduced from 2
                            Text(
                              '${product.stockQuantity}',
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 8, // Reduced from 9
                                color: product.isLowStock
                                    ? context.colors.error
                                    : context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!hideAddToCart &&
                          onAddTap != null &&
                          product.stockQuantity > 0)
                        GestureDetector(
                          onTap: onAddTap,
                          child: Container(
                            width: 18, // Reduced from 24
                            height: 18, // Reduced from 24
                            decoration: BoxDecoration(
                              color: context.colors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add,
                              color: context.colors.onPrimary,
                              size: 10, // Reduced from 14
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
      ),
    );
  }
}
