import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Main entry point of the Flutter application
void main() {
  runApp(const CoffeeShopApp());
}

// Root Widget configuration
class CoffeeShopApp extends StatelessWidget {
  const CoffeeShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Removes debug ribbon
      title: 'Coffee Shop',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        useMaterial3: true,
      ),
      home: const CoffeeListPage(), // Initial page to load
    );
  }
}

// Data model for Coffee items to map JSON data
class Coffee {
  final int id;
  final String name;
  final String description;
  final double price;
  final String image;

  Coffee({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
  });

  // Constructor to create Coffee object from JSON Map
  factory Coffee.fromJson(Map<String, dynamic> json) {
    return Coffee(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: double.parse(json['price'].toString()),
      image: json['image'],
    );
  }
}

// Stateful Widget for the Coffee List Page
class CoffeeListPage extends StatefulWidget {
  const CoffeeListPage({super.key});

  @override
  State<CoffeeListPage> createState() => _CoffeeListPageState();
}

// State management for CoffeeListPage
class _CoffeeListPageState extends State<CoffeeListPage> {
  late final String apiUrl; // Variable for backend API URL
  List<Coffee> coffeeItems = []; // List to store items fetched from backend
  double _totalPrice = 0.0; // Variable to track total price of shop actions

  @override
  void initState() {
    super.initState();
    apiUrl = _resolveApiUrl(); // Initialize API URL based on platform
    fetchCoffee(); // Load coffee items on startup
  }

  // Resolves the correct API URL depending on if it's Web, Android, or iOS
  String _resolveApiUrl() {
    if (kIsWeb) {
      return 'http://localhost:5000/coffeshop';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:5000/coffeshop'; // Special IP for Android Emulator
      case TargetPlatform.iOS:
        return 'http://127.0.0.1:5000/coffeshop';
      default:
        return 'http://localhost:5000/coffeshop';
    }
  }

  // Function to fetch data from the server (GET Request)
  Future<void> fetchCoffee() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          coffeeItems = data.map((json) => Coffee.fromJson(json)).toList();
        });
      }
    } catch (e) {
      debugPrint('Error fetching coffee: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar with title and trailing icons
      appBar: AppBar(
        title: const Text('Coffee Shop'),
        centerTitle: false,
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () {}),
        ],
      ),
      // Body displays the list of coffee items
      body: Column(
        children: [
          Expanded(
            child: coffeeItems.isEmpty
                ? const Center(child: Text('No coffee items available.'))
                : ListView.builder(
                    itemCount: coffeeItems.length,
                    itemBuilder: (context, index) {
                      final coffee = coffeeItems[index];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              // START of Card: Coffee Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  coffee.image,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.coffee, size: 50),
                                ),
                              ),
                              const SizedBox(width: 15),
                              // MIDDLE of Card: Name, Description, and Price
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      coffee.name,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      coffee.description,
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '\$${coffee.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.brown),
                                    ),
                                  ],
                                ),
                              ),
                              // END of Card: Shop Button and Non-functional Trash Icon
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _totalPrice += coffee.price;
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.brown,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Shop'),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.grey),
                                    onPressed: () {}, // No action on delete icon
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Total Part
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.brown[50],
              border: const Border(
                top: BorderSide(color: Colors.brown, width: 2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount:',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
                Text(
                  '\$${_totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
