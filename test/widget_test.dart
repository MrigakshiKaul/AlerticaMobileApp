import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';  // Ensure this is the correct import path

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const AlerticaApp()); // Change SafetyApp to AlerticaApp

    // Example test: Check if the app title exists
    expect(find.text("KAMOGELO E.K"), findsOneWidget);
  });
}
