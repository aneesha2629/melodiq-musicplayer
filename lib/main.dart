// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/music_provider.dart';
import 'screens/home_screen.dart';
import 'widgets/sidebar.dart';
import 'widgets/player_bar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final mp = MusicProvider();
  await mp.init();
  runApp(
    ChangeNotifierProvider.value(value: mp, child: const MelodIQApp()),
  );
}

class MelodIQApp extends StatelessWidget {
  const MelodIQApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MelodIQ – Smart Music Player',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    home: const _RootShell(),
  );
}

class _RootShell extends StatelessWidget {
  const _RootShell();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                // ── Sidebar ──
                const AppSidebar(),
                // ── Main Content ──
                const Expanded(child: HomeScreen()),
              ],
            ),
          ),
          // ── Player Bar ──
          const PlayerBar(),
        ],
      ),
    );
  }
}
