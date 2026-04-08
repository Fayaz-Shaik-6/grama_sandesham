// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import 'announcement_screen.dart' show AnnouncementScreen;
import 'government_screen.dart' show GovernmentScreen;
import 'chat_screen.dart' show ChatScreen;
import 'manage_agents_screen.dart' show ManageAgentsScreen;
import 'profile_screen.dart' show ProfileScreen; // ADDED

class DashboardScreen extends StatelessWidget {
  final String lang;
  final String userType;
  final String phone;
  final String name;
  final bool isSuperAdmin;

  const DashboardScreen({
    super.key,
    required this.lang,
    required this.userType,
    required this.phone,
    this.name = '',
    this.isSuperAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = strings[lang]!;
    final isAgent = userType == 'agent';

    final List<Widget> tiles = [
      _DashboardTile(
        icon: Icons.campaign,
        iconColor: Colors.red.shade700,
        bgColor: Colors.red.shade50,
        borderColor: Colors.red.shade200,
        title: lang == 'te' ? 'ప్రకటనలు 📢' : 'Announcement 📢',
        subtitle: lang == 'te'
            ? 'గ్రామ ప్రకటనలు చూడండి'
            : 'View village announcements',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AnnouncementScreen(
              lang: lang,
              userType: userType,
              phone: phone,
            ),
          ),
        ),
      ),

      _DashboardTile(
        icon: Icons.account_balance,
        iconColor: Colors.blue.shade700,
        bgColor: Colors.blue.shade50,
        borderColor: Colors.blue.shade200,
        title: lang == 'te' ? 'ప్రభుత్వం' : 'Government',
        subtitle: lang == 'te'
            ? 'ప్రభుత్వ వెబ్‌సైట్లు & పథకాలు'
            : 'Govt websites & schemes',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GovernmentScreen(lang: lang),
          ),
        ),
      ),

      _DashboardTile(
        icon: Icons.forum,
        iconColor: Colors.green.shade700,
        bgColor: Colors.green.shade50,
        borderColor: Colors.green.shade200,
        title: lang == 'te' ? 'మన ఊరి మాట' : 'Mana Oori Maata',
        subtitle: lang == 'te'
            ? 'గ్రామస్తులతో చాట్ చేయండి'
            : 'Chat with villagers',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              lang: lang,
              userType: userType,
              phone: phone,
              name: name,
            ),
          ),
        ),
      ),

      // ADDED — Profile tile for all users
      _DashboardTile(
        icon: Icons.person,
        iconColor: Colors.teal.shade700,
        bgColor: Colors.teal.shade50,
        borderColor: Colors.teal.shade200,
        title: lang == 'te' ? 'నా వివరాలు 👤' : 'My Profile 👤',
        subtitle: lang == 'te'
            ? 'మీ వ్యక్తిగత సమాచారం చూడండి'
            : 'View your personal details',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfileScreen(
              phone: phone,
              lang: lang,
              userType: userType,
            ),
          ),
        ),
      ),

      if (isSuperAdmin)
        _DashboardTile(
          icon: Icons.manage_accounts,
          iconColor: Colors.purple.shade700,
          bgColor: Colors.purple.shade50,
          borderColor: Colors.purple.shade200,
          title: lang == 'te' ? 'ఏజెంట్లను నిర్వహించు' : 'Manage Agents',
          subtitle: lang == 'te'
              ? 'ఏజెంట్లను జోడించండి లేదా తొలగించండి'
              : 'Add or remove agents',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ManageAgentsScreen(
                lang: lang,
                phone: phone,
              ),
            ),
          ),
        ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        title: Text(
          t['village']!,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          // ADDED — profile icon in appbar
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            tooltip: lang == 'te' ? 'నా వివరాలు' : 'My Profile',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreen(
                  phone: phone,
                  lang: lang,
                  userType: userType,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome banner
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  // ADDED — tappable avatar opens profile
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(
                          phone: phone,
                          lang: lang,
                          userType: userType,
                        ),
                      ),
                    ),
                    child: CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isAgent
                          ? (lang == 'te'
                          ? 'స్వాగతం, ${name.isNotEmpty ? name : 'ఏజెంట్'}!'
                          : 'Welcome, ${name.isNotEmpty ? name : 'Agent'}!')
                          : (lang == 'te'
                          ? 'స్వాగతం, ${name.isNotEmpty ? name : 'గ్రామవాసి'}!'
                          : 'Welcome, ${name.isNotEmpty ? name : 'Villager'}!'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSuperAdmin
                          ? Colors.purple.shade700
                          : isAgent
                          ? Colors.blue.shade700
                          : Colors.orange.shade700,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isSuperAdmin
                          ? (lang == 'te' ? 'సూపర్ అడ్మిన్' : 'SUPER ADMIN')
                          : isAgent
                          ? (lang == 'te' ? 'ఏజెంట్' : 'AGENT')
                          : (lang == 'te' ? 'గ్రామవాసి' : 'VILLAGER'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Expanded(
              child: ListView.separated(
                itemCount: tiles.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (_, index) => tiles[index],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('usertype');
    await prefs.remove('userphone');
    await prefs.remove('username');
    await prefs.remove('lang');
    await prefs.remove('isSuperAdmin');
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()),
            (route) => false,
      );
    }
  }
}

class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardTile({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: iconColor, size: 18),
          ],
        ),
      ),
    );
  }
}
