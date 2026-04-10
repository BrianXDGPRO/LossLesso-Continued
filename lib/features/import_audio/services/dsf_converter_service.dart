import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';

class DsfConverterService {
  Future<String?> convertDsfToTempWav(String dsfPath) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempWavPath = '${tempDir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.wav';

      final command = '-y -i "$dsfPath" -c:a pcm_s24le -ar 352800 "$tempWavPath"';
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        return tempWavPath;
      } else {
        return null; // Fallo en conversión
      }
    } catch (e) {
      return null;
    }
  }
}
