import 'dart:typed_data';

import 'package:paroles/core/app_failure.dart';
import 'package:paroles/core/guard_request.dart';
import 'package:paroles/core/result.dart';
import 'package:paroles/repositories/cover_api_repository.dart';
import 'package:paroles/repositories/cover_local_repository.dart';

/// Album covers, saved once they have been downloaded.
class CoverService {
  const CoverService(this._coverApiRepository, this._coverLocalRepository);
  final CoverApiRepository _coverApiRepository;
  final CoverLocalRepository _coverLocalRepository;

  Future<Result<Uint8List>> loadCover(String coverUrl) async {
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
