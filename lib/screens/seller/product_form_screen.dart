import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/category.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/category_service.dart';
import 'package:tubes_dppb/services/product_service.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';

/// Form Tambah (`POST`) & Ubah (`PUT`) Produk untuk POV **Seller**.
///
/// Memvalidasi atribut wajib sesuai PRD BR-12 s/d BR-15 (harga positif, stok ≥ 0,
/// kondisi `Like New`/`Good`/`Fair`, ketersediaan `Available`/`Sold`).
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({
    super.key,
    this.product,
    this.productService,
    this.categoryService,
  });

  final Product? product;
  final ProductService? productService;
  final CategoryService? categoryService;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final ProductService _productService;
  late final CategoryService _categoryService;

  late final TextEditingController _nameController;
  late final TextEditingController _categoryIdController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _descriptionController;

  List<Category> _categories = const [];
  int? _selectedCategoryId;
  late String _selectedCondition;
  late String _selectedAvailability;
  bool _isSubmitting = false;

  bool get _isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();
    _productService = widget.productService ?? ProductService();
    _categoryService = widget.categoryService ?? CategoryService();
    final existing = widget.product;

    _nameController = TextEditingController(text: existing?.name ?? '');
    _selectedCategoryId =
        existing != null && existing.categoryId > 0 ? existing.categoryId : 1;
    _categoryIdController = TextEditingController(
      text: _selectedCategoryId.toString(),
    );
    _priceController = TextEditingController(
      text: existing != null ? existing.price.toInt().toString() : '',
    );
    _stockController = TextEditingController(
      text: existing != null ? existing.stock.toString() : '1',
    );
    _imageUrlController = TextEditingController(text: existing?.imageUrl ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');

    _selectedCondition = existing?.condition ?? 'Good';
    _selectedAvailability = existing?.availability ?? 'Available';
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final items = await _categoryService.getCategories();
      if (!mounted || items.isEmpty) return;
      setState(() {
        _categories = items;
        final hasSelected =
            items.any((category) => category.id == _selectedCategoryId);
        if (!hasSelected) {
          _selectedCategoryId = items.first.id;
          _categoryIdController.text = _selectedCategoryId.toString();
        }
      });
    } catch (_) {
      // Tetap gunakan input fallback ID Kategori jika gagal memuat dari API.
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryIdController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final payload = Product(
      id: widget.product?.id ?? 0,
      idSeller: widget.product?.idSeller ?? 0,
      categoryId: int.parse(_categoryIdController.text.trim()),
      name: _nameController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      condition: _selectedCondition,
      availability: _selectedAvailability,
      description: _descriptionController.text.trim(),
      moderationStatus: widget.product?.moderationStatus ?? 'Pending',
      imageUrl: _imageUrlController.text.trim().isNotEmpty
          ? _imageUrlController.text.trim()
          : null,
    );

    try {
      if (_isEditMode) {
        await _productService.updateProduct(widget.product!.id, payload);
      } else {
        await _productService.createProduct(payload);
      }

      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        _isEditMode
            ? 'Produk berhasil diperbarui.'
            : 'Produk berhasil ditambahkan dan menunggu moderasi.',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == null) {
        AppSnackbar.showNetworkError(context, message: e.message);
      } else {
        AppSnackbar.showError(context, e.message);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(
        context,
        'Terjadi kesalahan saat menyimpan produk.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Ubah Produk' : 'Tambah Produk'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      enabled: !_isSubmitting,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nama Produk',
                        hintText: 'Contoh: Jaket Denim Preloved',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama produk wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    if (_categories.isNotEmpty)
                      DropdownButtonFormField<int>(
                        initialValue: _selectedCategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Kategori Produk',
                        ),
                        items: _categories
                            .map(
                              (category) => DropdownMenuItem<int>(
                                value: category.id,
                                child: Text(category.name),
                              ),
                            )
                            .toList(),
                        onChanged: _isSubmitting
                            ? null
                            : (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedCategoryId = value;
                                    _categoryIdController.text =
                                        value.toString();
                                  });
                                }
                              },
                        validator: (value) {
                          if (value == null || value <= 0) {
                            return 'Kategori wajib dipilih';
                          }
                          return null;
                        },
                      )
                    else
                      TextFormField(
                        controller: _categoryIdController,
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'ID Kategori',
                          hintText: 'Contoh: 1',
                        ),
                        validator: (value) {
                          final id = int.tryParse(value?.trim() ?? '');
                          if (id == null || id <= 0) {
                            return 'ID kategori harus berupa angka positif';
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            enabled: !_isSubmitting,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Harga (Rp)',
                              hintText: '75000',
                            ),
                            validator: (value) {
                              final price = double.tryParse(value?.trim() ?? '');
                              if (price == null || price <= 0) {
                                return 'Harga harus > 0';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _stockController,
                            enabled: !_isSubmitting,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Stok',
                              hintText: '1',
                            ),
                            validator: (value) {
                              final stock = int.tryParse(value?.trim() ?? '');
                              if (stock == null || stock < 0) {
                                return 'Stok minimal 0';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCondition,
                      decoration: const InputDecoration(
                        labelText: 'Kondisi Barang',
                      ),
                      items: Product.allowedConditions
                          .map(
                            (cond) => DropdownMenuItem(
                              value: cond,
                              child: Text(cond),
                            ),
                          )
                          .toList(),
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _selectedCondition = value);
                              }
                            },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedAvailability,
                      decoration: const InputDecoration(
                        labelText: 'Ketersediaan',
                      ),
                      items: Product.allowedAvailabilities
                          .map(
                            (avail) => DropdownMenuItem(
                              value: avail,
                              child: Text(avail),
                            ),
                          )
                          .toList(),
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _selectedAvailability = value);
                              }
                            },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _imageUrlController,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'URL Foto Utama (opsional)',
                        hintText: 'https://...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      enabled: !_isSubmitting,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Produk',
                        hintText: 'Jelaskan kondisi, ukuran, atau minus barang...',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Deskripsi produk wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isEditMode ? 'Simpan Perubahan' : 'Publikasikan Produk'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
