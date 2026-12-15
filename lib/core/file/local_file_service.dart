import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalFileService {
  static const supportedExtensions = <String>[
    'wav',
    'flac',
    'mp3',
    'aac',
    'm4a',
    'ogg',
    'opus',
    'alac',
    'aiff',
    'aif',
    'wv',
    'ape',
    'dsf',
    'dff',
  ];

  Future<String?> pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: supportedExtensions,
    );

    return result?.files.single.path;
  }

  Future<List<String>> pickAudioFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: supportedExtensions,
      allowMultiple: true,
    );

    if (result == null) return const [];
    return result.files
        .map((f) => f.path)
        .whereType<String>()
        .where((path) => path.isNotEmpty)
        .toList();
  }

  Future<String> copyIntoAppLibrary(String sourcePath) async {
    final source = File(sourcePath);
    final appDir = await getApplicationDocumentsDirectory();
    final libraryDir = Directory(p.join(appDir.path, 'library'));
    if (!libraryDir.existsSync()) {
      await libraryDir.create(recursive: true);
    }

    final baseName = p.basename(sourcePath);
    var destination = p.join(libraryDir.path, baseName);
    if (await File(destination).exists()) {
      final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
      destination = p.join(libraryDir.path, '${stamp}_$baseName');
    }

    // Use stream-based copy to avoid loading entire file into RAM
    // (critical for large DSF/DSD files that can be 500MB+)
    final input = source.openRead();
    final output = File(destination).openWrite();
    await input.pipe(output);
    return destination;
  }

  Future<bool> exists(String path) async {
    return File(path).exists();
  }

  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<String> exportFileToDevice(String sourcePath, {required String targetFileName}) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw Exception('El archivo origen no existe.');
    }

    Directory? baseDir;
    if (Platform.isAndroid) {
      final rawDownloadDir = Directory('/storage/emulated/0/Download');
      if (await rawDownloadDir.exists()) {
        baseDir = rawDownloadDir;
      } else {
        baseDir = await getExternalStorageDirectory();
      }
    } else {
      baseDir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    }

    if (baseDir == null) {
      throw Exception('No se pudo resolver un directorio de descarga.');
    }

    final targetDir = Directory(p.join(baseDir.path, 'LossLesso'));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final targetPath = p.join(targetDir.path, targetFileName);
    await source.copy(targetPath);
    return targetPath;
  }
}
