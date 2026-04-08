// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/agent_login_screen.dart';
import 'screens/villager_login_screen.dart';
import 'screens/dashboard_screen.dart' show DashboardScreen;

/// Translation map
final Map<String, Map<String, String>> strings = {
  'en': {
    'welcome': 'Welcome to Grama Sandesham',
    'village': 'TAKKELLAPADU',
    'agent': 'AGENT',
    'villager': 'VILLAGER',
    'english': 'English',
    'telugu': 'తెలుగు',
    'choose_role': 'Choose Your Role',
  },
  'te': {
    'welcome': 'గ్రామ సందేశానికి స్వాగతం',
    'village': 'టక్కెల్లపాడు',
    'agent': 'ఏజెంట్',
    'villager': 'గ్రామవాసి',
    'english': 'ఇంగ్లీష్',
    'telugu': 'తెలుగు',
    'choose_role': 'మీ పాత్రను ఎంచుకోండి',
  },
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();

  final savedLang = prefs.getString('lang');
  final savedUserType = prefs.getString('usertype');   // ← fixed key
  final savedPhone = prefs.getString('userphone');     // ← fixed key
  final savedName = prefs.getString('username') ?? ''; // ← ADDED
  final savedIsSuperAdmin = prefs.getBool('isSuperAdmin') ?? false;

  runApp(MyApp(
    startLang: savedLang,
    savedUserType: savedUserType,
    savedPhone: savedPhone,
    savedName: savedName,         // ← ADDED
    isSuperAdmin: savedIsSuperAdmin,
  ));
}

class MyApp extends StatelessWidget {
  final String? startLang;
  final String? savedUserType;
  final String? savedPhone;
  final String savedName;         // ← ADDED
  final bool isSuperAdmin;

  const MyApp({
    super.key,
    this.startLang,
    this.savedUserType,
    this.savedPhone,
    this.savedName = '',          // ← ADDED
    this.isSuperAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget home;

    if (savedUserType != null &&
        savedPhone != null &&
        startLang != null) {
      // ── Already logged in → go straight to Dashboard ──
      home = DashboardScreen(
        lang: startLang!,
        userType: savedUserType!,
        phone: savedPhone!,
        name: savedName,          // ← ADDED
        isSuperAdmin: isSuperAdmin,
      );
    } else if (startLang != null) {
      home = WelcomeScreen(lang: startLang!);
    } else {
      home = const LanguageSelectionScreen();
    }

    return MaterialApp(
      title: 'Grama Sandesham',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      home: home,
    );
  }
}

/// Video background widget
class VideoBackground extends StatefulWidget {
  final Widget child;
  const VideoBackground({super.key, required this.child});

  @override
  State<VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<VideoBackground> {
  late final VideoPlayerController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/village.mp4')
      ..setVolume(0)
      ..setLooping(true)
      ..initialize().then((_) {
        _controller.play();
        if (mounted) setState(() => _ready = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (_ready)
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),
          )
        else
          const ColoredBox(color: Colors.black),
        widget.child,
      ],
    );
  }
}

/// Language selection screen
class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  Future<void> _chooseAndGo(BuildContext context, String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', lang);
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => WelcomeScreen(lang: lang)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const double halfCm = 32.0;
    return Scaffold(
      body: VideoBackground(
        child: SafeArea(
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: () => _chooseAndGo(context, 'en'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 36, vertical: 16),
                    textStyle: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(strings['en']!['english']!),
                ),
                const SizedBox(width: halfCm),
                ElevatedButton(
                  onPressed: () => _chooseAndGo(context, 'te'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 36, vertical: 16),
                    textStyle: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(strings['te']!['telugu']!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Welcome screen
class WelcomeScreen extends StatefulWidget {
  final String lang;
  const WelcomeScreen({super.key, required this.lang});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (_) =>
                IdentitySelectionScreen(lang: widget.lang)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = strings[widget.lang]!;
    return Scaffold(
      body: VideoBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18.0),
                child: Text(
                  t['village']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(blurRadius: 6, color: Colors.black45)
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  t['welcome']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(blurRadius: 6, color: Colors.black54)
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Identity selection screen
class IdentitySelectionScreen extends StatelessWidget {
  final String lang;
  const IdentitySelectionScreen({super.key, required this.lang});

  void _openAgent(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AgentLoginScreen(lang: lang)),
    );
  }

  void _openVillager(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => VillagerLoginScreen(lang: lang)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = strings[lang]!;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              t['choose_role']!,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => _openAgent(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 50, vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                elevation: 8,
              ),
              child: Text(
                t['agent']!,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () => _openVillager(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 50, vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
                elevation: 8,
              ),
              child: Text(
                t['villager']!,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
