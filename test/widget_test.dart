import 'package:flutter_test/flutter_test.dart';
import 'package:library_app/main.dart';

void main() {
  testWidgets('App should display splash screen on launch',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApplication());
    expect(find.text('Bibliothèque'), findsOneWidget);
    expect(find.text('Universitaire'), findsOneWidget);
  });
}
