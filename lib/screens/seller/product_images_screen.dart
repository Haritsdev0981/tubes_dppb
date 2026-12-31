import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/models/product_image.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/product_image_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';
import 'package:tubes_dppb/widgets/status_badge.dart';

/// Halaman Kelola Galeri Foto Produk POV **Seller** (`GET`, `POST`, `PATCH`, `DELETE`).
class ProductImagesScreen extends StatefulWidget {
  const ProductImagesScreen({
    super.key,
    required this.product,
    this.productImageService,
  });

  final Product product;
  final ProductImageService? productImageService;

  @override
  State<ProductImagesScreen> createState() => _ProductImagesScreenState();
}

class _ProductImagesScreenState extends State<ProductImagesScreen> {
  late final ProductImageService _service;
  List<ProductImage> _images = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.productImageService ?? ProductImageService();
    _loadImages();
  }

  Future<void> _loadImages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _service.getProductImages(widget.product.id);
      if (!mounted) return;
      setState(() {
        _images = items;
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
        _errorMessage = 'Gagal memuat galeri foto produk.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openFormDialog({ProductImage? image}) async {
    final result = await showDialog<_ProductImageFormResult>(
      context: context,
      builder: (_) => _ProductImageFormDialog(
        image: image,
        defaultSortOrder: image?.sortOrder ?? (_images.length + 1),
      ),
    );

    if (result == null || !mounted) return;

    try {
      if (image == null) {
        await _service.createProductImage(
          productId: widget.product.id,
          imageUrl: result.imageUrl,
          isPrimary: result.isPrimary,
          sortOrder: result.sortOrder,
        );
        if (!mounted) return;
        AppSnackbar.showSuccess(context, 'Foto produk berhasil ditambahkan.');
      } else {
        await _service.updateProductImage(
          image.id,
          imageUrl: result.imageUrl,
          isPrimary: result.isPrimary,
          sortOrder: result.sortOrder,
        );
        if (!mounted) return;
        AppSnackbar.showSuccess(context, 'Foto produk berhasil diperbarui.');
      }
      await _loadImages();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == null) {
        AppSnackbar.showNetworkError(context, message: e.message);
      } else {
        AppSnackbar.showError(context, e.message);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menyimpan foto produk.');
    }
  }

  Future<void> _setPrimary(ProductImage image) async {
    try {
      await _service.updateProductImage(image.id, isPrimary: true);
      if (!mounted) return;
      AppSnackbar.showSuccess(context, 'Foto utama produk berhasil diperbarui.');
      await _loadImages();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal mengubah foto utama.');
    }
  }

  Future<void> _deleteImage(ProductImage image) async {
    final confirmed = await ConfirmDialog.showDelete(
      context,
      itemName: 'Foto #${image.id}',
    );
    if (!confirmed || !mounted) return;

    try {
      await _service.deleteProductImage(image.id);
      if (!mounted) return;
      AppSnackbar.showSuccess(context, 'Foto produk berhasil dihapus.');
      await _loadImages();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menghapus foto produk.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Galeri Foto • ${widget.product.name}'),
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFormDialog(),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Tambah Foto'),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat galeri foto produk...');
    }

    if (_errorMessage != null) {
      return ErrorRetryWidget(
        message: _errorMessage!,
        onRetry: _loadImages,
      );
    }

    if (_images.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadImages,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Icon(
              Icons.photo_library_outlined,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada foto produk',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              'Tambahkan beberapa foto produk (depan, belakang, detail kondisi) agar pembeli lebih yakin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadImages,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: _images.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final image = _images[index];
          return Card(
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
                          width: 80,
                          height: 80,
                          child: Image.network(
                            image.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFFEDF2F4),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.broken_image_outlined,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Urutan #${image.sortOrder}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (image.isPrimary)
                                  const StatusBadge(
                                    status: 'Approved',
                                    compact: true,
                                  ),
                                if (image.isPrimary)
                                  const Text(
                                    'Foto Utama',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.success,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              image.imageUrl,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (!image.isPrimary)
                        OutlinedButton.icon(
                          onPressed: () => _setPrimary(image),
                          icon: const Icon(Icons.star_outline_rounded, size: 18),
                          label: const Text('Jadikan Utama'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => _openFormDialog(image: image),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Ubah'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.error,
                          side: const BorderSide(color: AppTheme.error),
                        ),
                        onPressed: () => _deleteImage(image),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text('Hapus'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProductImageFormResult {
  const _ProductImageFormResult({
    required this.imageUrl,
    required this.sortOrder,
    required this.isPrimary,
  });

  final String imageUrl;
  final int sortOrder;
  final bool isPrimary;
}

class _ProductImageFormDialog extends StatefulWidget {
  const _ProductImageFormDialog({
    this.image,
    required this.defaultSortOrder,
  });

  final ProductImage? image;
  final int defaultSortOrder;

  @override
  State<_ProductImageFormDialog> createState() =>
      _ProductImageFormDialogState();
}

class _ProductImageFormDialogState extends State<_ProductImageFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  late final TextEditingController _sortOrderController;
  late bool _isPrimary;

  bool get _isEdit => widget.image != null;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.image?.imageUrl ?? '');
    _sortOrderController = TextEditingController(
      text: widget.defaultSortOrder.toString(),
    );
    _isPrimary = widget.image?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Ubah Foto Produk' : 'Tambah Foto Produk'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL Foto Produk',
                  hintText: 'https://...',
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'URL foto wajib diisi';
                  }
                  final uri = Uri.tryParse(trimmed);
                  if (uri == null || !uri.hasScheme) {
                    return 'Format URL tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sortOrderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Urutan Tampil (sort_order)',
                ),
                validator: (value) {
                  final order = int.tryParse(value?.trim() ?? '');
                  if (order == null || order < 0) {
                    return 'Urutan harus angka ≥ 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Jadikan Foto Utama'),
                value: _isPrimary,
                onChanged: (value) => setState(() => _isPrimary = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(
                _ProductImageFormResult(
                  imageUrl: _urlController.text.trim(),
                  sortOrder: int.parse(_sortOrderController.text.trim()),
                  isPrimary: _isPrimary,
                ),
              );
            }
          },
          child: Text(_isEdit ? 'Simpan' : 'Tambah'),
        ),
      ],
    );
  }
}
