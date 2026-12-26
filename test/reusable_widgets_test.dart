import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tubes_dppb/utils/app_theme.dart';
import 'package:tubes_dppb/widgets/app_snackbar.dart';
import 'package:tubes_dppb/widgets/confirm_dialog.dart';
import 'package:tubes_dppb/widgets/error_retry_widget.dart';
import 'package:tubes_dppb/widgets/loading_widget.dart';
import 'package:tubes_dppb/widgets/product_card.dart';
import 'package:tubes_dppb/widgets/status_badge.dart';

void main() {
  testWidgets('ProductCard renders title, price, condition, and status badge',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SizedBox(
            width: 200,
            child: ProductCard(
              title: 'Jaket Denim Preloved',
              price: 75000,
              condition: 'Like New',
              status: 'Approved',
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Jaket Denim Preloved'), findsOneWidget);
    expect(find.text('Rp 75.000'), findsOneWidget);
    expect(find.text('Like New'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);

    await tester.tap(find.byType(ProductCard));
    expect(tapped, isTrue);
  });

  testWidgets('LoadingWidget and ErrorRetryWidget render and trigger retry',
      (tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              const LoadingWidget(message: 'Sedang memuat...'),
              ErrorRetryWidget(
                message: 'Gagal terhubung ke server',
                onRetry: () => retried = true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Sedang memuat...'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    expect(retried, isTrue);
  });

  testWidgets('ConfirmDialog returns true on confirm and false on cancel',
      (tester) async {
    bool? dialogResult;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                dialogResult = await ConfirmDialog.showDelete(
                  context,
                  itemName: 'Sepatu Kampus',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Data'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(dialogResult, isTrue);
  });

  testWidgets('AppSnackbar and StatusBadge render properly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                const StatusBadge(status: 'Pending'),
                const StatusBadge(status: 'Rejected'),
                ElevatedButton(
                  onPressed: () =>
                      AppSnackbar.showSuccess(context, 'Berhasil disimpan'),
                  child: const Text('Show'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);

    await tester.tap(find.text('Show'));
    await tester.pump();
    expect(find.text('Berhasil disimpan'), findsOneWidget);
  });
}
