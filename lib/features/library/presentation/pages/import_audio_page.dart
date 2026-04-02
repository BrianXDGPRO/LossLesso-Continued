import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';
import '../providers/library_controller.dart';

class ImportAudioPage extends ConsumerWidget {
  const ImportAudioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);

    return AppScaffold(
      title: 'Importar cancion',
      bottomNavIndex: 2,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF121A25)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PremiumSectionHeader(
                title: 'Seleccion guiada',
                subtitle: 'El archivo se copia a la biblioteca interna para uso offline.',
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Formatos compatibles', style: TextStyle(fontWeight: FontWeight.w800)),
                      SizedBox(height: 10),
                      Text('WAV, FLAC, MP3, AAC, M4A, OGG y DSF.'),
                      SizedBox(height: 8),
                      Text('Recomendacion: para espectrograma real de frecuencia en esta version, WAV PCM y DSF con sample rate alto muestran mejor la zona ultrasonica.'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: state.isLoading
                    ? null
                    : () async {
                        final song = await controller.importAudio();
                        if (song != null && context.mounted) {
                          context.push('/song/${song.id}');
                        }
                      },
                icon: const Icon(Icons.upload_file),
                label: const Text('Seleccionar archivo y guardar'),
              ),
              if (state.error != null) ...[
                const SizedBox(height: 12),
                Text(state.error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 18),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Que pasa despues', style: TextStyle(fontWeight: FontWeight.w800)),
                      SizedBox(height: 8),
                      Text('1. Se copia el archivo al almacenamiento interno de la app.'),
                      Text('2. Se registra en SQLite.'),
                      Text('3. Puedes analizarlo, reproducirlo y compartirlo sin red.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
