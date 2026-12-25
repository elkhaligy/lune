import 'package:equatable/equatable.dart';

/// Why an operation failed. Never holds user-facing text.
sealed class AppFailure extends Equatable {
  const AppFailure();

  @override
  List<Object?> get props => [];

  @override
  bool? get stringify => true;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

final class ServerFailure extends AppFailure {
  const ServerFailure();
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure();
}

/// A file could not be written.
final class StorageFailure extends AppFailure {
  const StorageFailure();
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure();
}
