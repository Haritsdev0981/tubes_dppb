import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/services/product_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/utils/formatters.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/status_badge.dart';

/// Halaman Detail Produk POV **Buyer** yang menerima objek [Product] dari katalog,
/// menampilkan foto, harga, kondisi, stok, deskripsi, info Seller, tombol Wishlist,
/// tombol Checkout, dan bagian ulasan produk.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    this.productService,
    this.onAddToWishlist,
    this.onCheckout,
  });

  final Product product;
  final ProductService? productService;
  final ValueChanged<Product>? onAddToWishlist;
  final ValueChanged<Product>? onCheckout;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product _product;
  bool _isWishlisted = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  Future<void> _refreshDetail() async {
    if (widget.productService == null || _product.id <= 0) return;
    setState(() => _isRefreshing = true);
    try {
      final latest = await widget.productService!.getProductDetail(_product.id);
      if (!mounted) return;
      setState(() => _product = latest);
    } catch (_) {
      // Tetap gunakan data produk yang sudah diterima dari halaman katalog.
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  void _handleWishlistTap() {
    if (widget.onAddToWishlist != null) {
      widget.onAddToWishlist!(_product);
      return;
    }
    setState(() => _isWishlisted = !_isWishlisted);
    AppSnackbar.showSuccess(
      context,
      _isWishlisted
          ? '"${_product.name}" ditambahkan ke Wishlist.'
          : '"${_product.name}" dihapus dari Wishlist.',
    );
  }

  void _handleCheckoutTap() {
    if (!_product.isAvailable) {
      AppSnackbar.showError(context, 'Produk tidak tersedia atau stok habis.');
      return;
    }
    if (widget.onCheckout != null) {
      widget.onCheckout!(_product);
      return;
    }
    AppSnackbar.showInfo(
      context,
      'Menuju Checkout untuk "${_product.name}" (terhubung pada Issue #14).',
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            tooltip: _isWishlisted ? 'Hapus dari Wishlist' : 'Tambah ke Wishlist',
            onPressed: _handleWishlistTap,
            icon: Icon(
              _isWishlisted
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDetail,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isRefreshing) const LinearProgressIndicator(),
              Hero(
                tag: 'product-image-${_product.id}',
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: _buildHeroImage(_product.imageUrl),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.formatRupiah(_product.price),
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _product.name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge(status: _product.condition),
                        StatusBadge(status: _product.availability),
                        if (_product.categoryName != null &&
                            _product.categoryName!.isNotEmpty)
                          Chip(
                            label: Text(_product.categoryName!),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Stok tersedia: ${_product.stock}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Divider(height: 28),
                    Text(
                      'Deskripsi Produk',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _product.description.isNotEmpty
                          ? _product.description
                          : 'Belum ada deskripsi tambahan untuk produk ini.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textPrimary,
                        height: 1.5,
                      ),
                    ),
                    const Divider(height: 28),
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.primary,
                          child: Icon(Icons.store_rounded, color: Colors.white),
                        ),
                        title: Text(
                          _product.sellerName?.isNotEmpty == true
                              ? _product.sellerName!
                              : 'Seller #${_product.idSeller}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Penjual Mahasiswa Telkom University'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Ulasan Pembeli',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              Icons.rate_review_outlined,
                              color: AppTheme.textSecondary,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Daftar rating & ulasan produk akan ditampilkan di sini (terintegrasi pada Issue #12).',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(top: BorderSide(color: Color(0xFFE0E6E8))),
          ),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: _handleWishlistTap,
                icon: Icon(
                  _isWishlisted
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
                label: const Text('Wishlist'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _product.isAvailable ? _handleCheckoutTap : null,
                  icon: const Icon(Icons.shopping_cart_checkout_rounded),
                  label: Text(
                    _product.isAvailable ? 'Checkout Sekarang' : 'Stok Habis',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImage(String? imageUrl) {
    final url = imageUrl?.trim() ?? '';
    if (url.isEmpty) {
      return _imageFallback();
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: const Color(0xFFEDF2F4),
          alignment: Alignment.center,
          child: const CircularProgressIndicator(),
        );
      },
      errorBuilder: (context, error, stackTrace) => _imageFallback(),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFEDF2F4),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 56,
        color: AppTheme.textSecondary,
      ),
    );
  }
}
