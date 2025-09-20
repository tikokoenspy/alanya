// test/widget_test.dart
import 'package:alanaya/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    // On construit l'application. Cette version de AlanyaApp ne prend plus d'arguments.
    await tester.pumpWidget(const AlanyaApp());

    // On vérifie simplement qu'un élément de l'UI initiale (HomeScreen) est présent.
    expect(find.text('Chats'), findsOneWidget);
  });
}