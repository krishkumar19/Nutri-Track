import 'package:flutter/material.dart';
import '../main.dart'; // imports GlassCard, colors

class BMICard extends StatelessWidget {
  final double weight;
  final double height; // in cm

  const BMICard({
    super.key,
    required this.weight,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    // Avoid division by zero
    double bmi = 0;
    if (height > 0) {
      bmi = weight / ((height / 100) * (height / 100));
    }

    String category;
    Color categoryColor;
    if (bmi < 18.5) {
      category = "Underweight";
      categoryColor = Colors.blueAccent;
    } else if (bmi < 25) {
      category = "Normal Weight";
      categoryColor = Colors.greenAccent;
    } else if (bmi < 30) {
      category = "Overweight";
      categoryColor = Colors.orangeAccent;
    } else {
      category = "Obesity";
      categoryColor = Colors.redAccent;
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                "BODY MASS INDEX",
                style: TextStyle(
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
              Icon(Icons.monitor_weight_outlined, color: Colors.white54, size: 20),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bmi.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 36,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  "kg/m²",
                  style: const TextStyle(color: Colors.white38, fontSize: 14),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: categoryColor.withOpacity(0.5)),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: categoryColor, 
                    fontWeight: FontWeight.bold,
                    fontSize: 12
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // Simple visual gauge
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(
              children: [
                Expanded(flex: 18, child: Container(height: 6, color: Colors.blueAccent.withOpacity(0.5))),
                Expanded(flex: 7, child: Container(height: 6, color: Colors.greenAccent.withOpacity(0.5))),
                Expanded(flex: 5, child: Container(height: 6, color: Colors.orangeAccent.withOpacity(0.5))),
                Expanded(flex: 10, child: Container(height: 6, color: Colors.redAccent.withOpacity(0.5))),
              ],
            ),
          ),
          // Indicator logic can be complex, skipping exact arrow position to keep simple
        ],
      ),
    );
  }
}
