
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('Renders TranslatorScreen and finds widgets', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => CodeTranslatorProvider()),
        ],
        child: const CodeTranslatorApp(),
      ),
    );

    // Let the UI settle.
    await tester.pumpAndSettle();

    // Verify that the title is rendered.
    expect(find.text('Code Translator'), findsOneWidget);

    // Verify that the two editor panes are rendered.
    // The layout depends on the screen size, but there should be at least one.
    expect(find.byType(EditorPane), findsAtLeastNWidgets(1));
  });
}
