import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:paroles/core/app_failure.dart';
import 'package:paroles/core/http_status_exception.dart';
import 'package:paroles/core/logging.dart';
import 'package:paroles/core/result.dart';

/// Runs a call that may throw, and turns what it throws into a [Failure].
Future<Result<T>> guardRequest<T>(Future<T> Function() request) async {
  try {
    return Success(await request());
  } on FileSystemException {
    return const Failure(StorageFailure());
  } on IOException {
    return const Failure(NetworkFailure());
  } on TimeoutException {
    return const Failure(NetworkFailure());
  } on http.ClientException {
    return const Failure(NetworkFailure());
  } on HttpStatusException {
    return const Failure(ServerFailure());
  } catch (error, stackTrace) {
    logError('request', error, stackTrace);
    return const Failure(UnknownFailure());
  }
}
