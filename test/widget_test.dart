import 'package:flutter_test/flutter_test.dart';
import 'package:cash_class/main.dart';

void main() {
  testWidgets('Login screen loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the login screen elements are displayed.
    expect(find.text('CashClass'), findsOneWidget);
    expect(find.text('Masuk ke Kas Kelas'), findsOneWidget);
    expect(find.text('Masuk Bendahara'), findsOneWidget);
  });
}
