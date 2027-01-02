import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/wishlist.dart';
import 'package:tubes_dppb/screens/buyer/product_detail_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/wishlist_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/utils/formatters.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';
import 'package:tubes_dppb/widgets/status_badge.dart';

/// Halaman Daftar Wishlist POV **Buyer** (`ListView.builder`) sesuai PRD FR-13 s/d FR-15:
/// menampilkan produk favorit, ubah catatan, navigasi ke detail produk, dan hapus.
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({
    super.key,
    this.wishlistService,
  });

  final WishlistService? wishlistService;

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  late final WishlistService _wishlistService;
  List<Wishlist> _items = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _wishlistService = widget.wishlistService ?? WishlistService();
    _loadWishlists();
  }

  Future<void> _loadWishlists() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _wishlistService.getWishlists();
      if (!mounted) return;
      setState(() {
        _items = items;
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
        _errorMessage = 'Gagal memuat daftar wishlist. Silakan coba lagi.';
        _isLoading = false;
      });
    }
  }

  Future<void> _editNote(Wishlist item) async {
    final newNote = await showDialog<String>(
      context: context,
      builder: (_) => _WishlistNoteDialog(initialNote: item.note),
    );
    if (newNote == null || !mounted) return;

    try {
      await _wishlistService.updateWishlistNote(item.id, note: newNote);
      if (!mounted) return;
      AppSnackbar.showSuccess(context, 'Catatan wishlist berhasil diperbarui.');
      await _loadWishlists();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == null) {
        AppSnackbar.showNetworkError(context, message: e.message);
      } else {
        AppSnackbar.showError(context, e.message);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal memperbarui catatan wishlist.');
    }
  }

  Future<void> _removeItem(Wishlist item) async {
    final title = item.product?.name ?? 'Produk #${item.productId}';
    final confirmed = await ConfirmDialog.showDelete(
      context,
      itemName: title,
    );
    if (!confirmed || !mounted) return;

    try {
      await _wishlistService.removeFromWishlist(item.id);
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        '"$title" dihapus dari Wishlist.',
      );
      await _loadWishlists();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menghapus item wishlist.');
    }
  }

  Future<void> _openDetail(Wishlist item) async {
    if (item.product == null) {
      AppSnackbar.showInfo(context, 'Detail produk belum tersedia.');
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(
          product: item.product!,
          wishlistService: _wishlistService,
        ),
      ),
    );
    if (mounted) {
      await _loadWishlists();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat wishlist...');
    }

    if (_errorMessage != null) {
      return ErrorRetryWidget(
        message: _errorMessage!,
        onRetry: _loadWishlists,
      );
    }

    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadWishlists,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Icon(
              Icons.favorite_border_rounded,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Wishlist masih kosong',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              'Simpan barang preloved favorit Anda dari katalog agar mudah ditemukan kembali.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadWishlists,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final product = item.product;
          final title = product?.name ?? 'Produk #${item.productId}';
          final imageUrl = product?.imageUrl;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _openDetail(item),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 72,
                              height: 72,
                              child: _buildThumbnail(imageUrl),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                if (product != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    Formatters.formatRupiah(product.price),
                                    style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      StatusBadge(
                                        status: product.condition,
                                        compact: true,
                                      ),
                                      StatusBadge(
                                        status: product.availability,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (item.note != null && item.note!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Catatan: ${item.note}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _editNote(item),
                            icon: const Icon(Icons.edit_note_rounded, size: 18),
                            label: const Text('Catatan'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.error,
                              side: const BorderSide(color: AppTheme.error),
                            ),
                            onPressed: () => _removeItem(item),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildThumbnail(String? url) {
    final trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) {
      return Container(
        color: const Color(0xFFEDF2F4),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: AppTheme.textSecondary,
        ),
      );
    }

    return Image.network(
      trimmed,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFFEDF2F4),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _WishlistNoteDialog extends StatefulWidget {
  const _WishlistNoteDialog({this.initialNote});

  final String? initialNote;

  @override
  State<_WishlistNoteDialog> createState() => _WishlistNoteDialogState();
}

class _WishlistNoteDialogState extends State<_WishlistNoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan Wishlist'),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Catatan / Prioritas',
          hintText: 'Contoh: Beli minggu depan kalau masih ada',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
