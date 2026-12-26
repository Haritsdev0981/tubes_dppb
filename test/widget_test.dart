import 'package:flutter_test/flutter_test.dart';
import 'package:tubes_dppb/main.dart';

void main() {
  testWidgets('TelovedApp renders welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const TelovedApp());

    expect(find.text('TELOVED'), findsOneWidget);
  });
}
