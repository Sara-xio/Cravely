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

  testWidgets('Home live search filters Paneer items and supports category reset', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CravelyApp());
    await tester.pumpAndSettle();

    // Live search on Home (case-insensitive)
    await tester.enterText(find.byType(TextField).first, 'paneer');
    await tester.pumpAndSettle();
    expect(find.text('Search Results'), findsOneWidget);
    expect(find.text('Paneer Tikka Pizza'), findsOneWidget);
    expect(find.text('Margherita Pizza'), findsNothing);

    // Clear search
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Popular Near You'), findsOneWidget);
    expect(find.text('12 items'), findsOneWidget);
  });

  testWidgets(
      'Full Task 3 user journey: search, filter, add to cart, manage qty, validate form, review, edit, confirm & clear cart',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CravelyApp());
    await tester.pumpAndSettle();

    // 1. Go to Menu tab
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Our Menu'), findsOneWidget);

    // 2. Select Pasta + search "Cheese"
    final menuCategories = find.descendant(
      of: find.byType(FoodCategorySelector),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Pasta'),
      100,
      scrollable: menuCategories,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Cheese');
    await tester.pumpAndSettle();
    expect(find.text('Cheese Pasta'), findsOneWidget);

    // 3. Open Cheese Pasta details & Add to Cart (₹269)
    await tester.tap(find.text('Cheese Pasta'));
    await tester.pumpAndSettle();
    expect(find.text('Add to Cart'), findsOneWidget);
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    expect(find.text('View Cart'), findsOneWidget);

    // Go back to Menu, clear search, switch to All, add Margherita Pizza (₹249)
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('All'),
      -100,
      scrollable: menuCategories,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('All').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();

    // 4. Open Cart tab
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Cheese Pasta'), findsOneWidget);
    expect(find.text('Margherita Pizza'), findsOneWidget);
    // 269 + 249 = 518 -> FREE delivery
    expect(find.text('₹518'), findsWidgets);
    expect(find.text('FREE'), findsOneWidget);

    // 5. Increase Cheese Pasta qty to 2 -> 518 + 269 = 787
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('₹787'), findsWidgets);

    // Decrease qty back to 1 -> 518
    await tester.tap(find.byIcon(Icons.remove_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('₹518'), findsWidgets);

    // 6. Remove Margherita Pizza -> 269 + 40 delivery = 309
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('₹269'), findsWidgets);
    expect(find.text('₹40'), findsOneWidget);
    expect(find.text('₹309'), findsWidgets);

    // 7. Wait for floating snackbar to dismiss, then Proceed to Checkout & test invalid form validation
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proceed to Checkout • ₹309'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery Details'), findsOneWidget);

    await tester.tap(find.text('Review Order'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Enter a valid 10-digit phone number.'), findsOneWidget);
    expect(
      find.text('Please enter your complete delivery address.'),
      findsOneWidget,
    );

    // 8. Enter valid details & review Order Summary
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Aarav Sharma');
    await tester.enterText(fields.at(1), '9876543210');
    await tester.enterText(fields.at(3), '560038');
    await tester.ensureVisible(fields.at(7));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(7), 'Indiranagar 12th Main, Bengaluru');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Review Order'));
    await tester.pumpAndSettle();

    expect(find.text('Order Summary'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('₹309'), findsOneWidget);

    // 9. Edit Details -> returns to DeliveryFormScreen with name intact
    await tester.tap(find.text('Edit Details'));
    await tester.pumpAndSettle();
    expect(find.text('Aarav Sharma'), findsOneWidget);

    await tester.tap(find.text('Review Order'));
    await tester.pumpAndSettle();

    // 10. Confirm Order -> Order Confirmation & cleared cart
    await tester.tap(find.text('Confirm Order'));
    await tester.pumpAndSettle();
    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.textContaining('CRV-'), findsOneWidget);

    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.text('Good food, good mood!'), findsOneWidget);

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is looking empty!'), findsOneWidget);
  });

  testWidgets('Home, Menu, and Cart render without overflow on compact 320px width', (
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

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
