// lib/pages/products.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../models/product_model.dart';
import '../../theme/app_color_scheme.dart';
import '../../theme/app_typography.dart';
import '../../widgets/cards/product_card.dart';
import '../../widgets/dialogs/product_form_dialog.dart';
import '../../widgets/dialogs/category_form_dialog.dart';
import '../../utils/responsive.dart';
import '../../widgets/common/search_bar_widget.dart';
import '../../widgets/common/pagination_controls.dart';

class ProductsScreen extends StatefulWidget {
  final bool hideAddToCart;

  const ProductsScreen({
    super.key,
    this.hideAddToCart = false,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _searchController = TextEditingController();
  String _sortBy = 'name_asc';
  int _currentPage = 1;
  static const int _pageSize = 6;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      Provider.of<ProductProvider>(context, listen: false)
          .setSearchQuery(_searchController.text);
      setState(() {
        _currentPage = 1;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showProductForm(BuildContext context, [product]) {
    showDialog(
      context: context,
      builder: (context) => ProductFormDialog(product: product),
    );
  }

  void _showCategoryForm(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CategoryFormDialog(),
    );
  }

  void _addToCart(BuildContext context, ProductModel product) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${product.name} to cart'),
        backgroundColor: context.colors.primary,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final user = Provider.of<AuthProvider>(context).currentUserModel;

    final isAdminOrManager =
        user?.role == UserRole.admin || user?.role == UserRole.manager;

    final products = List<ProductModel>.from(productProvider.filteredProducts);
    if (_sortBy == 'name_asc') {
      products
          .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else if (_sortBy == 'name_desc') {
      products
          .sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
    } else if (_sortBy == 'price_asc') {
      products.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'price_desc') {
      products.sort((a, b) => b.price.compareTo(a.price));
    } else if (_sortBy == 'stock_asc') {
      products.sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
    } else if (_sortBy == 'stock_desc') {
      products.sort((a, b) => b.stockQuantity.compareTo(a.stockQuantity));
    }

    final totalProducts = products.length;
    final totalPages = (totalProducts / _pageSize).ceil();

    if (_currentPage > totalPages && totalPages > 0) {
      _currentPage = totalPages;
    }

    final startIndex = (_currentPage - 1) * _pageSize;
    final endIndex = (startIndex + _pageSize) > totalProducts
        ? totalProducts
        : startIndex + _pageSize;
    final paginatedProducts = products.isEmpty
        ? <ProductModel>[]
        : products.sublist(startIndex, endIndex);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final isPhone = Responsive.isMobileWidth(width);
        final contentPadding = EdgeInsets.symmetric(
          horizontal: isPhone ? 8 : 20,
          vertical: isPhone ? 8 : 16,
        );
        final crossAxisCount = 2;
        final childAspectRatio = isPhone ? 0.85 : 0.90;
        final bottomInset = isAdminOrManager ? 88.0 : 24.0;

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: contentPadding.copyWith(
                bottom: contentPadding.vertical / 2 + bottomInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(
                    context: context,
                    isAdminOrManager: isAdminOrManager,
                    isPhone: isPhone,
                  ),
                  const SizedBox(height: 12),
                  _buildFiltersSection(
                    productProvider: productProvider,
                    categoryProvider: categoryProvider,
                    isPhone: isPhone,
                  ),
                  const SizedBox(height: 12),
                  _buildStatsSection(
                    productProvider: productProvider,
                    totalProducts: totalProducts,
                    isPhone: isPhone,
                  ),
                  const SizedBox(height: 16),
                  if (productProvider.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (paginatedProducts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: Text('No products match criteria.')),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: isPhone ? 8 : 12,
                        mainAxisSpacing: isPhone ? 8 : 12,
                        childAspectRatio: childAspectRatio,
                      ),
                      itemCount: paginatedProducts.length,
                      itemBuilder: (context, index) {
                        final p = paginatedProducts[index];
                        return ProductCard(
                          product: p,
                          onTap: isAdminOrManager
                              ? () => _showProductForm(context, p)
                              : null,
                          hideAddToCart: widget.hideAddToCart,
                          onAddTap: widget.hideAddToCart
                              ? null
                              : () => _addToCart(context, p),
                        );
                      },
                    ),
                  if (!productProvider.isLoading &&
                      paginatedProducts.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    PaginationControls(
                      currentPage: _currentPage,
                      totalPages: totalPages,
                      onPageChanged: (page) {
                        setState(() => _currentPage = page);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          floatingActionButton: isAdminOrManager
              ? (isPhone
                  ? FloatingActionButton(
                      onPressed: () => _showProductForm(context),
                      child: const Icon(Icons.add),
                    )
                  : FloatingActionButton.extended(
                      onPressed: () => _showProductForm(context),
                      icon: const Icon(Icons.add),
                      label: const Text('New Product'),
                    ))
              : null,
        );
      },
    );
  }

  Widget _buildHeaderSection({
    required BuildContext context,
    required bool isAdminOrManager,
    required bool isPhone,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Products Catalog',
          style: AppTypography.displayLarge.copyWith(
            fontSize: isPhone ? 20 : 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (isAdminOrManager) ...[
          const SizedBox(height: 10),
          if (isPhone)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _showCategoryForm(context),
                icon: const Icon(Icons.library_add_outlined, size: 18),
                label: const Text('New Category'),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showProductForm(context),
                  icon: Icon(Icons.add, color: context.colors.onPrimary),
                  label: Text(
                    'New Product',
                    style: TextStyle(color: context.colors.onPrimary),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primary,
                    minimumSize: const Size(140, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => _showCategoryForm(context),
                  icon: const Icon(Icons.library_add_outlined),
                  tooltip: 'New Category',
                ),
              ],
            ),
        ],
      ],
    );
  }

  Widget _buildFiltersSection({
    required ProductProvider productProvider,
    required CategoryProvider categoryProvider,
    required bool isPhone,
  }) {
    return Column(
      children: [
        SearchBarWidget(
          controller: _searchController,
          hintText: 'Search products, SKUs...',
          onChanged: (val) {},
        ),
        const SizedBox(height: 10),
        if (isPhone)
          Column(
            children: [
              _buildCategoryDropdown(productProvider, categoryProvider),
              const SizedBox(height: 10),
              _buildSortingDropdown(),
            ],
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 280,
                child:
                    _buildCategoryDropdown(productProvider, categoryProvider),
              ),
              SizedBox(
                width: 260,
                child: _buildSortingDropdown(),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildStatsSection({
    required ProductProvider productProvider,
    required int totalProducts,
    required bool isPhone,
  }) {
    final totalStat = _buildMiniStat(
      title: 'Total Filtered Items',
      value: totalProducts.toString(),
      icon: Icons.inventory_2_outlined,
    );
    final lowStockStat = _buildMiniStat(
      title: 'Low Stock Alerts',
      value: productProvider.lowStockProducts.length.toString(),
      icon: Icons.warning_amber_rounded,
      isWarning: productProvider.lowStockProducts.isNotEmpty,
    );

    if (isPhone) {
      return Row(
        children: [
          Expanded(child: totalStat),
          const SizedBox(width: 10),
          Expanded(child: lowStockStat),
        ],
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        SizedBox(width: 260, child: totalStat),
        SizedBox(width: 260, child: lowStockStat),
      ],
    );
  }

  Widget _buildCategoryDropdown(
    ProductProvider productProvider,
    CategoryProvider categoryProvider,
  ) {
    return DropdownButtonFormField<String>(
      value: productProvider.selectedCategoryId.isEmpty
          ? ''
          : productProvider.selectedCategoryId,
      decoration: const InputDecoration(
        labelText: 'Category Filter',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        const DropdownMenuItem(value: '', child: Text('All Categories')),
        ...categoryProvider.categories.map((cat) {
          return DropdownMenuItem(value: cat.id, child: Text(cat.name));
        }),
      ],
      onChanged: (val) {
        productProvider.selectCategory(val ?? '');
        setState(() => _currentPage = 1);
      },
    );
  }

  Widget _buildSortingDropdown() {
    return DropdownButtonFormField<String>(
      value: _sortBy,
      decoration: const InputDecoration(
        labelText: 'Sort By',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: const [
        DropdownMenuItem(value: 'name_asc', child: Text('Name (A-Z)')),
        DropdownMenuItem(value: 'name_desc', child: Text('Name (Z-A)')),
        DropdownMenuItem(
            value: 'price_asc', child: Text('Price (Low to High)')),
        DropdownMenuItem(
            value: 'price_desc', child: Text('Price (High to Low)')),
        DropdownMenuItem(
            value: 'stock_asc', child: Text('Stock (Low to High)')),
        DropdownMenuItem(
            value: 'stock_desc', child: Text('Stock (High to Low)')),
      ],
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _sortBy = val;
            _currentPage = 1;
          });
        }
      },
    );
  }

  Widget _buildMiniStat({
    required String title,
    required String value,
    required IconData icon,
    bool isWarning = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWarning
            ? context.colors.errorContainer.withOpacity(0.2)
            : context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWarning
              ? context.colors.error.withOpacity(0.3)
              : context.colors.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(icon,
              color: isWarning ? context.colors.error : context.colors.outline,
              size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    fontSize: 10,
                    color: context.colors.outline,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isWarning
                        ? context.colors.error
                        : context.colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
