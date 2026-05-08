import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../main.dart'; // GlassCard, Colors

class NeonTipsCard extends StatefulWidget {
  const NeonTipsCard({super.key});

  @override
  State<NeonTipsCard> createState() => _NeonTipsCardState();
}

class _NeonTipsCardState extends State<NeonTipsCard> {
  String _tip = "Loading daily wisdom...";
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTip();
  }

  Future<void> _fetchTip() async {
    try {
      // Using a free advice API. Note: Not purely health specific, but good for "Daily Tips"
      // Fallback to local list if it fails or returns irrelevant text
      final res = await http.get(Uri.parse('https://api.adviceslip.com/advice'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _tip = data['slip']['advice'];
          _loading = false;
        });
      } else {
        throw Exception("Failed");
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _tip = "Drink at least 8 glasses of water today for optimal performance!";
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: neonCyan.withOpacity(0.2), // Outer glow
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: const [
                Icon(Icons.lightbulb_outline, color: Colors.amberAccent, size: 28),
                SizedBox(width: 12),
                Text(
                  "DAILY INSIGHT",
                  style: TextStyle(
                    color: neonCyan,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    fontSize: 12,
                    shadows: [
                      Shadow(color: neonCyan, blurRadius: 10)
                    ]
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _loading 
              ? const SizedBox(height: 40, child: Center(child: CircularProgressIndicator(color: neonCyan)))
              : Text(
                  "\"$_tip\"",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    height: 1.4
                  ),
                  textAlign: TextAlign.center,
                ),
          ],
        ),
      ),
    );
  }
}
