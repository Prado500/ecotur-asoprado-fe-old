import 'package:flutter/material.dart';
import 'screens/catalog_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const EcoturApp());
}

class EcoturApp extends StatelessWidget {
  const EcoturApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecotur',
      debugShowCheckedModeBanner: false, // Quitamos la cinta roja de Debug
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: CatalogScreen(),
    );
  }
}