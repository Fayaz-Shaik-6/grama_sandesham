// lib/screens/villager_login_screen.dart
import 'package:flutter/material.dart';
import 'otp_screen.dart';

class VillagerLoginScreen extends StatefulWidget {
  final String lang; // 'en' or 'te'

  const VillagerLoginScreen({
    super.key,
    this.lang = 'en',
  });

  @override
  State<VillagerLoginScreen> createState() => _VillagerLoginScreenState();
}

class _VillagerLoginScreenState extends State<VillagerLoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isLoading = false;

  bool get _isTelugu => widget.lang == 'te';

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _proceedToOtp() {
    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || ageText.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu ? 'దయచేసి అన్ని వివరాలు నమోదు చేయండి' : 'Please fill in all details',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'దయచేసి సరైన 10 అంకెల ఫోన్ నంబర్ ఇవ్వండి'
                : 'Enter a valid 10-digit phone number',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final age = int.tryParse(ageText);
    if (age == null || age < 1 || age > 120) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'దయచేసి సరైన వయస్సు ఇవ్వండి'
                : 'Please enter a valid age',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          phone: phone,
          lang: widget.lang,
          userType: 'villager',
          name: name,
          age: age,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A3A1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.people, size: 80, color: Color(0xFF4CAF50)),
            const SizedBox(height: 20),
            Text(
              _isTelugu ? 'గ్రామస్థుల లాగిన్' : 'Villager Login',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isTelugu
                  ? 'మీ పేరు, వయస్సు మరియు ఫోన్ నంబర్ ఇవ్వండి'
                  : 'Enter your name, age and phone number',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 32),

            // Name
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: _isTelugu ? 'పేరు' : 'Name',
                labelStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.person, color: Colors.white70),
                filled: true,
                fillColor: Colors.white12,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Age
            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              maxLength: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: _isTelugu ? 'వయస్సు' : 'Age',
                labelStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.cake, color: Colors.white70),
                filled: true,
                fillColor: Colors.white12,
                counterStyle: const TextStyle(color: Colors.white54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Phone
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: _isTelugu ? 'ఫోన్ నంబర్' : 'Phone Number',
                labelStyle: const TextStyle(color: Colors.white70),
                prefixText: '+91 ',
                prefixStyle: const TextStyle(color: Colors.white),
                filled: true,
                fillColor: Colors.white12,
                counterStyle: const TextStyle(color: Colors.white54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _isLoading ? null : _proceedToOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                _isTelugu ? 'OTP పంపించు' : 'Send OTP',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
