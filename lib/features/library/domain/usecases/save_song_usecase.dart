import '../entities/song.dart';
import '../repositories/song_repository.dart';

class SaveSongUseCase {
  SaveSongUseCase(this._repository);

  final SongRepository _repository;

  Future<void> call(Song song) => _repository.upsertSong(song);
}
