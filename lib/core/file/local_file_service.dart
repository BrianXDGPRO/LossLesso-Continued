import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalFileService {
  Future<String?> pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['wav', 'flac', 'mp3', 'aac', 'm4a', 'ogg', 'dsf'],
    );

    return result?.files.single.path;
  }

  Future<String> copyIntoAppLibrary(String sourcePath) async {
    final source = File(sourcePath);
    final appDir = await getApplicationDocumentsDirectory();
    final libraryDir = Directory(p.join(appDir.path, 'library'));
    if (!libraryDir.existsSync()) {
      await libraryDir.create(recursive: true);
    }

    final destination = p.join(libraryDir.path, p.basename(sourcePath));
    final copiedFile = await source.copy(destination);
    return copiedFile.path;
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
}
