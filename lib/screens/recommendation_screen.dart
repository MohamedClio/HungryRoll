import 'package:flutter/material.dart';

import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../services/mock_restaurant_service.dart';
import '../screens/full_order_screen.dart'; // Added import for FullOrderScreen
import '../services/liked_items_service.dart';
import '../services/location_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'dart:math';

class RecommendationScreen extends StatefulWidget {
  final MockRestaurantService? restaurantService;
  final Restaurant? initialRestaurant;
  final String? categoryFilter;

  const RecommendationScreen({
    super.key,
    this.restaurantService,
    this.initialRestaurant,
    this.categoryFilter,
  });

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen>
    with SingleTickerProviderStateMixin {
  late MockRestaurantService _service;
  late Restaurant _currentRestaurant;
  late FoodItem _currentFoodItem;
  String? _selectedOption;
  double? _selectedPrice;
  bool _isLoading = true;

  // New state for extended functionality
  final List<Map<String, dynamic>> _savedOrders = [];
  bool _useSameRestaurant =
      false; // When true, keep recommending from same restaurant
  bool _showExtraButtons =
      false; // Show "Start over" and "The full order" after first "More" press

  // Like feature state
  bool _showHeart = false;
  final LikedItemsService _likedItemsService = LikedItemsService();
  final LocationService _locationService = LocationService();
  bool _isNearbyMode = false;
  Position? _userPosition;
  String? _distanceText;

  // Undo feature state
  Restaurant? _previousRestaurant;
  FoodItem? _previousFoodItem;
  String? _previousSelectedOption;
  double? _previousSelectedPrice;
  bool _canUndo = false;

  // Swipe hint animation
  late AnimationController _swipeHintController;
  late Animation<Offset> _swipeHintAnimation;

  @override
  void initState() {
    super.initState();
    _service = widget.restaurantService ?? MockRestaurantService();
    _loadData();

    // Initialize swipe hint animation
    _swipeHintController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _swipeHintAnimation = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(0.1, 0),
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(0.1, 0),
          end: const Offset(-0.1, 0),
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2,
      ),
      TweenSequenceItem(
        tween: Tween<Offset>(
          begin: const Offset(-0.1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 1,
      ),
    ]).animate(_swipeHintController);

    // Start animation after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _swipeHintController.forward();
      }
    });
  }

  @override
  void dispose() {
    _swipeHintController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      await _service.loadRestaurants();
      if (mounted) {
        setState(() {
          _generateRecommendation();
        });
      }
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _generateRecommendation() {
    if (widget.initialRestaurant != null) {
      _currentRestaurant = widget.initialRestaurant!;
    } else if (_useSameRestaurant) {
      // Keep the same restaurant
    } else {
      // Pick a new random restaurant
      if (_isNearbyMode && _userPosition != null) {
        final nearby = _service.getNearbyRecommendation(
          _userPosition!.latitude,
          _userPosition!.longitude,
          10.0,
        ); // 10km radius
        if (nearby != null) {
          _currentRestaurant = nearby;
        } else {
          // Fallback if no nearby restaurants found
          _currentRestaurant = _service.getRandomRecommendation(
            category: widget.categoryFilter,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'No restaurants found nearby (10km). Showing random.',
                ),
              ),
            );
          }
        }
      } else {
        _currentRestaurant = _service.getRandomRecommendation(
          category: widget.categoryFilter,
        );
      }
    }

    // Filter out side items (sauces, dips, drinks, etc.)
    final sideKeywords = [
      'ranch',
      'ketchup',
      'mayo',
      'sauce',
      'dip',
      'extra',
      'pepsi',
      'cola',
      'sprite',
      'fanta',
      'drink',
      'beverage',
      'water',
      'juice',
      'torshy',
      'fries',
      'tahini',
      'pickles',
      'pickled',
    ];

    final validItems = _currentRestaurant.foodItems.where((item) {
      final name = item.name.toLowerCase();
      return !sideKeywords.any((keyword) => name.contains(keyword));
    }).toList();

    final random = Random();
    if (validItems.isNotEmpty) {
      _currentFoodItem = validItems[random.nextInt(validItems.length)];
    } else if (_currentRestaurant.foodItems.isNotEmpty) {
      // Fallback to any item if all are filtered out
      _currentFoodItem = _currentRestaurant
          .foodItems[random.nextInt(_currentRestaurant.foodItems.length)];
    } else {
      _currentFoodItem = FoodItem(name: "No items", prices: {});
    }

    _setPriceAndDistance();
  }

  void _setPriceAndDistance() {
    // Calculate distance text
    if (_userPosition != null && _currentRestaurant.locations.isNotEmpty) {
      // Find the nearest location
      double minDistance = double.infinity;
      for (var location in _currentRestaurant.locations) {
        final dist =
            Geolocator.distanceBetween(
              _userPosition!.latitude,
              _userPosition!.longitude,
              location.latitude,
              location.longitude,
            ) /
            1000; // convert to km
        if (dist < minDistance) {
          minDistance = dist;
        }
      }
      _distanceText = '${minDistance.toStringAsFixed(1)} km away';
    } else {
      _distanceText = null;
    }

    // Set default option/price
    if (_currentFoodItem.prices.length == 1) {
      _selectedOption = _currentFoodItem.prices.keys.first;
      _selectedPrice = _currentFoodItem.prices.values.first;
    } else {
      _selectedOption = null;
      _selectedPrice = null;
    }
  }

  // Save current state before generating new recommendation
  void _saveCurrentState() {
    _previousRestaurant = _currentRestaurant;
    _previousFoodItem = _currentFoodItem;
    _previousSelectedOption = _selectedOption;
    _previousSelectedPrice = _selectedPrice;
    _canUndo = true;
  }

  // Undo to previous recommendation
  void _undo() {
    if (_canUndo && _previousRestaurant != null && _previousFoodItem != null) {
      setState(() {
        _currentRestaurant = _previousRestaurant!;
        _currentFoodItem = _previousFoodItem!;
        _selectedOption = _previousSelectedOption;
        _selectedPrice = _previousSelectedPrice;
        _canUndo = false;
      });
    }
  }

  Future<void> _toggleNearbyMode(bool value) async {
    if (value) {
      setState(() => _isLoading = true);
      final position = await _locationService.getCurrentLocation();
      setState(() => _isLoading = false);

      if (position != null) {
        setState(() {
          _isNearbyMode = true;
          _userPosition = position;
          _generateRecommendation();
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not get location. Check permissions.'),
            ),
          );
          setState(() {
            _isNearbyMode = false;
            _userPosition = null;
          });
        }
      }
    } else {
      setState(() {
        _isNearbyMode = false;
        _userPosition = null;
        _distanceText = null;
        _generateRecommendation();
      });
    }
  }

  void _selectOption(String option) {
    setState(() {
      _selectedOption = option;
      _selectedPrice = _currentFoodItem.prices[option];
    });
  }

  // Show dialog to select price option when item has multiple prices
  Future<void> _showPriceSelectionDialog() async {
    final prices = _currentFoodItem.prices;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select ${_currentFoodItem.name} Size'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: prices.entries.map((entry) {
                return ListTile(
                  title: Text(entry.key),
                  trailing: Text('${entry.value.toStringAsFixed(2)} EGP'),
                  onTap: () {
                    setState(() {
                      _selectedOption = entry.key;
                      _selectedPrice = entry.value;
                    });
                    Navigator.of(context).pop();
                    _saveCurrentAndMore();
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Called when user taps "More from restaurant?"
  void _saveCurrentAndMore() {
    setState(() {
      // Save current recommendation
      _savedOrders.add({
        'restaurant': _currentRestaurant.name,
        'food': _currentFoodItem.name,
        'option': _selectedOption ?? '',
        'price': _selectedPrice ?? 0.0,
        'hotline': _currentRestaurant.hotline,
      });
      // Switch to same-restaurant mode and generate another recommendation from it
      _useSameRestaurant = true;
      _showExtraButtons = true;
      _generateRecommendation();
    });
  }

  // Start over: clear saved orders and pick a fresh restaurant
  void _startOver() {
    setState(() {
      _savedOrders.clear();
      _useSameRestaurant = false;
      _showExtraButtons = false;
      _canUndo = false; // Clear undo history
      _generateRecommendation();
    });
  }

  // Navigate to full order screen
  void _showFullOrder() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullOrderScreen(orders: _savedOrders),
      ),
    );
  }

  void _handleLike() {
    _likedItemsService.saveItem({
      'restaurant': _currentRestaurant.name,
      'food': _currentFoodItem.name,
      'image': _currentFoodItem.imageUrl,
      'hotline': _currentRestaurant.hotline,
    });

    setState(() {
      _showHeart = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _showHeart = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommendation'),
        actions: [
          Row(
            children: [
              const Text('Nearby', style: TextStyle(fontSize: 12)),
              Switch(
                value: _isNearbyMode,
                onChanged: _toggleNearbyMode,
                activeColor: Colors.green,
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: SlideTransition(
                    position: _swipeHintAnimation,
                    child: Dismissible(
                      key: ValueKey(
                        _currentFoodItem.name + _currentRestaurant.name,
                      ),
                      direction: DismissDirection.horizontal,
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          // Swipe right - add to order
                          if (_currentFoodItem.prices.length > 1 &&
                              _selectedOption == null) {
                            // Show dialog to select price
                            await _showPriceSelectionDialog();
                          } else {
                            // Single price or already selected, save directly
                            _saveCurrentState();
                            _saveCurrentAndMore();
                          }
                        } else {
                          // Swipe left - skip
                          _saveCurrentState();
                          setState(() {
                            _generateRecommendation();
                          });
                        }
                        return false; // Prevent actual dismissal
                      },
                      background: Container(
                        color: Colors.green,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20.0),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.thumb_up, color: Colors.white, size: 40),
                            Text(
                              'More from restaurant',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      secondaryBackground: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20.0),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.thumb_down,
                              color: Colors.white,
                              size: 40,
                            ),
                            Text(
                              'Nah, something else',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'You should eat:',
                                style: TextStyle(fontSize: 24),
                              ),
                              const SizedBox(height: 20),

                              // Display menu item image if available
                              if (_currentFoodItem.imageUrl != null &&
                                  _currentFoodItem.imageUrl!.isNotEmpty)
                                GestureDetector(
                                  onDoubleTap: _handleLike,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: CachedNetworkImage(
                                      imageUrl: _currentFoodItem.imageUrl!,
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        height: 200,
                                        color: Colors.grey[200],
                                        child: const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                            height: 200,
                                            color: Colors.grey[200],
                                            child: const Icon(
                                              Icons.broken_image,
                                              size: 50,
                                              color: Colors.grey,
                                            ),
                                          ),
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.fastfood,
                                      size: 80,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              if (_currentFoodItem.imageUrl != null &&
                                  _currentFoodItem.imageUrl!.isNotEmpty)
                                const SizedBox(height: 20),

                              // Clickable food item name
                              GestureDetector(
                                onDoubleTap: _handleLike,
                                child: Text(
                                  _currentFoodItem.name,
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepOrange,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Clickable restaurant name
                              GestureDetector(
                                onDoubleTap: _handleLike,
                                child: Text(
                                  'from ${_currentRestaurant.name}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                              if (_distanceText != null) ...[
                                const SizedBox(height: 5),
                                Text(
                                  _distanceText!,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),

                              // Option Buttons
                              if (_currentFoodItem.prices.length > 1)
                                Wrap(
                                  spacing: 10,
                                  children: _currentFoodItem.prices.keys.map((
                                    option,
                                  ) {
                                    final isSelected =
                                        _selectedOption == option;
                                    return ChoiceChip(
                                      label: Text(option),
                                      selected: isSelected,
                                      onSelected: (selected) {
                                        if (selected) _selectOption(option);
                                      },
                                    );
                                  }).toList(),
                                ),

                              const SizedBox(height: 20),

                              // Price Display
                              if (_selectedPrice != null)
                                Text(
                                  'Price: E£${_selectedPrice!.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                )
                              else if (_currentFoodItem.prices.length > 1)
                                const Text(
                                  'multiple prices available',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey,
                                  ),
                                ),

                              const SizedBox(height: 20),
                              const Text(
                                'double tap to add it to your loved list',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.arrow_back, color: Colors.grey),
                                  SizedBox(width: 5),
                                  Text(
                                    'Swipe Left to Skip',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  SizedBox(width: 20),
                                  Text(
                                    'Swipe Right to Add',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  SizedBox(width: 5),
                                  Icon(Icons.arrow_forward, color: Colors.grey),
                                ],
                              ),
                              // Extra buttons appear after first "More" press
                              if (_showExtraButtons) ...[
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ElevatedButton(
                                      onPressed: _startOver,
                                      child: const Text('Start over'),
                                    ),
                                    const SizedBox(width: 20),
                                    ElevatedButton(
                                      onPressed: _showFullOrder,
                                      child: const Text('The full order'),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Undo button
                if (_canUndo)
                  Positioned(
                    top: 20,
                    left: 20,
                    child: FloatingActionButton(
                      mini: true,
                      onPressed: _undo,
                      backgroundColor: Colors.orange,
                      child: const Icon(Icons.undo, color: Colors.white),
                    ),
                  ),

                if (_showHeart)
                  IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _showHeart ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 500),
                      child: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 100,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
