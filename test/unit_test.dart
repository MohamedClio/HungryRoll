import 'package:flutter_test/flutter_test.dart';
import 'package:food_recommender/services/mock_restaurant_service.dart';
import 'package:food_recommender/models/restaurant.dart';

void main() {
  test('MockRestaurantService returns a valid restaurant', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final service = MockRestaurantService();
    await service.loadRestaurants();
    final restaurant = service.getRandomRecommendation();

    expect(restaurant, isA<Restaurant>());
    expect(restaurant.name, isNotEmpty);
    expect(restaurant.foodItems, isNotEmpty);
    expect(restaurant.foodItems.first.name, isNotEmpty);
    expect(restaurant.foodItems.first.prices, isNotEmpty);
  });
}
