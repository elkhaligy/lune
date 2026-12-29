import 'dart:typed_data';

import 'package:lune/core/app_failure.dart';
import 'package:lune/core/guard_request.dart';
import 'package:lune/core/result.dart';
import 'package:lune/repositories/cover_api_repository.dart';
import 'package:lune/repositories/cover_local_repository.dart';
import 'package:lune/repositories/player_repository.dart';

/// Album covers, saved once they have been downloaded.
class CoverService {
  const CoverService(
    this._coverApiRepository,
    this._coverLocalRepository,
    this._playerRepository,
  );
  final CoverApiRepository _coverApiRepository;
  final CoverLocalRepository _coverLocalRepository;
  final PlayerRepository _playerRepository;

  Future<Result<Uint8List>> loadCover(String coverUrl) async {
    // Already on this computer, so there is nothing to download or save.
    if (coverUrl.startsWith(playerCoverPrefix)) {
      final bytes = await _playerRepository.readCover(coverUrl);
      return bytes == null ? const Failure(NotFoundFailure()) : Success(bytes);
    }
    if (!coverUrl.startsWith('https://')) {
      return const Failure(NotFoundFailure());
    }
    final saved = await _coverLocalRepository.read(coverUrl);
    if (saved != null) return Success(saved);
    return guardRequest(() async {
      final bytes = await _coverApiRepository.download(coverUrl);
      await _coverLocalRepository.write(coverUrl, bytes);
      return bytes;
    });
  }
}
