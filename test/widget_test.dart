// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cv_web/main.dart';

void main() {
  testWidgets('The App loads the Cv from the json and shows the profile', (WidgetTester tester) async {
   
    await tester.pumpWidget(const CvApp());
    await tester.pumpAndSettle();
    
    expect(find.text('Descargar PDF'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('Restaurar orden'), findsOneWidget);
  });
}