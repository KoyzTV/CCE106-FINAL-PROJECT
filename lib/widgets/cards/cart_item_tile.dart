import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../models/cart_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/helpers.dart';

class CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final CartProvider cart;

  /// Slightly larger touch targets on the mobile panel.
  final bool compact;

  const CartItemTile({
    super.key,
    required this.item,
    required this.cart,
    this.compact = true,
  });

  double get _thumbSize => compact ? 44 : 50;
  double get _stepperIconSize => compact ? 20 : 22;

  void _increase(BuildContext context) {
    if (item.quantity < item.product.stockQuantity) {
      cart.addItem(item.product);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Maximum stock reached.'),
          duration: const Duration(seconds: 1),
          backgroundColor: context.colors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildThumbnail(context),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.product.name,
                style: AppTypography.bodyMedium
                    .copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${Helpers.formatCurrency(item.product.price)} each',
                style: AppTypography.labelMedium
                    .copyWith(color: context.colors.outline),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _buildStepper(context),
        const SizedBox(width: 4),
        IconButton(
          icon: Icon(Icons.close, size: 18, color: context.colors.error),
          onPressed: () => cart.removeItem(item.product.id),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: 'Remove from cart',
        ),
      ],
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    final placeholder = Container(
      width: _thumbSize,
      height: _thumbSize,
      color: context.colors.surfaceContainerLow,
      child: Icon(Icons.image_outlined, size: _thumbSize * 0.45),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: item.product.imageUrl.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: item.product.imageUrl,
              width: _thumbSize,
              height: _thumbSize,
              fit: BoxFit.cover,
              placeholder: (_, __) => placeholder,
              errorWidget: (_, __, ___) => placeholder,
            ),
    );
  }

  Widget _buildStepper(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.remove_circle_outline,
              size: _stepperIconSize, color: context.colors.outline),
          onPressed: () => cart.decreaseQuantity(item.product.id),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: 'Decrease quantity',
        ),
        SizedBox(
          width: 28,
          child: Text(
            '${item.quantity}',
            textAlign: TextAlign.center,
            style:
                AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          icon: Icon(Icons.add_circle_outline,
              size: _stepperIconSize, color: context.colors.primary),
          onPressed: () => _increase(context),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: 'Increase quantity',
        ),
      ],
    );
  }
}
