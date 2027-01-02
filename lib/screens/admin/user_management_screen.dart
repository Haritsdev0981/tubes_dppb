import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/user.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/user_service.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';
import 'package:tubes_dppb/widgets/status_badge.dart';

/// Halaman Manajemen Pengguna POV **Admin** (`ListView.builder`) sesuai PRD FR-46 s/d FR-49:
/// daftar/detail user, tambah user, verifikasi mahasiswa, blokir/aktifkan, dan hapus akun.
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({
    super.key,
    this.userService,
  });

  final UserService? userService;

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  late final UserService _userService;
  List<User> _users = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    _userService = widget.userService ?? UserService();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await _userService.getUsers(role: _selectedRole);
      if (!mounted) return;
      setState(() {
        _users = items;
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
        _errorMessage = 'Gagal memuat daftar pengguna.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openCreateUserDialog() async {
    final result = await showDialog<_CreateUserResult>(
      context: context,
      builder: (_) => const _CreateUserDialog(),
    );
    if (result == null || !mounted) return;

    try {
      await _userService.createUser(
        name: result.name,
        email: result.email,
        password: result.password,
        role: result.role,
        phone: result.phone,
        address: result.address,
      );
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Akun "${result.name}" berhasil ditambahkan.',
      );
      await _loadUsers();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == null) {
        AppSnackbar.showNetworkError(context, message: e.message);
      } else {
        AppSnackbar.showError(context, e.message);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menambahkan pengguna.');
    }
  }

  Future<void> _verifyUser(User user) async {
    try {
      await _userService.updateVerificationStatus(
        user.id,
        status: 'Verified',
      );
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Akun "${user.name}" berhasil diverifikasi.',
      );
      await _loadUsers();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal memverifikasi pengguna.');
    }
  }

  Future<void> _toggleActive(User user) async {
    final nextActive = !user.isActive;
    final confirmed = await ConfirmDialog.show(
      context,
      title: nextActive ? 'Aktifkan Akun' : 'Blokir Akun',
      message: nextActive
          ? 'Aktifkan kembali akun "${user.name}"?'
          : 'Blokir akun "${user.name}" agar tidak dapat mengakses sistem?',
      confirmLabel: nextActive ? 'Aktifkan' : 'Blokir',
      isDestructive: !nextActive,
    );
    if (!confirmed || !mounted) return;

    try {
      await _userService.setUserActive(user.id, isActive: nextActive);
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        nextActive
            ? 'Akun "${user.name}" diaktifkan kembali.'
            : 'Akun "${user.name}" telah diblokir.',
      );
      await _loadUsers();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal mengubah status akun.');
    }
  }

  Future<void> _deleteUser(User user) async {
    final confirmed = await ConfirmDialog.showDelete(
      context,
      itemName: user.name,
    );
    if (!confirmed || !mounted) return;

    try {
      await _userService.deleteUser(user.id);
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Akun "${user.name}" berhasil dihapus.',
      );
      await _loadUsers();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, e.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal menghapus pengguna.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _buildRoleChip('Semua', null),
                const SizedBox(width: 8),
                _buildRoleChip('Buyer', 'buyer'),
                const SizedBox(width: 8),
                _buildRoleChip('Seller', 'seller'),
                const SizedBox(width: 8),
                _buildRoleChip('Admin', 'admin'),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateUserDialog,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Tambah User'),
      ),
    );
  }

  Widget _buildRoleChip(String label, String? roleValue) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedRole == roleValue,
      selectedColor: AppTheme.primary.withValues(alpha: 0.16),
      onSelected: (_) {
        setState(() => _selectedRole = roleValue);
        _loadUsers();
      },
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat daftar pengguna...');
    }

    if (_errorMessage != null) {
      return ErrorRetryWidget(
        message: _errorMessage!,
        onRetry: _loadUsers,
      );
    }

    if (_users.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadUsers,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: const [
            SizedBox(height: 60),
            Icon(
              Icons.people_outline_rounded,
              size: 56,
              color: AppTheme.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada pengguna ditemukan',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              AppTheme.primary.withValues(alpha: 0.12),
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  Chip(
                                    label: Text(user.role.toUpperCase()),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  StatusBadge(
                                    status: user.isVerified
                                        ? 'Approved'
                                        : user.verificationStatus,
                                    compact: true,
                                  ),
                                  StatusBadge(
                                    status:
                                        user.isActive ? 'Approved' : 'Rejected',
                                    compact: true,
                                  ),
                                ],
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
                        if (!user.isVerified)
                          ElevatedButton.icon(
                            onPressed: () => _verifyUser(user),
                            icon: const Icon(Icons.verified_outlined, size: 18),
                            label: const Text('Verifikasi'),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => _toggleActive(user),
                          icon: Icon(
                            user.isActive
                                ? Icons.block_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 18,
                          ),
                          label: Text(user.isActive ? 'Blokir' : 'Aktifkan'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.error,
                            side: const BorderSide(color: AppTheme.error),
                          ),
                          onPressed: () => _deleteUser(user),
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Hapus'),
                        ),
                      ],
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

class _CreateUserResult {
  const _CreateUserResult({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone,
    this.address,
  });

  final String name;
  final String email;
  final String password;
  final String role;
  final String? phone;
  final String? address;
}

class _CreateUserDialog extends StatefulWidget {
  const _CreateUserDialog();

  @override
  State<_CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<_CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _role = 'buyer';

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Pengguna'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) {
                  final email = v?.trim() ?? '';
                  if (email.isEmpty) return 'Email wajib diisi';
                  if (!_emailRegex.hasMatch(email)) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => v == null || v.length < 6
                    ? 'Password minimal 6 karakter'
                    : null,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: User.allowedRoles
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _role = value);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration:
                    const InputDecoration(labelText: 'No. Telepon (opsional)'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressController,
                decoration:
                    const InputDecoration(labelText: 'Alamat (opsional)'),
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
                _CreateUserResult(
                  name: _nameController.text.trim(),
                  email: _emailController.text.trim(),
                  password: _passwordController.text,
                  role: _role,
                  phone: _phoneController.text.trim(),
                  address: _addressController.text.trim(),
                ),
              );
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
