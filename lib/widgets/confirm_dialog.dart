import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

/// Helper AlertDialog konfirmasi untuk aksi penting seperti hapus data,
/// batalkan pesanan, dan logout.
class ConfirmDialog {
  ConfirmDialog._();

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Ya, Lanjutkan',
    String cancelLabel = 'Batal',
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(cancelLabel),
            ),
            ElevatedButton(
              style: isDestructive
                  ? ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.error,
                      foregroundColor: Colors.white,
                    )
                  : null,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  /// Konfirmasi khusus sebelum menghapus data.
  static Future<bool> showDelete(
    BuildContext context, {
    required String itemName,
  }) {
    return show(
      context,
      title: 'Hapus Data',
      message: 'Apakah Anda yakin ingin menghapus "$itemName"?',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
  }

  /// Konfirmasi khusus sebelum membatalkan pesanan.
  static Future<bool> showCancelOrder(BuildContext context) {
    return show(
      context,
      title: 'Batalkan Pesanan',
      message: 'Apakah Anda yakin ingin membatalkan pesanan ini?',
      confirmLabel: 'Ya, Batalkan',
      isDestructive: true,
    );
  }

  /// Konfirmasi khusus sebelum logout.
  static Future<bool> showLogout(BuildContext context) {
    return show(
      context,
      title: 'Keluar Akun',
      message: 'Apakah Anda yakin ingin keluar dari akun TELOVED?',
      confirmLabel: 'Logout',
      isDestructive: true,
    );
  }
}
