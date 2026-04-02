import '../repositories/song_repository.dart';

class DeleteSongUseCase {
  DeleteSongUseCase(this._repository);

  final SongRepository _repository;

  Future<void> call(String id) => _repository.deleteSong(id);
}
