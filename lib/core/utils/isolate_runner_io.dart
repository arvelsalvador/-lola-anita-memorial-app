import 'dart:isolate';

/// Runs CPU-bound [computation] on a background isolate so the UI thread stays
/// responsive during heavy loops, encoding, or manifest processing.
Future<R> runInIsolate<R>(R Function() computation) => Isolate.run(computation);
