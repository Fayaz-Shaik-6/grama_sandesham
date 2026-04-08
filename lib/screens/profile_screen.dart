// lib/screens/profile_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final String phone;
  final String lang;
  final String userType;

  const ProfileScreen({
    super.key,
    required this.phone,
    required this.lang,
    required this.userType,
  });

  bool get _isTelugu => lang == 'te';
  bool get _isAgent => userType == 'agent';

  @override
  Widget build(BuildContext context) {
    final themeColor = _isAgent ? Colors.blue.shade700 : Colors.green.shade700;
    final collection = _isAgent ? 'agents' : 'villagers';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: Text(
          _isTelugu ? 'నా వివరాలు' : 'My Profile',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: themeColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection(collection).doc(phone).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Text(
                _isTelugu ? 'వివరాలు దొరకలేదు' : 'No profile found',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final name = data['name'] ?? '-';
          final displayPhone = data['phone'] ?? phone;
          final role = data['role'] ?? userType;
          final age = data['age']?.toString();
          final registeredAt = data['registeredAt']?.toString();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // Avatar
                CircleAvatar(
                  radius: 55,
                  backgroundColor: themeColor,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 44,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Name
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: themeColor,
                  ),
                ),
                const SizedBox(height: 4),

                // Role badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: themeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Info cards
                _infoTile(
                  icon: Icons.person,
                  label: _isTelugu ? 'పేరు' : 'Name',
                  value: name,
                  color: themeColor,
                ),
                _infoTile(
                  icon: Icons.phone,
                  label: _isTelugu ? 'ఫోన్ నంబర్' : 'Phone Number',
                  value: '+91 $displayPhone',
                  color: themeColor,
                ),
                if (!_isAgent && age != null)
                  _infoTile(
                    icon: Icons.cake,
                    label: _isTelugu ? 'వయసు' : 'Age',
                    value: age,
                    color: themeColor,
                  ),
                _infoTile(
                  icon: Icons.badge,
                  label: _isTelugu ? 'పాత్ర' : 'Role',
                  value: role[0].toUpperCase() + role.substring(1),
                  color: themeColor,
                ),
                if (!_isAgent && registeredAt != null)
                  _infoTile(
                    icon: Icons.calendar_today,
                    label: _isTelugu ? 'నమోదు తేదీ' : 'Registered On',
                    value: registeredAt.length >= 10
                        ? registeredAt.substring(0, 10)
                        : registeredAt,
                    color: themeColor,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
