import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';

class DsfConverterService {
  Future<String?> convertDsfToTempWav(String dsfPath) async {
    try {
      // Verify source file exists and is readable
      final sourceFile = File(dsfPath);
      if (!await sourceFile.exists()) return null;

      final tempDir = await getTemporaryDirectory();
      final tempWavPath = '${tempDir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.wav';

      // Downsample to 48kHz 16-bit to keep the temp WAV small and fast.
      // DSD64 at 352.8kHz 24-bit WAV would be even larger than the DSF.
      // 48kHz/16-bit retains all audible frequency content for analysis.
      final command = '-y -i "$dsfPath" -c:a pcm_s16le -ar 48000 -ac 2 "$tempWavPath"';
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        // Verify output file was actually created
        final outputFile = File(tempWavPath);
        if (await outputFile.exists() && await outputFile.length() > 44) {
          return tempWavPath;
        }
      }

      return null; // Conversion failed
    } catch (e) {
      return null;
    }
  }
}
