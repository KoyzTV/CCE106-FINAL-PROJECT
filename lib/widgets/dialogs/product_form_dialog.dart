import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../services/cloudinary_service.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../utils/responsive.dart';

class ProductFormDialog extends StatefulWidget {
  final ProductModel? product;

  const ProductFormDialog({super.key, this.product});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _priceController;
  late TextEditingController _costPriceController;
  late TextEditingController _stockController;
  late TextEditingController _thresholdController;
  late TextEditingController _descController;

  String _selectedCategoryId = '';
  String _imageUrl = '';
  bool _isUploading = false;
  final CloudinaryService _cloudinaryService = CloudinaryService();

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _priceController = TextEditingController(text: p?.price.toString() ?? '');
    _costPriceController =
        TextEditingController(text: p?.costPrice.toString() ?? '');
    _stockController =
        TextEditingController(text: p?.stockQuantity.toString() ?? '');
    _thresholdController =
        TextEditingController(text: p?.lowStockThreshold.toString() ?? '5');
    _descController = TextEditingController(text: p?.description ?? '');
    _imageUrl = p?.imageUrl ?? '';
    _selectedCategoryId = p?.categoryId ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _thresholdController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    setState(() => _isUploading = true);
    final url = await _cloudinaryService.pickAndUploadImage(
        source: ImageSource.gallery);
    if (url != null) {
      setState(() => _imageUrl = url);
    }
    setState(() => _isUploading = false);
  }

  void _generateSku() {
    final rand = DateTime.now().millisecondsSinceEpoch.toString().substring(5);
    setState(() {
      _skuController.text = 'SKU-$rand';
    });
  }

  void _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);

    final name = _nameController.text.trim();
    final sku = _skuController.text.trim();
    final price = double.tryParse(_priceController.text) ?? 0.0;
    final costPrice = double.tryParse(_costPriceController.text) ?? 0.0;
    final stock = int.tryParse(_stockController.text) ?? 0;
    final threshold = int.tryParse(_thresholdController.text) ?? 5;
    final desc = _descController.text.trim();

    if (widget.product == null) {
      await productProvider.addProduct(
        name: name,
        sku: sku,
        imageUrl: _imageUrl,
        categoryId: _selectedCategoryId,
        description: desc,
        price: price,
        costPrice: costPrice,
        stockQuantity: stock,
        lowStockThreshold: threshold,
      );
    } else {
      final updated = widget.product!.copyWith(
        name: name,
        sku: sku,
        imageUrl: _imageUrl,
        categoryId: _selectedCategoryId,
        description: desc,
        price: price,
        costPrice: costPrice,
        stockQuantity: stock,
        lowStockThreshold: threshold,
      );
      await productProvider.updateProduct(updated);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<CategoryProvider>(context).categories;

    return AlertDialog(
      title: Text(
        widget.product == null ? 'Add New Product' : 'Edit Product',
        style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 480),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image picker zone
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: context.colors.outlineVariant),
                      ),
                      child: _isUploading
                          ? const Center(child: CircularProgressIndicator())
                          : _imageUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.network(_imageUrl,
                                          fit: BoxFit.cover),
                                      Positioned(
                                        right: 8,
                                        bottom: 8,
                                        // Scrim badge over the product photo:
                                        // stays black/white in both themes.
                                        child: CircleAvatar(
                                          backgroundColor:
                                              Colors.black.withOpacity(0.6),
                                          radius: 16,
                                          child: const Icon(Icons.edit,
                                              size: 14, color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo_outlined,
                                        color: context.colors.outline,
                                        size: 28),
                                    const SizedBox(height: 8),
                                    const Text('Upload Photo',
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Name field
                TextFormField(
                  controller: _nameController,
                  style: AppTypography.bodyLarge
                      .copyWith(color: context.colors.onSurface),
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    hintText: 'Enter name',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // SKU field with generate button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _skuController,
                        style: AppTypography.bodyLarge
                            .copyWith(color: context.colors.onSurface),
                        decoration: const InputDecoration(
                          labelText: 'SKU Code',
                          hintText: 'Enter SKU',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Tooltip(
                        message: 'Auto-Generate SKU',
                        child: OutlinedButton(
                          onPressed: _generateSku,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 56),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Icon(Icons.autorenew,
                              color: context.colors.primary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Category selector
                DropdownButtonFormField<String>(
                  value:
                      _selectedCategoryId.isEmpty ? null : _selectedCategoryId,
                  hint: const Text('Select Category'),
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat.id,
                      child: Text(cat.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedCategoryId = val);
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Category',
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // Price and Cost Price fields
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: AppTypography.bodyLarge
                            .copyWith(color: context.colors.onSurface),
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          prefixText: '₱ ',
                          hintText: '0.00',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          final val = double.tryParse(v);
                          if (val == null || val <= 0) return 'Must be > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _costPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        style: AppTypography.bodyLarge
                            .copyWith(color: context.colors.onSurface),
                        decoration: const InputDecoration(
                          labelText: 'Cost Price',
                          prefixText: '₱ ',
                          hintText: '0.00',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          final val = double.tryParse(v);
                          if (val == null || val <= 0) return 'Must be > 0';
                          final price =
                              double.tryParse(_priceController.text) ?? 0.0;
                          if (val > price) return 'Cost > Price';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stock quantity and Low stock threshold fields
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        style: AppTypography.bodyLarge
                            .copyWith(color: context.colors.onSurface),
                        decoration: const InputDecoration(
                          labelText: 'Stock Qty',
                          hintText: '0',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          final val = int.tryParse(v);
                          if (val == null || val < 0) return 'Must be >= 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _thresholdController,
                        keyboardType: TextInputType.number,
                        style: AppTypography.bodyLarge
                            .copyWith(color: context.colors.onSurface),
                        decoration: const InputDecoration(
                          labelText: 'Stock Alert Threshold',
                          hintText: '5',
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          final val = int.tryParse(v);
                          if (val == null || val < 0) return 'Must be >= 0';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Description field
                TextFormField(
                  controller: _descController,
                  maxLines: 2,
                  style: AppTypography.bodyLarge
                      .copyWith(color: context.colors.onSurface),
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Enter product description...',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child:
              Text('Cancel', style: TextStyle(color: context.colors.outline)),
        ),
        ElevatedButton(
          onPressed: _saveForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: context.colors.primary,
            foregroundColor: context.colors.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            minimumSize: Size.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child:
              const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
