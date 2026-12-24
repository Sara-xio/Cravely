import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cravely/app.dart';
import 'package:cravely/data/food_data.dart';
import 'package:cravely/widgets/food_category_selector.dart';

void main() {
  test('FoodData has 13 categories, 66 unique items, and 66 unique image paths', () {
    expect(FoodData.categories.length, 13);
    expect(FoodData.items.length, 66);

    final ids = FoodData.items.map((e) => e.id).toSet();
    final names = FoodData.items.map((e) => e.name).toSet();
    final images = FoodData.items.map((e) => e.imageAsset).toSet();

    expect(ids.length, 66);
    expect(names.length, 66);
    expect(images.length, 66);
  });

  testWidgets(
      'Home screen shows curated showcase, filters new categories, opens FoodDetailsScreen, and resets to All',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CravelyApp());
    await tester.pumpAndSettle();

    // Home screen defaults to curated 12-item Popular showcase under All
    expect(find.text('Good food, good mood!'), findsOneWidget);
    expect(find.text('Explore Categories'), findsOneWidget);
    expect(find.text('Popular Near You'), findsOneWidget);
    expect(find.text('12 items'), findsOneWidget);

    // Tap Sweets on Home -> shows only 5 Sweets items
    final homeCategoryList = find.byType(ListView).first;
    await tester.scrollUntilVisible(
      find.text('Sweets'),
      100,
      scrollable: find.descendant(
        of: homeCategoryList,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sweets'));
    await tester.pumpAndSettle();

    expect(find.text('Sweets Dishes'), findsOneWidget);
    expect(find.text('5 items'), findsOneWidget);
    expect(find.text('Gulab Jamun'), findsOneWidget);
    expect(find.text('Rasgulla'), findsOneWidget);
    expect(find.text('Jalebi'), findsOneWidget);
    expect(find.text('Margherita Pizza'), findsNothing);

    // Tap Jalebi on Home -> opens FoodDetailsScreen with matching ingredients
    await tester.ensureVisible(find.text('Jalebi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jalebi'));
    await tester.pumpAndSettle();
    expect(find.text('About this Dish'), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Saffron syrup'), findsOneWidget);

    // Navigate back to Home and reset via "Show all"
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Show all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(find.text('Popular Near You'), findsOneWidget);
    expect(find.text('12 items'), findsOneWidget);
  });

  testWidgets(
      'Menu screen supports all 12 categories, combines search + category filtering, and navigates tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CravelyApp());
    await tester.pumpAndSettle();

    // Navigate to Menu
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Our Menu'), findsOneWidget);
    expect(find.text('66 items'), findsOneWidget);

    final menuCategories = find.descendant(
      of: find.byType(FoodCategorySelector),
      matching: find.byType(Scrollable),
    );

    // Scroll to Pasta and verify 4 pasta items + search "Cheese"
    await tester.scrollUntilVisible(
      find.text('Pasta'),
      100,
      scrollable: menuCategories,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    expect(find.text('4 items'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Cheese');
    await tester.pumpAndSettle();
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('Cheese Pasta'), findsOneWidget);

    // Clear search and verify Thali (5 items) & Cakes (6 items)
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Thali'),
      100,
      scrollable: menuCategories,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thali'));
    await tester.pumpAndSettle();
    expect(find.text('5 items'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Cakes'),
      100,
      scrollable: menuCategories,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cakes'));
    await tester.pumpAndSettle();
    expect(find.text('6 items'), findsOneWidget);

    // Verify Cart & Profile tabs
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your bag is empty'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Cravely Guest'), findsOneWidget);
  });

  testWidgets('Home and Menu render without overflow on compact 320px width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CravelyApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
