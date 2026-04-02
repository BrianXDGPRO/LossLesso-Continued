import 'package:flutter/material.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Ajustes',
      bottomNavIndex: 4,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F14), Color(0xFF111822)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            PremiumSectionHeader(
              title: 'Configuracion local',
              subtitle: 'El foco es un flujo offline, rapido y consistente.',
            ),
            Card(
              child: SwitchListTile(
                value: true,
                onChanged: null,
                title: Text('Modo offline estricto'),
                subtitle: Text('No usa red para metadata ni analisis.'),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Motor de analisis'),
                subtitle: Text('MVP heuristico v1, preparado para TFLite.'),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Espectrograma'),
                subtitle: Text('FFT real para WAV PCM y fallback aproximado para otros formatos.'),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Plataforma objetivo'),
                subtitle: Text('Android'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
