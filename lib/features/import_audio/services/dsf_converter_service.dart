import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';

class DsfConverterService {
  Future<String?> convertDsfToTempWav(String dsfPath) async {
    try {
      // Verify source file exists
      final sourceFile = File(dsfPath);
      if (!await sourceFile.exists()) return null;

      final tempDir = await getTemporaryDirectory();
      final tempWavPath = '${tempDir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.wav';

      // Convert DSD to high-quality PCM preserving the full ultrasonic spectrum.
      // 352.8kHz / 24-bit is the standard DSD64-to-PCM conversion rate.
      // This is essential for spectrogram analysis of hi-res content.
      final command = '-y -i "$dsfPath" -c:a pcm_s24le -ar 352800 "$tempWavPath"';
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        final outputFile = File(tempWavPath);
        if (await outputFile.exists() && await outputFile.length() > 44) {
          return tempWavPath;
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
