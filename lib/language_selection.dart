import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

/// Simple English + Telugu strings used in this step.
final Map<String, Map<String, String>> strings = {
  'en': {
    'welcome': 'Welcome to Grama Sandesham',
    'village': 'TAKKELLAPADU',
    'agent': 'AGENT',
    'villager': 'VILLAGER',
    'english': 'English',
    'telugu': 'తెలుగు',
  },
  'te': {
    'welcome': 'గ్రామ సందేశానికి స్వాగతం',
    'village': 'టక్కెల్లపాడు',
    'agent': 'ఏజెంట్',
    'villager': 'గ్రామవాసి',
    'english': 'ఇంగ్లీష్',
    'telugu': 'తెలుగు',
  },
};

/// Full-screen, looping, silent video background.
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
        setState(() => _ready = true);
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
          Container(color: Colors.black),
        widget.child,
      ],
    );
  }
}

/// FIRST SCREEN (shown only if no language saved): language selection.
class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  Future<void> _choose(BuildContext context, String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', lang);

    // FIX: check if widget is still mounted before using context
    if (!context.mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => WelcomeScreen(lang: lang)),
    );
  }

  @override
  Widget build(BuildContext context) {
    const double halfCmGapApprox = 32.0; // ~0.5 cm visual gap

    return Scaffold(
      body: VideoBackground(
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () => _choose(context, 'en'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(strings['en']!['english']!),
              ),
              const SizedBox(width: halfCmGapApprox),
              ElevatedButton(
                onPressed: () => _choose(context, 'te'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(strings['te']!['telugu']!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// SECOND SCREEN: welcome message for 3 seconds, then identity selection.
class WelcomeScreen extends StatefulWidget {
  final String lang; // 'en' or 'te'
  const WelcomeScreen({super.key, required this.lang});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();

    // FIX: check mounted inside Future.delayed
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => IdentitySelectionScreen(lang: widget.lang)),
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
              const SizedBox(height: 20),
              Text(
                t['village']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 6, color: Colors.black45)],
                ),
                textAlign: TextAlign.center,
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
                    shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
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

/// THIRD SCREEN: two big halves → AGENT and VILLAGER
class IdentitySelectionScreen extends StatelessWidget {
  final String lang;
  const IdentitySelectionScreen({super.key, required this.lang});

  void _goAgent(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AgentLoginScreen(lang: lang)),
    );
  }

  void _goVillager(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VillagerLoginScreen(lang: lang)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = strings[lang]!;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _goAgent(context),
              child: Container(
                color: Colors.green.shade700,
                child: Center(
                  child: Text(
                    t['agent']!,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _goVillager(context),
              child: Container(
                color: Colors.green.shade400,
                child: Center(
                  child: Text(
                    t['villager']!,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder screens — we’ll build real login next.
class AgentLoginScreen extends StatelessWidget {
  final String lang;
  const AgentLoginScreen({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final t = strings[lang]!;
    return Scaffold(
      appBar: AppBar(title: Text(t['agent']!)),
      body: const Center(child: Text('Agent login (phone + OTP) — coming next')),
    );
  }
}

class VillagerLoginScreen extends StatelessWidget {
  final String lang;
  const VillagerLoginScreen({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final t = strings[lang]!;
    return Scaffold(
      appBar: AppBar(title: Text(t['villager']!)),
      body: const Center(child: Text('Villager login (name, age, phone + OTP) — coming next')),
    );
  }
}
