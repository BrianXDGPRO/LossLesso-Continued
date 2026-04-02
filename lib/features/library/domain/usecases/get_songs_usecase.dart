import '../entities/song.dart';
import '../repositories/song_repository.dart';

class GetSongsUseCase {
  GetSongsUseCase(this._repository);

  final SongRepository _repository;

  Future<List<Song>> call() => _repository.getSongs();
}
