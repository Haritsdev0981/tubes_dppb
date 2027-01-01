import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/models/user.dart';
import 'package:tubes_dppb/screens/profile/edit_profile_screen.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/auth_service.dart';
import 'package:tubes_dppb/services/user_service.dart';
import 'package:tubes_dppb/utils/app_routes.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';
import 'package:tubes_dppb/widgets/status_badge.dart';

/// Halaman Profil pengguna untuk POV **Buyer**, **Seller**, dan **Admin**.
///
/// Menampilkan informasi akun, status verifikasi mahasiswa, tombol Edit Profil,
/// pengajuan verifikasi (khusus Buyer/Seller), dan tombol Logout dengan `AlertDialog`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.userService,
    this.authService,
  });

  final UserService? userService;
  final AuthService? authService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final UserService _userService;
  late final AuthService _authService;

  User? _user;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _userService = widget.userService ?? UserService();
    _authService = widget.authService ?? AuthService();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _userService.getMyProfile();
      if (!mounted) return;
      setState(() {
        _user = profile;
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
        _errorMessage = 'Gagal memuat profil pengguna.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openEditProfile(User user) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EditProfileScreen(
          user: user,
          userService: _userService,
        ),
      ),
    );
    if (updated == true && mounted) {
      await _loadProfile();
    }
  }

  Future<void> _requestVerification(User user) async {
    final nim = await showDialog<String>(
      context: context,
      builder: (_) => _RequestVerificationDialog(initialNim: user.nim),
    );
    if (nim == null || !mounted) return;

    try {
      await _userService.requestVerification(user.id, nim: nim);
      if (!mounted) return;
      AppSnackbar.showSuccess(
        context,
        'Pengajuan verifikasi mahasiswa berhasil dikirim.',
      );
      await _loadProfile();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == null) {
        AppSnackbar.showNetworkError(context, message: e.message);
      } else {
        AppSnackbar.showError(context, e.message);
      }
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Gagal mengajukan verifikasi.');
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmDialog.showLogout(context);
    if (!confirmed || !mounted) return;

    await _authService.logout();
    if (!mounted) return;

    AppSnackbar.showInfo(context, 'Anda telah keluar dari akun TELOVED.');
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  String _verificationBadgeStatus(String verificationStatus) {
    switch (verificationStatus.trim().toLowerCase()) {
      case 'verified':
        return 'Approved';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Unverified';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingWidget(message: 'Memuat profil...');
    }

    if (_errorMessage != null || _user == null) {
      return ErrorRetryWidget(
        message: _errorMessage ?? 'Profil tidak ditemukan.',
        onRetry: _loadProfile,
      );
    }

    final user = _user!;
    final textTheme = Theme.of(context).textTheme;
    final initial =
        user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U';

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppTheme.primary,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        Chip(
                          label: Text(user.role.toUpperCase()),
                          visualDensity: VisualDensity.compact,
                        ),
                        StatusBadge(
                          status: _verificationBadgeStatus(
                            user.verificationStatus,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.verified_user_outlined),
                    title: const Text('Status Verifikasi Mahasiswa'),
                    subtitle: Text(user.verificationStatus),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Nomor Telepon'),
                    subtitle: Text(
                      user.phone?.isNotEmpty == true ? user.phone! : '-',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('Alamat / Area Kampus'),
                    subtitle: Text(
                      user.address?.isNotEmpty == true ? user.address! : '-',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _openEditProfile(user),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Profil'),
            ),
            if (user.canRequestVerification) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _requestVerification(user),
                icon: const Icon(Icons.school_outlined),
                label: const Text('Ajukan Verifikasi Mahasiswa'),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
              ),
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestVerificationDialog extends StatefulWidget {
  const _RequestVerificationDialog({this.initialNim});

  final String? initialNim;

  @override
  State<_RequestVerificationDialog> createState() =>
      _RequestVerificationDialogState();
}

class _RequestVerificationDialogState
    extends State<_RequestVerificationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nimController;

  @override
  void initState() {
    super.initState();
    _nimController = TextEditingController(text: widget.initialNim ?? '');
  }

  @override
  void dispose() {
    _nimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Verifikasi Mahasiswa'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nimController,
          decoration: const InputDecoration(
            labelText: 'NIM Mahasiswa',
            hintText: 'Contoh: 607012500034',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'NIM wajib diisi untuk verifikasi';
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
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_nimController.text.trim());
            }
          },
          child: const Text('Ajukan'),
        ),
      ],
    );
  }
}
