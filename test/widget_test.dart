import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cravely/app.dart';
import 'package:cravely/data/food_data.dart';
import 'package:cravely/models/delivery_details.dart';
import 'package:cravely/models/food_item.dart';
import 'package:cravely/models/order.dart';
import 'package:cravely/services/storage_service.dart';
import 'package:cravely/state/cart_controller.dart';
import 'package:cravely/widgets/food_category_selector.dart';

void main() {
  test('FoodData has 13 categories, 66 unique items, and valid JSON serialization', () {
    expect(FoodData.categories.length, 13);
    expect(FoodData.items.length, 66);

    final ids = FoodData.items.map((e) => e.id).toSet();
    final names = FoodData.items.map((e) => e.name).toSet();
    final images = FoodData.items.map((e) => e.imageAsset).toSet();

    expect(ids.length, 66);
    expect(names.length, 66);
    expect(images.length, 66);

    final sample = FoodData.items.first;
    final roundTrip = FoodItem.fromJson(sample.toJson());
    expect(roundTrip.id, sample.id);
    expect(roundTrip.name, sample.name);
    expect(roundTrip.priceValue, sample.priceValue);
  });

  test('CartController & OrderService persist orders across restarts and isolate snapshots', () async {
    final tempDir = await Directory.systemTemp.createTemp('cravely_l4_test_');
    final storeFile = '${tempDir.path}${Platform.pathSeparator}store.json';
    addTearDown(() => tempDir.delete(recursive: true));

    final storage = StorageService(customFilePath: storeFile);
    final controller = CartController(storageService: storage);

    // Empty cart cannot submit order
    expect(await controller.submitLocalOrder(), isNull);

    final pizza = FoodData.items.firstWhere((e) => e.id == 'pizza-margherita');
    final burger = FoodData.items.firstWhere((e) => e.id == 'burger-classic-cheese');

    controller.addItem(pizza); // ₹249
    controller.addItem(pizza); // qty = 2 -> ₹498
    controller.addItem(burger); // ₹199
    expect(controller.items.length, 2);
    expect(controller.totalItemCount, 3);
    expect(controller.subtotal, 697);
    expect(controller.deliveryFee, 0);
    expect(controller.grandTotal, 697);

    controller.updateDeliveryDetails(
      const DeliveryDetails(
        fullName: 'Aarav Sharma',
        phoneNumber: '9876543210',
        address: 'Indiranagar, Bengaluru',
      ),
    );

    final placedOrder = await controller.submitLocalOrder();
    expect(placedOrder, isNotNull);
    expect(placedOrder!.orderId, startsWith('CRV-'));
    expect(placedOrder.items.length, 2);
    expect(placedOrder.grandTotal, 697);
    expect(placedOrder.orderStatus, OrderStatus.placed);

    // Cart cleared after order placement
    expect(controller.isEmpty, isTrue);

    // Mutating cart afterwards does not affect already placed order
    controller.addItem(burger);
    expect(placedOrder.items.length, 2);
    expect(placedOrder.totalItemCount, 3);

    // Advance status locally
    await controller.orderService.advanceOrderStatus(placedOrder.orderId);
    expect(
      controller.orderService.findById(placedOrder.orderId)?.orderStatus,
      OrderStatus.confirmed,
    );

    // Simulate app restart with a brand new CartController reading the same file
    final restartedStorage = StorageService(customFilePath: storeFile);
    final restartedController = CartController(storageService: restartedStorage);
    await restartedController.initialize();

    expect(restartedController.orders.length, 1);
    expect(restartedController.orders.first.orderId, placedOrder.orderId);
    expect(restartedController.orders.first.customerName, 'Aarav Sharma');
    expect(restartedController.orders.first.grandTotal, 697);
    expect(
      restartedController.orders.first.orderStatus,
      OrderStatus.confirmed,
    );
  });

  testWidgets(
      'Full Level 4 flow: order placement, OrderConfirmationScreen, View My Orders & OrderDetailsScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = CartController(
      storageService: StorageService.inMemory(),
    );
    await tester.pumpWidget(CravelyApp(cartController: controller));
    await tester.pumpAndSettle();

    // Check Profile -> Past Orders empty state first
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Past Orders'));
    await tester.pumpAndSettle();
    expect(find.text('No orders yet. Start exploring Cravely!'), findsOneWidget);
    await tester.tap(find.text('Explore Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Our Menu'), findsOneWidget);

    // Filter Pasta + search "Cheese", add Cheese Pasta (₹269)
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
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();

    // Open Cart, verify totals (₹269 + ₹40 = ₹309) and proceed to checkout
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('₹309'), findsWidgets);

    await tester.tap(find.text('Proceed to Checkout • ₹309'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Aarav Sharma');
    await tester.enterText(fields.at(1), '9876543210');
    await tester.ensureVisible(fields.at(7));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(7), 'Indiranagar 12th Main, Bengaluru');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Review Order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm Order'));
    await tester.pumpAndSettle();

    // OrderConfirmationScreen shows real order details + View My Orders + Continue Shopping
    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.textContaining('CRV-'), findsOneWidget);
    expect(find.text('Placed'), findsOneWidget);
    expect(find.text('View My Orders'), findsOneWidget);
    expect(find.text('Continue Shopping'), findsOneWidget);

    // Tap View My Orders -> OrderHistoryScreen -> tap order -> OrderDetailsScreen
    await tester.tap(find.text('View My Orders'));
    await tester.pumpAndSettle();
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('₹309'), findsOneWidget);

    await tester.tap(find.textContaining('CRV-').first);
    await tester.pumpAndSettle();
    expect(find.text('Order Status'), findsOneWidget);
    expect(find.text('Cheese Pasta'), findsOneWidget);

    // Simulate status progression locally
    await tester.tap(find.text('Simulate Next Status'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmed'), findsOneWidget);
  });

  testWidgets('Home, Menu, Cart, and compact 320px width render without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      CravelyApp(
        cartController: CartController(
          storageService: StorageService.inMemory(),
        ),
      ),
    );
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
