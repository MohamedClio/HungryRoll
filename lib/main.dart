import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HungryRollApp());
}

class HungryRollApp extends StatelessWidget {
  const HungryRollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hungry Roll',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
