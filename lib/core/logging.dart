import 'package:flutter/foundation.dart';

/// A failure that was expected and handled.
void logWarning(String message) => debugPrint('Warning: $message');

/// Something nobody expected.
void logError(String context, Object error, StackTrace stackTrace) =>
    debugPrint('Error in $context: $error\n$stackTrace');
