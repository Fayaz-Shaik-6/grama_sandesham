// lib/screens/otp_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  final String lang;
  final String userType;
  final String? name;
  final int? age;

  const OtpScreen({
    super.key,
    required this.phone,
    required this.lang,
    required this.userType,
    this.name,
    this.age,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _verificationId;
  bool _isLoading = true;
  bool _isVerifying = false;
  bool _codeSent = false;
  int _resendTimer = 60;

  bool get _isTelugu => widget.lang == 'te';
  bool get _isAgent => widget.userType == 'agent';

  @override
  void initState() {
    super.initState();
    _sendOtp();
    _startResendTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      if (_resendTimer == 0) return false;
      setState(() => _resendTimer--);
      return true;
    });
  }

  Future<void> _sendOtp() async {
    setState(() {
      _isLoading = true;
      _resendTimer = 60;
    });

    final phoneWithCode = '+91${widget.phone}';

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneWithCode,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _verifyAndLogin(credential);
      },
      verificationFailed: (FirebaseAuthException e) async {
        if (!mounted) return;
        setState(() => _isLoading = false);

        String msg =
        _isTelugu ? 'OTP పంపడంలో లోపం జరిగింది' : 'OTP sending failed';
        if (e.code == 'invalid-phone-number') {
          msg = _isTelugu ? 'తప్పు ఫోన్ నంబర్' : 'Invalid phone number';
        } else if (e.code == 'too-many-requests') {
          msg = _isTelugu
              ? 'చాలా ప్రయత్నాలు జరిగాయి, తర్వాత మళ్లీ ప్రయత్నించండి'
              : 'Too many requests. Try again later.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      },
      codeSent: (String verificationId, int? resendToken) async {
        if (!mounted) return;
        setState(() {
          _verificationId = verificationId;
          _isLoading = false;
          _codeSent = true;
        });
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'దయచేసి 6 అంకెల OTP నమోదు చేయండి'
                : 'Enter 6‑digit OTP',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (_verificationId == null) return;

    setState(() => _isVerifying = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );
      await _verifyAndLogin(credential);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isTelugu
                ? 'తప్పు OTP. మళ్లీ ప్రయత్నించండి'
                : 'Wrong OTP. Please try again',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _verifyAndLogin(PhoneAuthCredential credential) async {
    try {
      await _auth.signInWithCredential(credential);

      final phone = widget.phone;

      // ── Resolve display name ─────────────────────────────────────────
      // For agents: fetch name from Firestore agents collection
      // For villagers: use widget.name passed from login screen
      String resolvedName = widget.name?.trim() ?? '';

      if (resolvedName.isEmpty) {
        try {
          final collection =
          widget.userType == 'agent' ? 'agents' : 'villagers';
          final doc =
          await _firestore.collection(collection).doc(phone).get();
          if (doc.exists) {
            final data = doc.data() as Map<String, dynamic>;
            resolvedName = data['name']?.toString().trim() ?? '';
          }
        } catch (_) {}
      }

      // ── Save to SharedPreferences ────────────────────────────────────
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('usertype', widget.userType);
      await prefs.setString('userphone', phone);
      await prefs.setString('username', resolvedName); // ← saves name
      await prefs.setString('lang', widget.lang);

      // ── AGENT: read isSuperAdmin from Firestore ──────────────────────
      bool isSuperAdmin = false;
      if (widget.userType == 'agent') {
        final doc =
        await _firestore.collection('agents').doc(phone).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          isSuperAdmin = data['isSuperAdmin'] == true;
          // If name still empty, use Firestore name
          if (resolvedName.isEmpty) {
            resolvedName = data['name']?.toString().trim() ?? '';
          }
        }
        await prefs.setBool('isSuperAdmin', isSuperAdmin);
        await prefs.setString('username', resolvedName); // update again
      }

      // ── VILLAGER: create Firestore record if new ─────────────────────
      if (widget.userType == 'villager') {
        final doc =
        await _firestore.collection('villagers').doc(phone).get();
        if (!doc.exists) {
          await _firestore.collection('villagers').doc(phone).set({
            'name': resolvedName,
            'age': widget.age ?? 0,
            'phone': phone,
            'role': 'villager',
            'suspended': false,
            'registeredAt': DateTime.now().toIso8601String(),
          });
        } else {
          // If existing villager, fetch their saved name
          final data = doc.data() as Map<String, dynamic>;
          if (resolvedName.isEmpty) {
            resolvedName = data['name']?.toString().trim() ?? '';
            await prefs.setString('username', resolvedName);
          }
        }
      }

      if (!mounted) return;

      // ── Navigate to Dashboard with name ─────────────────────────────
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            lang: widget.lang,
            userType: widget.userType,
            phone: phone,
            name: resolvedName, // ← FIXED: passing name
            isSuperAdmin: isSuperAdmin,
          ),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor =
    _isAgent ? Colors.blue.shade700 : Colors.green.shade700;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _isTelugu ? 'OTP ధృవీకరణ' : 'OTP Verification',
        ),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 30),
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.sms, size: 60, color: themeColor),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                _isTelugu ? 'OTP ధృవీకరణ' : 'OTP Verification',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: themeColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                _isTelugu
                    ? '+91 ${widget.phone} కు OTP పంపబడింది'
                    : 'OTP sent to +91 ${widget.phone}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),
            if (_isLoading)
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: themeColor),
                    const SizedBox(height: 16),
                    Text(
                      _isTelugu
                          ? 'OTP పంపిస్తున్నాం...'
                          : 'Sending OTP...',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            else ...[
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 12,
                ),
                decoration: InputDecoration(
                  labelText:
                  _isTelugu ? 'OTP నమోదు చేయండి' : 'Enter OTP',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: themeColor, width: 2),
                  ),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: _isVerifying
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                      : Text(
                    _isTelugu ? 'OTP ధృవీకరించు' : 'Verify OTP',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: _resendTimer > 0
                    ? Text(
                  _isTelugu
                      ? '$_resendTimer సెకన్లలో మళ్లీ పంపించగలం'
                      : 'Resend OTP in $_resendTimer seconds',
                  style: TextStyle(color: Colors.grey.shade600),
                )
                    : TextButton(
                  onPressed: _sendOtp,
                  child: Text(
                    _isTelugu ? 'OTP మళ్లీ పంపించు' : 'Resend OTP',
                    style: TextStyle(
                      color: themeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
