import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/category.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/screens/buyer/product_detail_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/category_service.dart';
import 'package:tubes_dppb/services/product_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';
import 'package:tubes_dppb/widgets/product_card.dart';

/// Halaman Katalog Produk POV **Buyer** dengan `GridView.builder` (min. 20 item API),
/// pencarian, filter kondisi/kategori/harga, pengurutan, dan Pull-to-Refresh.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    this.productService,
    this.categoryService,
  });

  final ProductService? productService;
  final CategoryService? categoryService;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final ProductService _productService;
  late final CategoryService _categoryService;
  final TextEditingController _searchController = TextEditingController();

  List<Product> _products = const [];
  List<Category> _categories = const [];
  bool _isLoading = true;
  String? _errorMessage;

  String? _selectedCondition;
  int? _selectedCategoryId;
  double? _minPrice;
  double? _maxPrice;
  String _selectedSort = 'newest';

  static const Map<String, String> _sortOptions = {
    'newest': 'Terbaru',
    'price_asc': 'Harga Terendah',
    'price_desc': 'Harga Tertinggi',
  };

  @override
  void initState() {
    super.initState();
    _productService = widget.productService ?? ProductService();
    _categoryService = widget.categoryService ?? CategoryService();
    _loadCategories();
    _loadProducts();
  }

  Future<void> _loadCategories() async {
    try {
      final items = await _categoryService.getCategories();
      if (!mounted) return;
      setState(() => _categories = items);
    } catch (_) {
      // Tetap tampilkan katalog meskipun daftar kategori gagal dimuat.
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _productService.getCatalogProducts(
        search: _searchController.text,
        categoryId: _selectedCategoryId,
        condition: _selectedCondition,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        sort: _selectedSort,
        limit: 20,
      );

      if (!mounted) return;
      setState(() {
        _products = _applyLocalSort(items);
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat katalog produk. Silakan coba lagi.';
        _isLoading = false;
      });
    }
  }

  List<Product> _applyLocalSort(List<Product> items) {
    final copy = List<Product>.from(items);
    switch (_selectedSort) {
      case 'price_asc':
        copy.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        copy.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
      default:
        break;
    }
    return copy;
  }

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<_CatalogFilterResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _CatalogFilterSheet(
        initialCondition: _selectedCondition,
        initialCategoryId: _selectedCategoryId,
        initialMinPrice: _minPrice,
        initialMaxPrice: _maxPrice,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _selectedCondition = result.condition;
        _selectedCategoryId = result.categoryId;
        _minPrice = result.minPrice;
        _maxPrice = result.maxPrice;
      });
      await _loadProducts();
    }
  }

  void _openDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(
          product: product,
          productService: _productService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilter = _selectedCondition != null ||
        _selectedCategoryId != null ||
        _minPrice != null ||
        _maxPrice != null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _loadProducts(),
                  decoration: InputDecoration(
                    hintText: 'Cari barang preloved...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              _searchController.clear();
                              _loadProducts();
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Filter katalog',
                onPressed: _openFilterSheet,
                icon: Badge(
                  isLabelVisible: hasActiveFilter,
                  child: const Icon(Icons.tune_rounded),
                ),
              ),
            ],
          ),
        ),
        if (_categories.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                ChoiceChip(
                  label: const Text('Semua Kategori'),
                  selected: _selectedCategoryId == null,
                  selectedColor: AppTheme.primary.withValues(alpha: 0.16),
                  onSelected: (_) {
                    setState(() => _selectedCategoryId = null);
                    _loadProducts();
                  },
                ),
                const SizedBox(width: 8),
                for (final category in _categories) ...[
                  ChoiceChip(
                    label: Text(category.name),
                    selected: _selectedCategoryId == category.id,
                    selectedColor: AppTheme.primary.withValues(alpha: 0.16),
                    onSelected: (_) {
                      setState(() => _selectedCategoryId = category.id);
                      _loadProducts();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _buildConditionChip('Semua', null),
              const SizedBox(width: 8),
              for (final cond in Product.allowedConditions) ...[
                _buildConditionChip(cond, cond),
                const SizedBox(width: 8),
              ],
              PopupMenuButton<String>(
                initialValue: _selectedSort,
                tooltip: 'Urutkan',
                onSelected: (value) {
                  setState(() => _selectedSort = value);
                  _loadProducts();
                },
                itemBuilder: (context) => _sortOptions.entries
                    .map(
                      (entry) => PopupMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                child: Chip(
                  avatar: const Icon(Icons.sort_rounded, size: 18),
                  label: Text(_sortOptions[_selectedSort] ?? 'Urutkan'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildConditionChip(String label, String? conditionValue) {
    final selected = _selectedCondition == conditionValue;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primary.withValues(alpha: 0.16),
      onSelected: (_) {
        setState(() => _selectedCondition = conditionValue);
        _loadProducts();
      },
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat katalog produk...');
    }

    if (_errorMessage != null) {
      return ErrorRetryWidget(
        message: _errorMessage!,
        onRetry: _loadProducts,
      );
    }

    if (_products.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadProducts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada produk yang cocok',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              'Coba ubah kata kunci pencarian atau tarik ke bawah untuk memuat ulang.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 600
                ? 3
                : 2;

        return RefreshIndicator(
          onRefresh: _loadProducts,
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 268,
            ),
            itemCount: _products.length,
            itemBuilder: (context, index) {
              final product = _products[index];
              return ProductCard(
                title: product.name,
                price: product.price,
                condition: product.condition,
                imageUrl: product.imageUrl,
                status: product.availability,
                onTap: () => _openDetail(product),
              );
            },
          ),
        );
      },
    );
  }
}

class _CatalogFilterResult {
  const _CatalogFilterResult({
    this.condition,
    this.categoryId,
    this.minPrice,
    this.maxPrice,
  });

  final String? condition;
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
}

class _CatalogFilterSheet extends StatefulWidget {
  const _CatalogFilterSheet({
    this.initialCondition,
    this.initialCategoryId,
    this.initialMinPrice,
    this.initialMaxPrice,
  });

  final String? initialCondition;
  final int? initialCategoryId;
  final double? initialMinPrice;
  final double? initialMaxPrice;

  @override
  State<_CatalogFilterSheet> createState() => _CatalogFilterSheetState();
}

class _CatalogFilterSheetState extends State<_CatalogFilterSheet> {
  late final TextEditingController _categoryController;
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  String? _condition;

  @override
  void initState() {
    super.initState();
    _condition = widget.initialCondition;
    _categoryController = TextEditingController(
      text: widget.initialCategoryId?.toString() ?? '',
    );
    _minPriceController = TextEditingController(
      text: widget.initialMinPrice?.toInt().toString() ?? '',
    );
    _maxPriceController = TextEditingController(
      text: widget.initialMaxPrice?.toInt().toString() ?? '',
    );
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Filter Katalog',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: _condition,
              decoration: const InputDecoration(
                labelText: 'Kondisi Barang',
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('Semua Kondisi')),
                DropdownMenuItem(value: 'Like New', child: Text('Like New')),
                DropdownMenuItem(value: 'Good', child: Text('Good')),
                DropdownMenuItem(value: 'Fair', child: Text('Fair')),
              ],
              onChanged: (value) => setState(() => _condition = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _categoryController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'ID Kategori (opsional)',
                hintText: 'Contoh: 1',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Min (Rp)',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxPriceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Maks (Rp)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _categoryController.clear();
                      _minPriceController.clear();
                      _maxPriceController.clear();
                      setState(() => _condition = null);
                    },
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(
                        _CatalogFilterResult(
                          condition: _condition,
                          categoryId:
                              int.tryParse(_categoryController.text.trim()),
                          minPrice:
                              double.tryParse(_minPriceController.text.trim()),
                          maxPrice:
                              double.tryParse(_maxPriceController.text.trim()),
                        ),
                      );
                    },
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
