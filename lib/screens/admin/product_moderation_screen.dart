import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/product_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/utils/formatters.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';
import 'package:tubes_dppb/widgets/status_badge.dart';

/// Halaman Antrean Moderasi Produk POV **Admin** sesuai PRD FR-50 s/d FR-53:
/// meninjau produk, Approve, Reject (wajib alasan per BR-48), dan Nonaktifkan/Hapus.
class ProductModerationScreen extends StatefulWidget {
  const ProductModerationScreen({
    super.key,
    this.productService,
  });

  final ProductService? productService;

  @override
  State<ProductModerationScreen> createState() =>
      _ProductModerationScreenState();
}

class _ProductModerationScreenState extends State<ProductModerationScreen> {
  late final ProductService _productService;
  List<Product> _products = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _selectedStatus = 'Pending';

  @override
  void initState() {
    super.initState();
    _productService = widget.productService ?? ProductService();
    _loadQueue();
  }

  Future<void> _loadQueue() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _productService.getModerationQueue(
        status: _selectedStatus,
      );
      if (!mounted) return;
      setState(() {
        _products = items;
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
        _errorMessage = 'Gagal memuat antrean moderasi produk.';
        _isLoading = false;
      });
    }
  }

  Future<void> _approveProduct(Product product) async {
    try {
      await _productService.moderateProduct(product.id, status: 'Approved');
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Produk "${product.name}" disetujui dan dipublikasikan.',
      );
      await _loadQueue();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menyetujui produk.');
    }
  }

  Future<void> _rejectProduct(Product product) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectProductDialog(),
    );

    if (reason == null || reason.isEmpty || !mounted) return;

    try {
      await _productService.moderateProduct(
        product.id,
        status: 'Rejected',
        moderationNote: reason,
      );
      if (!mounted) return;
      AppSnackbar.showInfo(
        context,
        'Produk "${product.name}" ditolak dengan alasan tercatat.',
      );
      await _loadQueue();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menolak produk.');
    }
  }

  Future<void> _deactivateProduct(Product product) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Nonaktifkan Produk',
      message:
          'Apakah Anda yakin ingin menonaktifkan / menghapus "${product.name}"?',
      confirmLabel: 'Nonaktifkan',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      await _productService.deleteProduct(product.id);
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Produk "${product.name}" berhasil dinonaktifkan.',
      );
      await _loadQueue();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menonaktifkan produk.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              _buildFilterChip('Pending', 'Pending'),
              const SizedBox(width: 8),
              _buildFilterChip('Approved', 'Approved'),
              const SizedBox(width: 8),
              _buildFilterChip('Rejected', 'Rejected'),
              const SizedBox(width: 8),
              _buildFilterChip('Semua', null),
            ],
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildFilterChip(String label, String? statusValue) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedStatus == statusValue,
      selectedColor: AppTheme.primary.withValues(alpha: 0.16),
      onSelected: (_) {
        setState(() => _selectedStatus = statusValue);
        _loadQueue();
      },
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat antrean moderasi...');
    }

    if (_errorMessage != null) {
      return ErrorRetryWidget(
        message: _errorMessage!,
        onRetry: _loadQueue,
      );
    }

    if (_products.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadQueue,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Icon(
              Icons.fact_check_outlined,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Tidak ada produk pada antrean ini',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadQueue,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final product = _products[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${Formatters.formatRupiah(product.price)} • Stok ${product.stock}',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        status: product.moderationStatus,
                        compact: true,
                      ),
                    ],
                  ),
                  if (product.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                  if (product.moderationNote != null &&
                      product.moderationNote!.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Alasan sebelumnya: ${product.moderationNote}',
                      style: const TextStyle(
                        color: AppTheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _approveProduct(product),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Approve'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.warning,
                          side: const BorderSide(color: AppTheme.warning),
                        ),
                        onPressed: () => _rejectProduct(product),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Reject'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.error,
                          side: const BorderSide(color: AppTheme.error),
                        ),
                        onPressed: () => _deactivateProduct(product),
                        icon: const Icon(Icons.block_rounded, size: 18),
                        label: const Text('Nonaktifkan'),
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

class _RejectProductDialog extends StatefulWidget {
  const _RejectProductDialog();

  @override
  State<_RejectProductDialog> createState() => _RejectProductDialogState();
}

class _RejectProductDialogState extends State<_RejectProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak Produk'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Alasan Penolakan',
            hintText: 'Contoh: Foto produk buram atau deskripsi kurang jelas',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Alasan penolakan wajib diisi';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.error,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_reasonController.text.trim());
            }
          },
          child: const Text('Tolak'),
        ),
      ],
    );
  }
}
