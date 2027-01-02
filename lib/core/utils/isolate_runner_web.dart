/// Web fallback for [runInIsolate]: yields to the event loop without importing
/// `dart:isolate` (which is unavailable on Flutter Web).
Future<R> runInIsolate<R>(R Function() computation) => Future<R>(computation);
