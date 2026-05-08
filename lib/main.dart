import 'dart:convert';
import 'dart:async'; // For Timer/Streams
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Sensors & Permissions
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
// Analytics & Formatting
import 'dart:ui'; // For BackdropFilter
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import 'firebase_options.dart';

// --- NEW FEATURES ---
import 'screens/profile_setup_screen.dart';
import 'widgets/home_header.dart';
import 'widgets/bmi_card.dart';
import 'widgets/neon_tips_card.dart';

// --- VISUALS: NEON GLASS COMPONENTS ---
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double opacity;
  final double borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.opacity = 0.1,
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(opacity),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 1,
              )
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}


// --- GLOBAL APP CONFIG ---
const String geminiApiKey = "AIzaSyD5sa-dl1IsOadALcyZqZdjYeEc1v6pKbU";
const String appId = "nutritrack-ai-001";

// --- THEME: AURORA NEON ---
const Color neonPurple = Color(0xFF8B5CF6);
const Color neonCyan = Color(0xFF06B6D4);
const Color neonPink = Color(0xFFF472B6);
const Color darkBg = Color(0xFF050B14); // Deep Midnight
const Color surfaceColor = Colors.transparent; // We use Glass Cards now


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint("Firebase init failed: $e");
  }
  runApp(const NutriTrackApp());
}

class NutriTrackApp extends StatelessWidget {
  const NutriTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriTrack AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: darkBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: neonPurple,
          primary: neonPurple,
          secondary: neonCyan,
          surface: surfaceColor,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surfaceColor,
          indicatorColor: neonPurple.withOpacity(0.4),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: neonCyan, size: 30);
            }
            return const IconThemeData(color: Colors.white, size: 24);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(color: neonCyan, fontWeight: FontWeight.bold, fontSize: 13);
            }
            return const TextStyle(color: Colors.white, fontSize: 11);
          }),
        ),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
    );
  }
}

// --- AUTH WRAPPER ---
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        
        if (snapshot.hasData) {
          final User user = snapshot.data!;
          // Check if profile exists
          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('artifacts').doc(appId)
                .collection('users').doc(user.uid)
                .collection('metrics').doc('profile')
                .snapshots(),
            builder: (context, profileSnap) {
              if (profileSnap.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator(color: neonPurple)));
              }
              
              if (!profileSnap.hasData || !profileSnap.data!.exists) {
                return const ProfileSetupScreen();
              }
              
              return const MainNavigation();
            },
          );
        }
        
        return const LoginPage();
      },
    );
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0xFF2E095D), darkBg], // Deep Violet -> Dark
                  center: Alignment.topCenter,
                  radius: 1.2,
                ),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: GlassCard( // Using GlassCard
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome, size: 80, color: neonCyan),
                    const SizedBox(height: 20),
                    const Text("NutriTrack AI", 
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)
                    ),
                    const Text("AI Vision for your Diet", style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 50),
                    ElevatedButton(
                      onPressed: () => FirebaseAuth.instance.signInAnonymously(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: neonPurple,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: const Text("Enter Dashboard", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- MAIN NAVIGATION ---
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  final List<Widget> _screens = [
    const DashboardScreen(),
    const ScanScreen(),
    const SuggestionsScreen(),
    const BurnScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.camera_outlined), selectedIcon: Icon(Icons.camera), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.restaurant_outlined), selectedIcon: Icon(Icons.restaurant), label: 'Meals'),
          NavigationDestination(icon: Icon(Icons.fitness_center_outlined), selectedIcon: Icon(Icons.fitness_center), label: 'Active'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// --- DASHBOARD (HOME) ---
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    final date = DateTime.now().toIso8601String().split('T')[0];

    return Scaffold(
      extendBodyBehindAppBar: true, 
      body: Stack(
        children: [
          // Global Background
          Positioned.fill(
             child: Container(
               decoration: const BoxDecoration(
                 gradient: LinearGradient(
                   begin: Alignment.topLeft,
                   end: Alignment.bottomRight,
                   colors: [Color(0xFF1A1A2E), darkBg, Color(0xFF0D0D15)],
                 ),
               ),
             ),
          ),
          
          // Fetch Profile Data for Header & BMI
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('artifacts').doc(appId)
                .collection('users').doc(uid).collection('metrics').doc('profile')
                .snapshots(),
            builder: (context, profileSnap) {
              String name = "User";
              double weight = 0;
              double height = 0;
              
              if (profileSnap.hasData && profileSnap.data!.exists) {
                final d = profileSnap.data!;
                name = d['name'] ?? "User";
                weight = (d['weight'] ?? 0).toDouble();
                height = (d['height'] ?? 0).toDouble();
              }

              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 80, // Reduced height since we put greeting in body
                    floating: true,
                    pinned: false, // SCROLLS AWAY
                    backgroundColor: Colors.transparent,
                    flexibleSpace: FlexibleSpaceBar(
                      background: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: Container(color: darkBg.withOpacity(0.5)),
                      ),
                      title: const Text("Your Pulse", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      centerTitle: false,
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // 1. Dynamic Greeting
                        HomeHeader(userName: name, streakDays: 0), // Streak logic can be improved later
                        
                        // 2. BMI Card
                        if (weight > 0 && height > 0) ...[
                          BMICard(weight: weight, height: height),
                          const SizedBox(height: 20),
                        ],

                        // 3. Neon Daily Tip
                        const NeonTipsCard(),
                        const SizedBox(height: 20),

                        // Existing Widgets
                        _buildMainStatCard(uid, date),
                        const SizedBox(height: 20),
                        _buildMacroRow(uid, date),
                        const SizedBox(height: 20),
                        _buildActivitySummary(uid, date),
                        const SizedBox(height: 20),
                        const Text("Weekly Trends", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 10),
                        _buildWeeklyChart(uid),
                        const SizedBox(height: 20),
                        _buildHydrationTracker(uid, date),
                        const SizedBox(height: 30),
                        const Text("Today's Timeline", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 10),
                        _buildLogList(uid, date),
                        
                        const SizedBox(height: 80), // Bottom padding
                      ]),
                    ),
                  ),
                ],
              );
            }
          ),
        ],
      ),
    );
  }

  // --- WEEKLY CHART ---
  Widget _buildWeeklyChart(String uid) {
    final DateTime now = DateTime.now();
    final String startDate = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 6)));

    // OPTIMIZATION: Fetch from 'daily_summaries' (7 docs) instead of 'logs' (possibly hundreds)
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid).collection('daily_summaries')
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: startDate)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));

        Map<int, double> weeklyData = {};
        for (int i = 6; i >= 0; i--) weeklyData[i] = 0.0;

        for (var doc in snapshot.data!.docs) {
          final dateStr = doc.id;
          final data = doc.data() as Map<String, dynamic>;
          final cals = (data['calories'] ?? 0).toDouble();
          
          try {
             DateTime logDate = DateTime.parse(dateStr);
             int diff = now.difference(logDate).inDays;
             if (diff >= 0 && diff < 7) {
               weeklyData[6 - diff] = cals;
             }
          } catch (e) {
            // Ignore parse errors
          }
        }

        return GlassCard(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 3000,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem('${rod.toY.toInt()} kcal', const TextStyle(color: Colors.white, fontWeight: FontWeight.bold));
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        DateTime date = now.subtract(Duration(days: 6 - value.toInt()));
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(DateFormat('E').format(date).substring(0, 1), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: weeklyData.entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value,
                        color: e.value > 2400 ? Colors.amberAccent : neonCyan,
                        width: 12,
                        borderRadius: BorderRadius.circular(4),
                        backDrawRodData: BackgroundBarChartRodData(show: true, toY: 3000, color: Colors.white10),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivitySummary(String uid, String date) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid).collection('metrics').doc('activity_$date')
          .snapshots(),
      builder: (context, snapshot) {
        int steps = 0;
        int burned = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          steps = snapshot.data!['steps'] ?? 0;
          burned = snapshot.data!['calories'] ?? 0;
        }
        return GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.directions_run, color: Colors.orange, size: 28),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Activity", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                    Text("$steps steps • $burned kcal burned", style: const TextStyle(fontSize: 13, color: Colors.white60)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white30)
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainStatCard(String uid, String date) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid).collection('logs')
          .where('date', isEqualTo: date)
          .snapshots(),
      builder: (context, snapshot) {
        double consumed = 0;
        if (snapshot.hasData) {
          for (var d in snapshot.data!.docs) {
            consumed += (d['calories'] as num).toDouble();
          }
        }
        
        const double dailyGoal = 2400;
        final bool isOverLimit = consumed > dailyGoal;

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [neonPurple, neonPink]),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [BoxShadow(color: neonPurple.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("CALORIES CONSUMED", style: TextStyle(color: Colors.white, letterSpacing: 1.5, fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("${consumed.toInt()} / ${dailyGoal.toInt()}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Icon(Icons.flash_on, color: Colors.white, size: 28),
                ],
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (consumed / dailyGoal).clamp(0.0, 1.0),
                  minHeight: 12,
                  backgroundColor: Colors.white24,
                  color: isOverLimit ? Colors.amberAccent : Colors.white,
                ),
              ),
              if (isOverLimit)
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Row(
                    children: const [
                      Icon(Icons.warning_amber_rounded, color: Colors.amberAccent, size: 20),
                      SizedBox(width: 8),
                      Text("Warning: Daily Calorie Limit Exceeded!", style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMacroRow(String uid, String date) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid).collection('logs')
          .where('date', isEqualTo: date)
          .snapshots(),
      builder: (context, snapshot) {
        double p = 0, c = 0, f = 0;
        if (snapshot.hasData) {
          for (var d in snapshot.data!.docs) {
            Map data = d.data() as Map;
            p += (data['protein'] ?? 0).toDouble();
            c += (data['carbs'] ?? 0).toDouble();
            f += (data['fats'] ?? 0).toDouble();
          }
        }
        return Row(
          children: [
            _macroItem("Prot", "${p.toInt()}g", neonPink),
            const SizedBox(width: 12),
            _macroItem("Carb", "${c.toInt()}g", neonCyan),
            const SizedBox(width: 12),
            _macroItem("Fat", "${f.toInt()}g", Colors.orangeAccent),
          ],
        );
      },
    );
  }

  Widget _macroItem(String label, String val, Color color) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildHydrationTracker(String uid, String date) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid).collection('metrics').doc('water_$date')
          .snapshots(),
      builder: (context, snapshot) {
        int count = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          count = snapshot.data!['count'] ?? 0;
        }
        return GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.local_drink, color: Colors.blueAccent, size: 30),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Hydration", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                    Text("$count / 8 glasses today", style: const TextStyle(fontSize: 13, color: Colors.white60)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  if (count > 0) {
                    FirebaseFirestore.instance
                        .collection('artifacts').doc(appId)
                        .collection('users').doc(uid).collection('metrics').doc('water_$date')
                        .set({'count': count - 1}, SetOptions(merge: true));
                  }
                },
                icon: const Icon(Icons.remove_circle_outline, color: Colors.white38, size: 28),
              ),
              IconButton(
                onPressed: () {
                  FirebaseFirestore.instance
                      .collection('artifacts').doc(appId)
                      .collection('users').doc(uid).collection('metrics').doc('water_$date')
                      .set({'count': count + 1}, SetOptions(merge: true));
                },
                icon: const Icon(Icons.add_circle, color: Colors.blueAccent, size: 32),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLogList(String uid, String date) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid).collection('logs')
          .where('date', isEqualTo: date)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Padding(padding: EdgeInsets.all(40), child: Text("No meals logged yet today", style: TextStyle(color: Colors.white38))));
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, i) {
            var d = snapshot.data!.docs[i];
            return Card(
              color: surfaceColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: neonCyan.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.restaurant, color: neonCyan, size: 24),
                ),
                title: Text(d['food_name'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                subtitle: Text("${d['calories']} kcal", style: const TextStyle(color: Colors.white60)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                    onPressed: () async {
                      // OPTIMIZED DELETE: Update the aggregation document
                      final cals = (d['calories'] as num).toDouble();
                      final p = (d['protein'] ?? 0).toDouble();
                      final c = (d['carbs'] ?? 0).toDouble();
                      final f = (d['fats'] ?? 0).toDouble();

                      // 1. Decrement aggregation
                      FirebaseFirestore.instance
                          .collection('artifacts').doc(appId)
                          .collection('users').doc(uid).collection('daily_summaries').doc(date)
                          .set({
                            'calories': FieldValue.increment(-cals),
                            'protein': FieldValue.increment(-p),
                            'carbs': FieldValue.increment(-c),
                            'fats': FieldValue.increment(-f),
                          }, SetOptions(merge: true));

                      // 2. Delete the specific log
                      await FirebaseFirestore.instance
                          .collection('artifacts').doc(appId)
                          .collection('users').doc(uid).collection('logs')
                          .doc(d.id)
                          .delete();
                    },
                  ),
              ),
            );
          },
        );
      },
    );
  }
}

// --- SCAN SCREEN (GEMINI AI INTEGRATION) ---
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _loading = false;
  bool _showSuccess = false;
  Map<String, dynamic>? _result;

  Future<void> _scan(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null) return;
    
    setState(() {
      _loading = true;
      _result = null;
      _showSuccess = false;
    });
    
    try {
      final bytes = await file.readAsBytes();
      final base64 = base64Encode(bytes);
      
      const prompt = """
        Analyze this food image. 
        Calculate nutritional value for the visible portion.
        Return ONLY JSON: { "food_name": "Name", "calories": 000, "protein": 0, "carbs": 0, "fats": 0 }
      """;

      final res = await http.post(
        Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-09-2025:generateContent?key=$geminiApiKey"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [{"parts": [{"text": prompt}, {"inlineData": {"mimeType": "image/png", "data": base64}}]}],
          "generationConfig": {"responseMimeType": "application/json", "temperature": 0.2}
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final String text = data['candidates'][0]['content']['parts'][0]['text'];
        setState(() => _result = jsonDecode(text));
      } else {
        throw Exception("Scan failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not identify food. Try again.")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Food Scanner", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: darkBg,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_loading) ...[
              const CircularProgressIndicator(color: neonCyan),
              const SizedBox(height: 30),
              const Text("Gemini is analyzing your plate...", style: TextStyle(fontSize: 18, color: Colors.white70, fontWeight: FontWeight.w500)),
            ] else if (_showSuccess) ...[
              const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 100),
              const SizedBox(height: 20),
              const Text("Meal Added!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => setState(() => _showSuccess = false),
                child: const Text("Scan Another"),
              )
            ] else if (_result != null) ...[
              _buildResultCard(),
            ] else ...[
              _buildStartUI(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStartUI() {
    return Column(
      children: [
        const Icon(Icons.camera_enhance_outlined, size: 100, color: Colors.white24),
        const SizedBox(height: 32),
        const Text("Identify & Track", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 12),
        const Text("Snap a photo of your meal to instantly\nlog nutrition facts to your pulse.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, height: 1.5)),
        const SizedBox(height: 50),
        ElevatedButton.icon(
          onPressed: () => _scan(ImageSource.camera), 
          icon: const Icon(Icons.camera_alt),
          label: const Text("Capture Meal"),
          style: ElevatedButton.styleFrom(
            backgroundColor: neonPurple,
            foregroundColor: Colors.white,
            minimumSize: const Size(240, 64),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 8,
          ),
        ),
        const SizedBox(height: 20),
        TextButton.icon(
          onPressed: () => _scan(ImageSource.gallery), 
          icon: const Icon(Icons.photo_library),
          label: const Text("Pick from Gallery"),
          style: TextButton.styleFrom(foregroundColor: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    return Card(
      color: surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      elevation: 10,
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Text(_result!['food_name'].toUpperCase(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: neonCyan, letterSpacing: 1.2)),
            const Divider(height: 40, color: Colors.white12, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _macroDetail("Calories", "${_result!['calories']}"),
                _macroDetail("Protein", "${_result!['protein']}g"),
                _macroDetail("Carbs", "${_result!['carbs']}g"),
              ],
            ),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _result = null), style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white24)), child: const Text("Discard", style: TextStyle(color: Colors.white70)))),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveToFirestore,
                    style: ElevatedButton.styleFrom(backgroundColor: neonPurple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)),
                    child: const Text("Log Meal", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _macroDetail(String l, String v) => Column(children: [Text(v, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)), const SizedBox(height: 5), Text(l, style: const TextStyle(fontSize: 12, color: Colors.white54, fontWeight: FontWeight.w500))]);

  // OPTIMIZATION: Helper to update daily aggregation
  Future<void> _updateDailySummary(String uid, String date, Map<String, dynamic> delta) async {
    final ref = FirebaseFirestore.instance
        .collection('artifacts').doc(appId)
        .collection('users').doc(uid).collection('daily_summaries').doc(date);
    
    await ref.set({
      'calories': FieldValue.increment(delta['calories'] ?? 0),
      'protein': FieldValue.increment(delta['protein'] ?? 0),
      'carbs': FieldValue.increment(delta['carbs'] ?? 0),
      'fats': FieldValue.increment(delta['fats'] ?? 0),
    }, SetOptions(merge: true));
  }

  Future<void> _saveToFirestore() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    final date = DateTime.now().toIso8601String().split('T')[0];

    try {
      // 1. Add detailed log
      await FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid).collection('logs')
          .add({
            ..._result!, 
            'date': date, 
            'timestamp': FieldValue.serverTimestamp()
          });
      
      // 2. Update aggregation for fast charts
      await _updateDailySummary(uid, date, _result!);

      setState(() {
        _result = null;
        _showSuccess = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error saving log.")));
    }
  }
}

// --- MEAL SUGGESTIONS SCREEN ---
class SuggestionsScreen extends StatefulWidget {
  const SuggestionsScreen({super.key});

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  bool _loading = false;
  List<dynamic> _mealPlan = [];

  Future<void> _generatePlan() async {
    setState(() => _loading = true);

    try {
      const prompt = """
        Generate a healthy daily meal plan including both foods and drinks.
        Provide 5-6 items spaced throughout the day with specific times.
        Return ONLY a JSON array with this structure:
        [
          {"time": "08:00 AM", "item": "Green Tea & Oats", "calories": 250, "type": "food"},
          {"time": "10:30 AM", "item": "Protein Shake", "calories": 180, "type": "drink"}
        ]
      """;

      final res = await http.post(
        Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-09-2025:generateContent?key=$geminiApiKey"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [{"parts": [{"text": prompt}]}],
          "generationConfig": {"responseMimeType": "application/json"}
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final content = data['candidates'][0]['content']['parts'][0]['text'];
        setState(() => _mealPlan = jsonDecode(content));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to generate plan. Try again.")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Meal Plan", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: darkBg,
        elevation: 0,
      ),
      body: _mealPlan.isEmpty && !_loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.restaurant_menu, size: 80, color: Colors.white24),
                  const SizedBox(height: 20),
                  const Text("No Plan Generated Yet", style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    onPressed: _generatePlan,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text("Generate with AI"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: neonPurple,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(200, 50),
                    ),
                  ),
                ],
              ),
            )
          : _loading
              ? const Center(child: CircularProgressIndicator(color: neonCyan))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _mealPlan.length,
                  itemBuilder: (ctx, i) {
                    final item = _mealPlan[i];
                    final isDrink = item['type'] == 'drink';
                    return Card(
                      color: surfaceColor,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: isDrink ? Colors.blue.withOpacity(0.2) : neonPink.withOpacity(0.2),
                          child: Icon(isDrink ? Icons.local_cafe : Icons.restaurant, color: isDrink ? Colors.blueAccent : neonPink),
                        ),
                        title: Text(item['item'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        subtitle: Text(item['time'], style: const TextStyle(color: Colors.white54)),
                        trailing: Text("${item['calories']} kcal", style: const TextStyle(fontWeight: FontWeight.bold, color: neonCyan, fontSize: 16)),
                      ),
                    );
                  },
                ),
      floatingActionButton: _mealPlan.isNotEmpty 
        ? FloatingActionButton(
            onPressed: _generatePlan,
            backgroundColor: neonPurple,
            child: const Icon(Icons.refresh, color: Colors.white),
          )
        : null,
    );
  }
}

// --- ACTIVITY / BURN SCREEN (LIVE SENSOR DATA) ---
class BurnScreen extends StatefulWidget {
  const BurnScreen({super.key});

  @override
  State<BurnScreen> createState() => _BurnScreenState();
}

class _BurnScreenState extends State<BurnScreen> {
  StreamSubscription<StepCount>? _stepSubscription;
  String _status = 'Stopped';
  bool _isTracking = false;
  bool _isSimulating = false; // New simulation state
  Timer? _simTimer;           // New simulation timer
  int _initialSteps = -1; // To calculate steps in current session
  int _sessionSteps = 0;
  int _sessionCalories = 0;

  @override
  void initState() {
    super.initState();
  }


  void _toggleSimulation() {
    if (_isSimulating) {
      // Stop Simulation
      _simTimer?.cancel();
      _saveActivitySession();
      setState(() {
        _isSimulating = false;
        _status = 'Stopped';
      });
    } else {
      // Start Simulation
      if (_isTracking) _toggleTracking(); // Stop real tracking if active
      
      setState(() {
        _isSimulating = true;
        _status = 'Simulating...';
        _sessionSteps = 0;
        _sessionCalories = 0;
      });

      _simTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
        if (mounted) {
          setState(() {
            _sessionSteps += 2; // Simulate 2 steps per tick
            _sessionCalories = (_sessionSteps * 0.045).toInt();
          });
        }
      });
    }
  }

  void _toggleTracking() async {
    if (_isTracking) {
      // Stop Tracking
      _stepSubscription?.cancel();
      _saveActivitySession();
      setState(() {
        _isTracking = false;
        _status = 'Paused';
      });
    } else {
      // Start Tracking
      bool granted = await _checkPermission();
      if (!granted) {
         if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Permission required to count steps.")));
         return;
      }

      _stepSubscription = Pedometer.stepCountStream.listen(
        _onStepCount,
        onError: (error) => debugPrint("Step Error: $error"),
      );

      setState(() {
        _isTracking = true;
        _status = 'Tracking...';
        // We reset the session count, but wait for first event to set baseline
        _initialSteps = -1; 
      });
    }
  }

  void _onStepCount(StepCount event) {
    setState(() {
      // The pedometer returns cumulative steps since boot.
      // We assume the first event received is our "zero" point for this session.
      if (_initialSteps == -1) {
        _initialSteps = event.steps;
      }
      
      // Calculate steps taken SINCE start button was pressed
      int stepsSinceStart = event.steps - _initialSteps;
      
      // Handle potential reboot edge cases
      if (stepsSinceStart < 0) {
        _initialSteps = event.steps;
        stepsSinceStart = 0;
      }

      _sessionSteps = stepsSinceStart;
      _sessionCalories = (_sessionSteps * 0.045).toInt(); // Approx 0.045 kcal per step
    });
  }

  Future<bool> _checkPermission() async {
    // Request ACTIVITY_RECOGNITION permission
    var status = await Permission.activityRecognition.status;
    if (status.isDenied) {
      status = await Permission.activityRecognition.request();
    }
    return status.isGranted;
  }

  Future<void> _saveActivitySession() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    final date = DateTime.now().toIso8601String().split('T')[0];
    
    // 1. Get current daily total from Firestore
    final docRef = FirebaseFirestore.instance
        .collection('artifacts').doc(appId)
        .collection('users').doc(uid).collection('metrics').doc('activity_$date');
    
    final snapshot = await docRef.get();
    int existingSteps = 0;
    int existingCals = 0;
    
    if (snapshot.exists) {
      existingSteps = snapshot.data()!['steps'] ?? 0;
      existingCals = snapshot.data()!['calories'] ?? 0;
    }

    // 2. Add current session data
    await docRef.set({
      'steps': existingSteps + _sessionSteps,
      'calories': existingCals + _sessionCalories
    }, SetOptions(merge: true));

    // 3. Reset local session display (optional, depending on UX preference)
    // setState(() { _sessionSteps = 0; _sessionCalories = 0; });

    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Workout Synced!")));
  }

  @override
  void dispose() {
    _stepSubscription?.cancel();
    _simTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Active Zone", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: darkBg,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _isTracking ? Colors.orange : Colors.grey.withOpacity(0.3), width: 6),
                boxShadow: _isTracking ? [BoxShadow(color: Colors.orange.withOpacity(0.4), blurRadius: 40)] : [],
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.directions_run, size: 60, color: _isTracking ? Colors.orange : Colors.grey),
                    const SizedBox(height: 10),
                    Text("$_sessionSteps", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                    const Text("Steps", style: TextStyle(color: Colors.white54, fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _statCard("Calories", "$_sessionCalories", Icons.local_fire_department, Colors.redAccent),
                const SizedBox(width: 20),
                _statCard("Distance", "${(_sessionSteps * 0.00076).toStringAsFixed(2)} km", Icons.map, Colors.blueAccent),
              ],
            ),
            const SizedBox(height: 60),
            ElevatedButton.icon(
              onPressed: _toggleTracking,
              icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
              label: Text(_isTracking ? "Stop & Sync" : "Start Run"),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isTracking ? Colors.redAccent : neonPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(220, 60),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 20),
            // SIMULATION BUTTON
            TextButton.icon(
              onPressed: _toggleSimulation,
              icon: Icon(_isSimulating ? Icons.stop_circle_outlined : Icons.directions_walk),
              label: Text(_isSimulating ? "Stop Simulation" : "Simulate Run (Test)"),
              style: TextButton.styleFrom(
                foregroundColor: _isSimulating ? Colors.redAccent : Colors.white70,
              ),
            ),
            const SizedBox(height: 10),
            if (!_isTracking)
              const Text("Press Start to track real steps", style: TextStyle(color: Colors.white30)),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54)),
        ],
      ),
    );
  }
}

// --- PROFILE SECTION ---
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  String _blood = "O+";
  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';

    return Scaffold(
      extendBodyBehindAppBar: true, // Make body go behind AppBar
      appBar: AppBar(
        title: const Text("Profile & Settings", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(color: surfaceColor.withOpacity(0.5), shape: BoxShape.circle),
            child: IconButton(
              icon: Icon(_isEditing ? Icons.check : Icons.edit, color: neonCyan),
              onPressed: () async {
                if (_isEditing) {
                  await FirebaseFirestore.instance
                      .collection('artifacts').doc(appId)
                      .collection('users').doc(uid).collection('metrics').doc('profile')
                      .set({
                    'name': _nameCtrl.text,
                    'age': int.tryParse(_ageCtrl.text) ?? 0,
                    'weight': double.tryParse(_weightCtrl.text) ?? 0,
                    'height': double.tryParse(_heightCtrl.text) ?? 0,
                    'blood': _blood,
                  }, SetOptions(merge: true));
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Synced!")));
                }
                setState(() => _isEditing = !_isEditing);
              },
            ),
          )
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('artifacts').doc(appId)
            .collection('users').doc(uid).collection('metrics').doc('profile')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.exists && !_isEditing) {
            var d = snapshot.data!;
            _nameCtrl.text = d['name'] ?? "";
            _ageCtrl.text = (d['age'] ?? 0).toString();
            _weightCtrl.text = (d['weight'] ?? 0).toString();
            _heightCtrl.text = (d['height'] ?? 0).toString();
            _blood = d['blood'] ?? "O+";
          }

          return SingleChildScrollView(
            padding: EdgeInsets.zero, // Handle padding inside
            child: Column(
              children: [
                // Header Background
                Container(
                  padding: const EdgeInsets.only(top: 110, bottom: 40),
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [neonPurple, Color(0xFF4C1D95)], // Darker purple end
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: neonCyan, width: 2)),
                        child: const CircleAvatar(radius: 50, backgroundColor: surfaceColor, child: Icon(Icons.person, size: 60, color: Colors.white)),
                      ),
                      const SizedBox(height: 15),
                      _isEditing
                          ? SizedBox(
                              width: 200,
                              child: TextField(
                                controller: _nameCtrl,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                                decoration: const InputDecoration(hintText: "Enter Name", hintStyle: TextStyle(color: Colors.white54), border: InputBorder.none),
                              ),
                            )
                          : Text(
                              _nameCtrl.text.isEmpty ? "Guest User" : _nameCtrl.text,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                      const Text("Pro Member", style: TextStyle(color: neonCyan, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Personal Stats", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(child: _buildField("Age", _ageCtrl, Icons.cake, type: TextInputType.number)),
                          const SizedBox(width: 15),
                          Expanded(child: _buildBloodDropdown()),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(child: _buildField("Weight (kg)", _weightCtrl, Icons.monitor_weight, type: TextInputType.number)),
                          const SizedBox(width: 15),
                          Expanded(child: _buildField("Height (cm)", _heightCtrl, Icons.height, type: TextInputType.number)),
                        ],
                      ),
                      
                      const SizedBox(height: 30),
                      const Text("Account", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 15),
                      
                      Card(
                        color: surfaceColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                          leading: const Icon(Icons.settings, color: Colors.white70),
                          title: const Text("Settings", style: TextStyle(color: Colors.white)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.white30),
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        icon: const Icon(Icons.logout),
                        label: const Text("Sign Out"),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 54),
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Modified to be flexible for Row
  Widget _buildBloodDropdown() {
    return Container(
      height: 80, // Match height of fields roughly
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Blood Type", style: TextStyle(fontSize: 11, color: Colors.white54, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          _isEditing 
            ? DropdownButton<String>(
                value: _blood,
                isDense: true,
                isExpanded: true,
                underline: Container(),
                dropdownColor: surfaceColor,
                items: ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _blood = v!),
              )
            : Text(_blood, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
        ],
      ),
    );
  }

  // Modified to look better in grid
  Widget _buildField(String label, TextEditingController ctrl, IconData icon, {TextInputType type = TextInputType.text}) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: neonCyan, size: 14),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.white54, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          _isEditing 
            ? SizedBox(
                height: 30,
                child: TextField(
                  controller: ctrl, 
                  keyboardType: type, 
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), 
                  decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.zero)
                ),
              )
            : Text(ctrl.text.isEmpty ? "--" : ctrl.text, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
        ],
      ),
    );
  }
}