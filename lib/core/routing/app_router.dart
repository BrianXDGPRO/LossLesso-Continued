import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/history/presentation/pages/history_page.dart';
import '../../features/library/presentation/pages/analysis_result_page.dart';
import '../../features/library/presentation/pages/home_page.dart';
import '../../features/library/presentation/pages/import_audio_page.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/library/presentation/pages/song_detail_page.dart';
import '../../features/local_music/presentation/pages/local_collection_detail_page.dart';
import '../../features/local_music/presentation/pages/local_music_page.dart';
import '../../features/navidrome/presentation/pages/navidrome_album_detail_page.dart';
import '../../features/navidrome/presentation/pages/navidrome_page.dart';
import '../../features/player/presentation/pages/player_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/spectrogram/presentation/pages/spectrogram_page.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/mini_player_bar.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/navidrome',
                builder: (context, state) => const NavidromePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/local',
                builder: (context, state) => const LocalMusicPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/import',
        builder: (context, state) => const ImportAudioPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/song/:id',
        builder: (context, state) => SongDetailPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/history',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/local/collection',
        builder: (context, state) => LocalCollectionDetailPage(
          args: state.extra! as LocalCollectionArgs,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/player/active',
        builder: (context, state) => const PlayerPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/player/:id',
        builder: (context, state) => PlayerPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/spectrogram/:id',
        builder: (context, state) => SpectrogramPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/analysis/:id',
        builder: (context, state) => AnalysisResultPage(songId: state.pathParameters['id']!),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/navidrome/album/:id',
        builder: (context, state) => NavidromeDetailPage(
          kind: NavidromeDetailKind.album,
          itemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/navidrome/artist/:id',
        builder: (context, state) => NavidromeDetailPage(
          kind: NavidromeDetailKind.artist,
          itemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/navidrome/playlist/:id',
        builder: (context, state) => NavidromeDetailPage(
          kind: NavidromeDetailKind.playlist,
          itemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/navidrome/stream/:id',
        builder: (context, state) => PlayerPage(navidromeTrackId: state.pathParameters['id']!),
      ),
    ],
  );
}

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayerBar(),
          AppBottomNav(
            currentIndex: navigationShell.currentIndex,
            onTap: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
          ),
        ],
      ),
    );
  }
}
