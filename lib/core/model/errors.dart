import 'package:flutter/services.dart';

/// An error whose message is meant for the reader.
final class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The text to show for [error], without the type prefixes Dart adds.
String errorMessage(Object error) => switch (error) {
  AppException(:final message) => message,
  PlatformException(:final message, :final code) => message ?? code,
  FormatException(:final message) => message,
  UnsupportedError(:final message?) => message,
  StateError(:final message) => message,
  _ => error.toString(),
};
