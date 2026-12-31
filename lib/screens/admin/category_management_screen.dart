import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/category.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/category_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';

/// Halaman Kelola Kategori POV **Admin** (`ListView.builder`) sesuai PRD FR-54 s/d FR-57.
///
/// Mendukung tambah (`POST`), ubah (`PUT`), dan hapus (`DELETE`) kategori
/// lengkap dengan validasi nama unik (BR-11) dan penanganan error relasi produk (BR-19).
class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({
    super.key,
    this.categoryService,
  });

  final CategoryService? categoryService;

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  late final CategoryService _categoryService;
  List<Category> _categories = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _categoryService = widget.categoryService ?? CategoryService();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _categoryService.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = items;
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
        _errorMessage = 'Gagal memuat daftar kategori. Silakan coba lagi.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openFormDialog({Category? category}) async {
    final existingNames = _categories
        .where((c) => category == null || c.id != category.id)
        .map((c) => c.name.trim().toLowerCase())
        .toSet();

    final formResult = await showDialog<_CategoryFormResult>(
      context: context,
      builder: (_) => _CategoryFormDialog(
        category: category,
        existingNames: existingNames,
      ),
    );

    if (formResult == null || !mounted) return;

    try {
      if (category == null) {
        await _categoryService.createCategory(
          name: formResult.name,
          description: formResult.description,
        );
        if (!mounted) return;
        AppSnackbar.showSuccess(
          context,
          'Kategori "${formResult.name}" berhasil ditambahkan.',
        );
      } else {
        await _categoryService.updateCategory(
          category.id,
          name: formResult.name,
          description: formResult.description,
        );
        if (!mounted) return;
        AppSnackbar.showSuccess(
          context,
          'Kategori "${formResult.name}" berhasil diperbarui.',
        );
      }
      await _loadCategories();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == null) {
        AppSnackbar.showNetworkError(context, message: e.message);
      } else {
        AppSnackbar.showError(context, e.message);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menyimpan kategori.');
    }
  }

  Future<void> _deleteCategory(Category category) async {
    final confirmed = await ConfirmDialog.showDelete(
      context,
      itemName: category.name,
    );
    if (!confirmed || !mounted) return;

    try {
      await _categoryService.deleteCategory(category.id);
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Kategori "${category.name}" berhasil dihapus.',
      );
      await _loadCategories();
    } on ApiException catch (e) {
      if (!mounted) return;
      // Menampilkan pesan error dari API jika kategori masih dipakai produk (BR-19).
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menghapus kategori.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFormDialog(),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Kategori'),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat daftar kategori...');
    }

    if (_errorMessage != null) {
      return ErrorRetryWidget(
        message: _errorMessage!,
        onRetry: _loadCategories,
      );
    }

    if (_categories.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadCategories,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Icon(
              Icons.category_outlined,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada kategori terdaftar',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              'Tekan "Tambah Kategori" untuk menambahkan kategori produk baru.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadCategories,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                  child: const Icon(
                    Icons.category_rounded,
                    color: AppTheme.primary,
                  ),
                ),
                title: Text(
                  category.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  category.description?.isNotEmpty == true
                      ? category.description!
                      : category.productsCount != null
                          ? '${category.productsCount} produk terdaftar'
                          : 'ID Kategori #${category.id}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Ubah kategori',
                      onPressed: () => _openFormDialog(category: category),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppTheme.primary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus kategori',
                      onPressed: () => _deleteCategory(category),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppTheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryFormResult {
  const _CategoryFormResult({
    required this.name,
    this.description,
  });

  final String name;
  final String? description;
}

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({
    this.category,
    required this.existingNames,
  });

  final Category? category;
  final Set<String> existingNames;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.category?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Ubah Kategori' : 'Tambah Kategori'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama Kategori',
                  hintText: 'Contoh: Elektronik, Buku, Pakaian',
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Nama kategori wajib diisi';
                  }
                  if (widget.existingNames.contains(trimmed.toLowerCase())) {
                    return 'Nama kategori sudah digunakan';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  hintText: 'Keterangan singkat kategori...',
                ),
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
                _CategoryFormResult(
                  name: _nameController.text.trim(),
                  description: _descriptionController.text.trim(),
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
