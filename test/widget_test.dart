
import 'package:flutter_test/flutter_test.dart';
import 'package:student_marketplace/app.dart';

void main() {
  testWidgets('Marketplace app opens successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MarketplaceApp());
    await tester.pumpAndSettle();

    expect(find.text('Campus Market'), findsOneWidget);
    expect(find.text('Recently listed'), findsOneWidget);
  });
}
