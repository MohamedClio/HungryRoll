import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class FullOrderScreen extends StatelessWidget {
  final List<Map<String, dynamic>> orders;

  const FullOrderScreen({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    // Calculate total price and zero-price check
    final double totalPrice = orders.fold(
      0.0,
      (sum, order) => sum + (order['price'] ?? 0.0),
    );
    final bool anyZeroPrice = orders.any(
      (order) => (order['price'] ?? 0.0) == 0.0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('The full order')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: orders.isEmpty
            ? const Center(child: Text('No items saved yet.'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'Saved Items',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // List of food items with price
                  Expanded(
                    child: ListView.builder(
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        final food = order['food'] ?? '';
                        final price = (order['price'] ?? 0.0) as double;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  food,
                                  style: const TextStyle(fontSize: 16),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8), // Add some spacing
                              Text(
                                'E£${price.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(thickness: 2),
                  // Hint text above total price (always visible when there are orders)
                  if (orders.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  '*Prices are based on food delivery app, for best prices you can directly call ',
                            ),
                            TextSpan(text: '${orders.first['restaurant']} '),
                            if (orders.first['hotline'] != null)
                              TextSpan(
                                text: '${orders.first['hotline']}',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () async {
                                    final hotline = orders.first['hotline']
                                        .toString();
                                    debugPrint('Hotline tapped: $hotline');
                                    final Uri launchUri = Uri(
                                      scheme: 'tel',
                                      path: hotline,
                                    );
                                    debugPrint('Launch URI: $launchUri');
                                    try {
                                      if (await canLaunchUrl(launchUri)) {
                                        debugPrint('Launching URL...');
                                        await launchUrl(launchUri);
                                      } else {
                                        debugPrint('Could not launch URL');
                                        // Try launching directly without checking
                                        await launchUrl(launchUri);
                                      }
                                    } catch (e) {
                                      debugPrint('Error launching URL: $e');
                                    }
                                  },
                              ),
                          ],
                        ),
                      ),
                    ),
                  // Total price row (hidden if any zero price)
                  if (!anyZeroPrice)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Price =',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'E£${totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
