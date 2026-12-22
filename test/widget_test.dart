import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cravely/app.dart';

void main() {
  testWidgets('Cravely home screen renders core sections and navigates tabs', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CravelyApp());
    await tester.pumpAndSettle();

    // Home screen headings and content
    expect(find.text('Cravely'), findsWidgets);
    expect(find.text('Good food, good mood!'), findsOneWidget);
    expect(find.text('Explore Categories'), findsOneWidget);
    expect(find.text('Popular Near You'), findsOneWidget);
    expect(find.text('Margherita Pizza'), findsOneWidget);
    expect(find.text('Classic Cheese Burger'), findsOneWidget);
    expect(find.text('Chicken Biryani'), findsOneWidget);
    expect(find.text('Chocolate Brownie'), findsOneWidget);
    expect(find.text('© 2026 Cravely. All rights reserved.'), findsOneWidget);

    // Navigate to Menu
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Cravely Menu'), findsOneWidget);

    // Navigate to Cart
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your bag is empty'), findsOneWidget);

    // Navigate to Profile
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Cravely Guest'), findsOneWidget);

    // Navigate back to Home
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Good food, good mood!'), findsOneWidget);
  });

  testWidgets('Cravely renders without overflow on compact 320px width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CravelyApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
