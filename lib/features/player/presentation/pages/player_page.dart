import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../../../library/presentation/providers/library_controller.dart';

class PlayerPage extends ConsumerStatefulWidget {
  const PlayerPage({super.key, required this.songId});

  final String songId;

  @override
  ConsumerState<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends ConsumerState<PlayerPage> {
  final _player = AudioPlayer();
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    try {
      final state = ref.read(libraryControllerProvider);
      final song = state.songs.where((s) => s.id == widget.songId).first;
      await _player.setFilePath(song.filePath);
      if (mounted) {
        setState(() => _ready = true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'No se pudo reproducir: $e');
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(appBar: AppBar(title: const Text('Reproductor')), body: Center(child: Text(_error!)));
    }

    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AppScaffold(
      title: 'Reproductor',
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF101922)],
          ),
        ),
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(20),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PremiumSectionHeader(
                    title: 'Control de reproduccion',
                    subtitle: 'Audio local offline con just_audio.',
                  ),
                  StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder: (context, snapshot) {
                      final isPlaying = snapshot.data?.playing ?? false;
                      return Column(
                        children: [
                          Icon(Icons.album, size: 88, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              FilledButton.icon(
                                onPressed: () => isPlaying ? _player.pause() : _player.play(),
                                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                                label: Text(isPlaying ? 'Pausar' : 'Reproducir'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _player.stop,
                                icon: const Icon(Icons.stop),
                                label: const Text('Detener'),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
