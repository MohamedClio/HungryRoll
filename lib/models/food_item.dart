class FoodItem {
  final String name;
  final Map<String, double> prices;
  final String? imageUrl;

  FoodItem({required this.name, required this.prices, this.imageUrl});

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final priceString = json['price']?.toString() ?? '';
    Map<String, double> parsedPrices = {};

    if (priceString.isNotEmpty) {
      // Check if price contains multiple options (e.g., "M: 75.00 - L: 114.00 - K: 130.00")
      if (priceString.contains('-') && priceString.contains(':')) {
        // Split by '-' and parse each option
        final parts = priceString.split('-');
        for (var part in parts) {
          part = part.trim();
          if (part.contains(':')) {
            final keyValue = part.split(':');
            if (keyValue.length == 2) {
              final key = keyValue[0].trim();
              final value = double.tryParse(keyValue[1].trim());
              if (value != null) {
                parsedPrices[key] = value;
              }
            }
          }
        }
      } else {
        // Single price
        final value = double.tryParse(priceString);
        if (value != null) {
          parsedPrices['Standard'] = value;
        }
      }
    }

    return FoodItem(
      name: json['name'] ?? 'Unknown',
      prices: parsedPrices,
      imageUrl: json['image'] as String?,
    );
  }
}
