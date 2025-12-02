import 'package:flutter/material.dart';
import '../services/liked_items_service.dart';

class LikedItemsScreen extends StatefulWidget {
  const LikedItemsScreen({super.key});

  @override
  State<LikedItemsScreen> createState() => _LikedItemsScreenState();
}

class _LikedItemsScreenState extends State<LikedItemsScreen> {
  final LikedItemsService _likedItemsService = LikedItemsService();
  List<Map<String, dynamic>> _likedItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLikedItems();
  }

  Future<void> _loadLikedItems() async {
    final items = await _likedItemsService.getLikedItems();
    if (mounted) {
      setState(() {
        _likedItems = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteItem(Map<String, dynamic> item) async {
    await _likedItemsService.deleteItem(item);
    _loadLikedItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liked Items')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _likedItems.isEmpty
          ? const Center(
              child: Text(
                'No liked items yet!',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: _likedItems.length,
              itemBuilder: (context, index) {
                final item = _likedItems[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: item['image'] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item['image'],
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.fastfood, size: 40),
                            ),
                          )
                        : const Icon(Icons.fastfood, size: 40),
                    title: Text(
                      item['food'] ?? 'Unknown Food',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(item['restaurant'] ?? 'Unknown Restaurant'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteItem(item),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
