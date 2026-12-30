# Cravely – Food Delivery Application

A modern, responsive Flutter food delivery application featuring food discovery, multi-category menu browsing, live search, interactive cart management, validated checkout, local order persistence, and complete order history.

---

## Features

- **Home & Food Discovery**: Featured and popular signature dishes, promotional banner, quick category browsing, live search, and direct cart access.
- **Complete Menu & Category Filtering**: Centralized catalog of 66 unique dishes across 12 food categories (`Pizza`, `Burgers`, `Biryani`, `Chinese`, `Drinks`, `Sweets`, `Pasta`, `Rolls`, `Thali`, `Ice Cream`, `Cakes`, `Desserts`) plus `All`.
- **Live Search**: Case-insensitive, real-time search by food name combined seamlessly with category filtering and friendly empty states.
- **Food Details**: High-resolution dish photo, category tag, veg/non-veg indicator, rating, prep time, description, ingredients list, quantity controls, and Add to Cart action.
- **Cart Management**: Add items, increment/decrement quantities, remove individual items with confirmation, clear entire cart, live item count badge, and dynamic subtotal / delivery charge / grand total calculation (free delivery over ₹499, otherwise ₹40).
- **Delivery Information Form**: Collects customer name, 10-digit Indian mobile number, house/flat, street/locality, city, state, optional 6-digit pincode, complete address, and optional delivery instructions with validation.
- **Order Placement Workflow**: End-to-end flow from `Home` → `Menu` → `Food Details` → `Cart` → `Delivery Form` → `Order Summary` → `Order Confirmation` → `My Orders` → `Order Details`, with duplicate-tap submission protection and loading indicators.
- **Local Order Storage**: Persists both active cart items and placed orders as structured JSON locally on the device, surviving application restarts while safely handling empty or corrupted stored data and deduplicating records.
- **Order History & Details**: Displays saved orders newest-first with unique `CRV-...` order IDs, date/time, item count, grand total, and status indicators (`Placed`, `Confirmed`, `Preparing`, `Out for Delivery`, `Delivered`, `Cancelled`). Includes local status simulation and order cancellation controls clearly labeled as local-only.
- **Empty & Error States**: Friendly UI states for empty cart, empty order history (`"No Orders Yet"`), no search matches, missing images, invalid form inputs, and storage failures.
- **Responsive Design**: Clean layouts built with `MediaQuery`, `LayoutBuilder`, `SliverLayoutBuilder`, `Flexible`, `Expanded`, `Wrap`, and `SingleChildScrollView` supporting small (320px), standard, and large screens.

---

## Technology Stack

- **Framework**: Flutter (`material_ui`)
- **Language**: Dart (`sdk: ^3.14.3`)
- **IDE / Tooling**: Android Studio / Flutter CLI
- **State Management**: `ChangeNotifier` (`CartController`, `OrderService`) exposed through `InheritedNotifier` (`CartScope`)
- **Local Storage**: File-backed JSON key-value store (`StorageService` with `dart:io` backend for Android/iOS/Desktop and an in-memory stub fallback for non-IO platforms)
- **Testing**: `flutter_test` (unit and widget tests)

> **Note**: Cravely uses local-only storage and does not connect to Firebase, a remote backend, or a live payment/restaurant gateway.

---

## Design System

| Token | Hex | Usage |
| :--- | :--- | :--- |
| Warm Ivory | `#F9F5EF` | App background |
| Tomato Red | `#E85D3F` | Primary actions & highlights |
| Charcoal | `#242424` | Primary text |
| Sage Green | `#537A5A` | Success states & free delivery badges |
| White | `#FFFFFF` | Cards & surfaces |
| Border | `#EAE5DD` | Subtle dividers & card borders |

---

## Project Structure

```text
lib/
├── main.dart                         # App entrypoint
├── app.dart                          # Root CravelyApp widget & CartScope provider
├── core/
│   ├── constants/app_colors.dart     # Centralized Cravely color palette
│   └── theme/app_theme.dart          # Material light theme configuration
├── data/
│   ├── food_data.dart                # Centralized 12-category, 66-item food catalog
│   └── sample_data.dart              # Promotional banner asset reference
├── models/
│   ├── cart_item.dart                # Cart item model with JSON serialization
│   ├── delivery_details.dart         # Checkout customer & address model
│   ├── food_category.dart            # Category metadata model
│   ├── food_item.dart                # Food item model with JSON serialization
│   └── order.dart                    # Order & OrderStatus enum with JSON serialization
├── screens/
│   ├── main_shell.dart               # Root 4-tab shell (Home, Menu, Cart, Profile)
│   ├── home_screen.dart              # Discovery home screen
│   ├── menu_screen.dart              # Full searchable & filterable menu
│   ├── food_details_screen.dart      # Dish details & cart controls
│   ├── cart_screen.dart              # Cart management & bill summary
│   ├── delivery_form_screen.dart     # Validated delivery details form
│   ├── order_summary_screen.dart     # Pre-confirmation order review
│   ├── order_confirmation_screen.dart# Post-order success screen
│   ├── order_history_screen.dart     # My Orders list & empty state
│   ├── order_details_screen.dart     # Complete saved order details
│   └── profile_screen.dart           # Account overview & My Orders entry point
├── services/
│   ├── order_service.dart            # Order ID generation, snapshots & local status simulation
│   ├── storage_service.dart          # JSON serialization & safe error/dedupe handling
│   ├── storage_backend_io.dart       # File-backed persistence for IO platforms
│   └── storage_backend_stub.dart     # In-memory fallback for web/non-IO platforms
├── state/
│   └── cart_controller.dart          # Centralized cart, totals & checkout state
└── widgets/
    ├── app_footer.dart
    ├── app_header.dart
    ├── category_item.dart
    ├── custom_bottom_nav.dart
    ├── food_card.dart
    ├── food_category_selector.dart
    ├── food_item_card.dart
    ├── menu_search_bar.dart
    ├── order_card.dart
    ├── promotional_banner.dart
    └── search_bar_widget.dart
```

---

## Installation & Running

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run static analysis & tests**:
   ```bash
   flutter analyze
   flutter test
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

---

## Android Release Build & Signing

`android/app/build.gradle.kts` is configured to read signing credentials from `android/key.properties` when present, and safely falls back to debug signing when `key.properties` is not configured. Both `key.properties` and `*.jks`/`*.keystore` files are ignored by `android/.gitignore`.

To sign with your own release keystore:

1. Generate a keystore (do not commit this file):
   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties`:
   ```properties
   storePassword=<your-store-password>
   keyPassword=<your-key-password>
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. Build the release APK:
   ```bash
   flutter build apk --release
   ```
   Output location: `build/app/outputs/flutter-apk/app-release.apk`

---

## Screenshots

Screenshots can be added to a `docs/screenshots/` folder and linked here:

- Home Screen
- Menu & Search Screen
- Food Details Screen
- Cart Screen
- Delivery Form & Order Summary
- Order Confirmation Screen
- Order History (My Orders)
- Order Details Screen

---

## Future Enhancements

- Online payment gateway integration (e.g., Razorpay / UPI)
- User authentication and cloud-synced profiles
- Real-time order tracking and push notifications
- Restaurant management dashboard
- Remote backend API integration (REST / Firebase)
