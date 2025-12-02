import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';

class MockRestaurantService {
  List<Restaurant> _restaurants = [];

  void setRestaurants(List<Restaurant> restaurants) {
    _restaurants = restaurants;
  }

  Future<void> loadRestaurants() async {
    final String response = await rootBundle.loadString(
      'assets/data/restaurants.json',
    );

    // Use compute to parse JSON in a background isolate
    _restaurants = await compute(_parseRestaurants, response);
  }

  // Static function for compute to call
  static List<Restaurant> _parseRestaurants(String responseBody) {
    final List<dynamic> data = json.decode(responseBody);

    return data.map((json) {
      final List<dynamic> menu = json['menu'] ?? [];
      final List<FoodItem> foodItems = menu
          .map((item) => FoodItem.fromJson(item))
          .toList();

      // Parse locations array
      // Parse locations array
      final List<dynamic> locationsJson = json['locations'] ?? [];
      final List<RestaurantLocation> locations = locationsJson.map((loc) {
        return RestaurantLocation(
          latitude: loc['latitude'] ?? 0.0,
          longitude: loc['longitude'] ?? 0.0,
          address: loc['address'],
        );
      }).toList();

      // Parse cuisine
      final String cuisineString = json['cuisine'] ?? '';
      final List<String> cuisine = cuisineString.isNotEmpty
          ? cuisineString.split(',').map((e) => e.trim()).toList()
          : [];

      return Restaurant(
        name: json['name'] ?? 'Unknown',
        location: json['url'] ?? '', // Using URL as location/link for now
        phoneNumber: '',
        foodItems: foodItems,
        url: json['url'],
        hotline: json['hotline']?.toString(),
        locations: locations,
        cuisine: cuisine,
      );
    }).toList();
  }

  List<String> getCategories() {
    final Set<String> categories = {};
    for (var restaurant in _restaurants) {
      categories.addAll(restaurant.cuisine);
    }
    return categories.toList()..sort();
  }

  List<Restaurant> searchRestaurants(String query) {
    if (query.isEmpty) return _restaurants;
    final lowerQuery = query.toLowerCase();
    return _restaurants.where((r) {
      final nameMatches = r.name.toLowerCase().contains(lowerQuery);
      final cuisineMatches = r.cuisine.any(
        (c) => c.toLowerCase().contains(lowerQuery),
      );
      return nameMatches || cuisineMatches;
    }).toList();
  }

  List<Restaurant> getRestaurantsByCategory(String category) {
    return _restaurants.where((r) => r.cuisine.contains(category)).toList();
  }

  Restaurant getRandomRecommendation({
    List<Restaurant>? filteredList,
    String? category,
  }) {
    List<Restaurant> sourceList = filteredList ?? _restaurants;

    if (category != null) {
      sourceList = sourceList
          .where((r) => r.cuisine.contains(category))
          .toList();
    }

    if (sourceList.isEmpty) {
      return Restaurant(
        name: "No matches",
        location: "",
        phoneNumber: "",
        foodItems: [FoodItem(name: "No items found", prices: {})],
      );
    }
    final random = Random();
    return sourceList[random.nextInt(sourceList.length)];
  }

  Restaurant? getNearbyRecommendation(
    double userLat,
    double userLng,
    double radiusInKm,
  ) {
    if (_restaurants.isEmpty) return null;

    final nearbyRestaurants = _restaurants.where((r) {
      if (r.locations.isEmpty) return false;

      // Check if ANY location is within radius
      for (var location in r.locations) {
        final double distance = _calculateDistance(
          userLat,
          userLng,
          location.latitude,
          location.longitude,
        );
        if (distance <= radiusInKm) return true;
      }
      return false;
    }).toList();

    if (nearbyRestaurants.isEmpty) return null;

    final random = Random();
    return nearbyRestaurants[random.nextInt(nearbyRestaurants.length)];
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const p = 0.017453292519943295;
    final a =
        0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }
}
