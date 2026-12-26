import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/utils/app_theme.dart';

/// Badge status reusable untuk moderasi produk (`Pending`/`Approved`/`Rejected`)
/// maupun status pesanan (`Pending` s/d `Completed`/`Cancelled`).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final String status;
  final bool compact;

  ({Color background, Color foreground, String label}) _resolveStyle(
    String rawStatus,
  ) {
    final normalized = rawStatus.trim().toLowerCase();

    switch (normalized) {
      case 'approved':
      case 'completed':
      case 'paid':
      case 'like new':
        return (
          background: AppTheme.success.withValues(alpha: 0.12),
          foreground: AppTheme.success,
          label: rawStatus,
        );
      case 'pending':
        return (
          background: AppTheme.warning.withValues(alpha: 0.14),
          foreground: AppTheme.warning,
          label: rawStatus,
        );
      case 'processing':
      case 'shipped':
      case 'confirmed':
      case 'good':
        return (
          background: AppTheme.info.withValues(alpha: 0.12),
          foreground: AppTheme.info,
          label: rawStatus,
        );
      case 'rejected':
      case 'cancelled':
      case 'canceled':
      case 'failed':
        return (
          background: AppTheme.error.withValues(alpha: 0.12),
          foreground: AppTheme.error,
          label: rawStatus,
        );
      case 'fair':
      default:
        return (
          background: AppTheme.textSecondary.withValues(alpha: 0.12),
          foreground: AppTheme.textSecondary,
          label: rawStatus,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        style.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: style.foreground,
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
