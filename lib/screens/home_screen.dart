import 'package:flutter/material.dart';
import '../models/conversion_category.dart';
import 'converter_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Конвертер")),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Card(
            color: const Color(0xFF1E1E1E),
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: Icon(category.icon, color: Colors.purpleAccent),
              title: Text(category.name,
                  style: const TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios,
                  color: Colors.purpleAccent),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConverterScreen(
                      title: category.name,
                      units: category.units,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
