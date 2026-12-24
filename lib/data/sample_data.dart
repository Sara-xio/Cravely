import 'package:cravely/data/food_data.dart';
import 'package:cravely/models/food_category.dart';
import 'package:cravely/models/food_item.dart';

/// Shared convenience accessors delegating to [FoodData] so Home and Menu
/// always stay synchronized on one consistent food dataset.
abstract final class SampleData {
  static const String promoBannerAsset = 'assets/images/promo_banner.jpg';

  static List<FoodCategory> get categories => FoodData.categories;

  static List<FoodItem> get popularFoods => FoodData.items;
}
