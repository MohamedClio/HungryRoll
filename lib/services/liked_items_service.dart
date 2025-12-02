import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LikedItemsService {
  static const String _key = 'liked_items';

  Future<List<Map<String, dynamic>>> getLikedItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? itemsString = prefs.getString(_key);
    if (itemsString == null) return [];

    final List<dynamic> decoded = jsonDecode(itemsString);
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> saveItem(Map<String, dynamic> item) async {
    final items = await getLikedItems();
    // Check for duplicates based on food name and restaurant name
    final isDuplicate = items.any(
      (existing) =>
          existing['food'] == item['food'] &&
          existing['restaurant'] == item['restaurant'],
    );

    if (!isDuplicate) {
      items.add(item);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(items));
    }
  }

  Future<void> deleteItem(Map<String, dynamic> itemToDelete) async {
    final items = await getLikedItems();
    items.removeWhere(
      (item) =>
          item['food'] == itemToDelete['food'] &&
          item['restaurant'] == itemToDelete['restaurant'],
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items));
  }
}
