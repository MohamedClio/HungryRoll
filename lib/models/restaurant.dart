import 'food_item.dart';

class RestaurantLocation {
  final double latitude;
  final double longitude;
  final String? address;

  RestaurantLocation({
    required this.latitude,
    required this.longitude,
    this.address,
  });
}

class Restaurant {
  final String name;
  final String location;
  final String phoneNumber;
  final List<FoodItem> foodItems;
  final String? url;
  final String? hotline;
  final List<RestaurantLocation> locations;
  final List<String> cuisine;

  Restaurant({
    required this.name,
    required this.location,
    required this.phoneNumber,
    required this.foodItems,
    this.url,
    this.hotline,
    this.locations = const [],
    this.cuisine = const [],
  });
}
