import 'package:flutter/material.dart';

class SpectrogramZoomDialog extends StatelessWidget {
  const SpectrogramZoomDialog({
    super.key,
    required this.title,
    required this.streamLabel,
    required this.child,
  });

  final String title;
  final String streamLabel;
  final Widget child;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String streamLabel,
    required Widget child,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (dialogContext) => SpectrogramZoomDialog(
        title: title,
        streamLabel: streamLabel,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      backgroundColor: const Color(0xFF05070B),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 2),
                        Text('Toca con dos dedos para ampliar y deslizar', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: Colors.white,
                  ),
                ],
              ),
            ),
            if (streamLabel.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(streamLabel, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRect(
                child: InteractiveViewer(
                  constrained: true,
                  minScale: 1.0,
                  maxScale: 6.0,
                  panEnabled: true,
                  scaleEnabled: true,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height ? 2.5 : 1.2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: RepaintBoundary(child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
