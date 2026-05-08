import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart'; // Import for constants/GlassCard

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  String _blood = "O+";
  bool _isLoading = false;

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('artifacts').doc(appId)
          .collection('users').doc(uid)
          .collection('metrics').doc('profile')
          .set({
        'name': _nameCtrl.text.trim(),
        'age': int.parse(_ageCtrl.text),
        'weight': double.parse(_weightCtrl.text),
        'height': double.parse(_heightCtrl.text),
        'blood': _blood,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      if (mounted) {
        // Navigate to Main App replace replacement
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainNavigation())
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E095D), darkBg],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: GlassCard(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_add_alt_1, size: 60, color: neonCyan),
                    const SizedBox(height: 16),
                    const Text(
                      "Welcome to NutriTrack",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Text(
                      "Let's get to know you first.",
                      style: TextStyle(color: Colors.white60),
                    ),
                    const SizedBox(height: 30),
                    
                    _buildField("Your Name", _nameCtrl, Icons.person),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildField("Age", _ageCtrl, Icons.calendar_today, isNumber: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildDropdown()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildField("Weight (kg)", _weightCtrl, Icons.monitor_weight, isNumber: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildField("Height (cm)", _heightCtrl, Icons.height, isNumber: true)),
                      ],
                    ),
                    const SizedBox(height: 40),
                    
                    _isLoading 
                      ? const CircularProgressIndicator(color: neonPurple)
                      : ElevatedButton(
                          onPressed: _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: neonPurple,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 54),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text("Start Journey", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      validator: (v) => v!.isEmpty ? "Required" : null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: neonCyan),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: neonPurple),
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.black12,
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: _blood,
      dropdownColor: const Color(0xFF1A1A2E),
      style: const TextStyle(color: Colors.white),
      items: ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"]
          .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) => setState(() => _blood = v!),
      decoration: InputDecoration(
        labelText: "Blood Type",
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: const Icon(Icons.bloodtype, color: Colors.redAccent),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.black12,
      ),
    );
  }
}
