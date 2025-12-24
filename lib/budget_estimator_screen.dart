import 'package:flutter/material.dart';
import 'dart:typed_data';

class BudgetEstimatorScreen extends StatelessWidget {
  final String roomType;
  final String style;
  final Uint8List? generatedImage;

  const BudgetEstimatorScreen({
    super.key,
    required this.roomType,
    required this.style,
    this.generatedImage,
  });

  int calculateBudget() {
    Map<String, int> roomTypeBase = {
      "Bedroom": 120000,
      "Living Room": 15000,
      "Kitchen": 20000,
      "Bathroom": 29000,
      "Office": 130000,
      "Kids Room": 10000,
      "Dining Room": 34000,
    };

    Map<String, int> styleCost = {
      "Modern": 50000,
      "Classic": 70000,
      "Minimalist": 13000,
      "Luxury": 120000,
      "Bohemian": 4000,
      "Scandinavian": 4500,
    };

    int base = roomTypeBase[roomType] ?? 100000;
    int styleExtra = styleCost[style] ?? 40000;

    return base + styleExtra;
  }

  @override
  Widget build(BuildContext context) {
    int totalBudget = calculateBudget();

    return Scaffold(
      backgroundColor: const Color(0xFFECEFEA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C4B1A),
        title: const Text(
          "Budget Estimator",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (generatedImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  generatedImage!,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Room Type: $roomType",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "Style: $style",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Divider(),

                  const SizedBox(height: 10),

                  Text(
                    "Estimated Budget:",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "PKR ${totalBudget.toString()}",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1C4B1A),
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
