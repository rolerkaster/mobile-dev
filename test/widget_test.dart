// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:product_guide/main.dart';

void main() {
  testWidgets('Главный экран отображается', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ProductRepository>.value(value: ProductRepository(null)),
          ChangeNotifierProvider(create: (_) => FavoritesModel(prefs)),
        ],
        child: const CalorieGuideApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Справочник: калории и состав'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
