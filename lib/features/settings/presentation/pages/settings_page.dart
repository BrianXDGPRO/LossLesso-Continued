import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/ui/app_scaffold.dart';
import '../../../../shared/widgets/premium_section_header.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static final Uri _githubUri = Uri.parse('https://github.com/LuisNafate');

  Future<void> _openGithub() async {
    await launchUrl(_githubUri, mode: LaunchMode.externalApplication);
  }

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
          children: [
            const PremiumSectionHeader(
              title: 'Creditos',
              subtitle: 'Referencias y autoria del proyecto.',
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Desarrollo y diseño'),
                subtitle: const Text('Luis Nafate'),
                trailing: const Icon(Icons.open_in_new),
                onTap: _openGithub,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.code),
                title: const Text('GitHub'),
                subtitle: const Text('github.com/LuisNafate'),
                trailing: const Icon(Icons.open_in_new),
                onTap: _openGithub,
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.graphic_eq),
                title: Text('Motor de analisis'),
                subtitle: Text('MVP heuristico v1, preparado para TFLite.'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(Icons.graphic_eq),
                title: Text('Espectrograma'),
                subtitle: Text('FFT real para WAV PCM y fallback aproximado para otros formatos.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
