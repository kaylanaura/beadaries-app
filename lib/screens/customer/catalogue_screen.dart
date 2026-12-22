// File: catalogue_screen.dart
// Author: Amreen Mustaqeem Bin Aslan (103308)
// Requirement: FR-02 Product Catalogue
// Description: Displays handmade products with search, category filtering,
// pricing, availability status, and navigation to product details.


import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/admin_product_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/product_image_view.dart';
import 'product_details_screen.dart';
import '../../constants/product_images.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  String _selectedCategory = 'All';
  String? _selectedMaterial;
  String? _selectedColor;
  String? _selectedPriceRange;
  String _searchQuery = '';
  bool _availableOnly = false;

  final List<String> _priceRanges = [
    'Under RM20',
    'RM20 - RM29.99',
    'RM30 - RM39.99',
    'RM40 and above',
  ];

  int get _activeFilterCount {
    return [
      _selectedCategory != 'All',
      _selectedMaterial != null,
      _selectedColor != null,
      _selectedPriceRange != null,
      _availableOnly,
    ].where((active) => active).length;
  }

  bool get _hasActiveFilters =>
      _activeFilterCount > 0 || _searchQuery.trim().isNotEmpty;

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'All';
      _selectedMaterial = null;
      _selectedColor = null;
      _selectedPriceRange = null;
      _availableOnly = false;
      _searchQuery = '';
    });
  }

  bool _matchesPriceRange(double price) {
    switch (_selectedPriceRange) {
      case 'Under RM20':
        return price < 20;
      case 'RM20 - RM29.99':
        return price >= 20 && price < 30;
      case 'RM30 - RM39.99':
        return price >= 30 && price < 40;
      case 'RM40 and above':
        return price >= 40;
      default:
        return true;
    }
  }

  List<Product> _filteredProducts(List<Product> allProducts) {
    final query = _searchQuery.trim().toLowerCase();

    return allProducts.where((product) {
      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query);

      final matchesCategory = _selectedCategory == 'All' ||
          product.category == _selectedCategory;

      final matchesMaterial = _selectedMaterial == null ||
          product.beadMaterial == _selectedMaterial;

      final matchesColor = _selectedColor == null ||
          product.colorPalette == _selectedColor;

      final matchesPrice = _matchesPriceRange(product.priceMYR);

      final matchesAvailability = !_availableOnly ||
          product.status == ProductStatus.available;

      return matchesSearch &&
          matchesCategory &&
          matchesMaterial &&
          matchesColor &&
          matchesPrice &&
          matchesAvailability;
    }).toList();
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      width: 155,
      child: DropdownButtonFormField<String>(
       initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        items: [
          DropdownMenuItem<String>(
            value: null,
            child: Text('All $label'),
          ),
          ...options.map(
            (option) => DropdownMenuItem<String>(
              value: option,
              child: Text(
                option,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<AdminProductProvider>();
    final allProducts = productProvider.allProducts;

    final categories = allProducts
        .map((product) => product.category)
        .toSet()
        .toList()
      ..sort();

    final materials = allProducts
        .map((product) => product.beadMaterial)
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final colors = allProducts
        .map((product) => product.colorPalette)
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final products = _filteredProducts(allProducts);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        title: const Text(
          'Catalogue',
          style: TextStyle(
            color: AppColors.sage,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: productProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : productProvider.errorMessage != null
              ? Center(child: Text(productProvider.errorMessage!))
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      const Text(
                        'Find your favourite handmade pieces',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Made with love, just for you.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 18),

                      // Search
                      TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search accessories...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Filter heading and reset button
                      Row(
                        children: [
                          Text(
                            'Filters ($_activeFilterCount)',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                          const Spacer(),
                          if (_hasActiveFilters)
                            TextButton(
                              onPressed: _resetFilters,
                              child: const Text('Clear Filters'),
                            ),
                        ],
                      ),

                      // Filter dropdowns
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _buildDropdown(
                            label: 'Category',
                            value: _selectedCategory == 'All'
                                ? null
                                : _selectedCategory,
                            options: categories,
                            onChanged: (value) {
                              setState(() {
                                _selectedCategory = value ?? 'All';
                              });
                            },
                          ),
                          _buildDropdown(
                            label: 'Bead Material',
                            value: _selectedMaterial,
                            options: materials,
                            onChanged: (value) {
                              setState(() {
                                _selectedMaterial = value;
                              });
                            },
                          ),
                          _buildDropdown(
                            label: 'Colour Palette',
                            value: _selectedColor,
                            options: colors,
                            onChanged: (value) {
                              setState(() {
                                _selectedColor = value;
                              });
                            },
                          ),
                          _buildDropdown(
                            label: 'Price Range',
                            value: _selectedPriceRange,
                            options: _priceRanges,
                            onChanged: (value) {
                              setState(() {
                                _selectedPriceRange = value;
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Availability filter
                      FilterChip(
                        label: const Text('Available Only'),
                        selected: _availableOnly,
                        selectedColor: AppColors.sageLight,
                        backgroundColor: Colors.white,
                        onSelected: (selected) {
                          setState(() {
                            _availableOnly = selected;
                          });
                        },
                      ),

                      const SizedBox(height: 12),

                      Text(
                        '${products.length} products',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.muted,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Product grid / empty state
                      products.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 48),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.search_off,
                                      size: 48,
                                      color: AppColors.muted,
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No bead designs match your filters',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      onPressed: _resetFilters,
                                      child: const Text('Reset Filters'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: products.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.68,
                              ),
                              itemBuilder: (context, index) {
                                final product = products[index];

                                return _ProductCard(
                                  product: product,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailsScreen(
                                          product: product,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = product.status == ProductStatus.available;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.sageLight,
                child: ProductImageView(
                  source: product.imageUrls.isNotEmpty
                      ? product.imageUrls.first
                      : productImages[product.productId],
                  fit: BoxFit.cover,
                  placeholder: const Icon(
                    Icons.auto_awesome,
                    size: 42,
                    color: AppColors.sage,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.priceLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.sage,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isAvailable
                          ? AppColors.sageLight
                          : AppColors.creamDeep,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isAvailable
                            ? AppColors.sage
                            : AppColors.muted,
                      ),
                    ),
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