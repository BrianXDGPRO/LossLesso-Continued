import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/library/presentation/pages/analysis_result_page.dart';
import '../../features/library/presentation/pages/home_page.dart';
import '../../features/library/presentation/pages/import_audio_page.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/library/presentation/pages/song_detail_page.dart';
import '../../features/player/presentation/pages/player_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/spectrogram/presentation/pages/spectrogram_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/library',
        builder: (context, state) => const LibraryPage(),
      ),
      GoRoute(
        path: '/import',
        builder: (context, state) => const ImportAudioPage(),
      ),
      GoRoute(
        path: '/song/:id',
        builder: (context, state) => SongDetailPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/player/:id',
        builder: (context, state) => PlayerPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/spectrogram/:id',
        builder: (context, state) => SpectrogramPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/analysis/:id',
        builder: (context, state) => AnalysisResultPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        context.go('/');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('LOSSLESSO', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
