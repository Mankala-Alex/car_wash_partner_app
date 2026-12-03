/// Minimum time the branded WashGate loader stays on screen.
///
/// The API usually answers in a few hundred milliseconds; without this the
/// full-screen loader would only flash for a frame. If the request is slower
/// than this, the loader simply keeps spinning until the data arrives.
const Duration kMinimumLoaderDuration = Duration(seconds: 2);

/// Awaits whatever is left of [minimum] (2 s by default) since [stopwatch] was
/// started.
///
/// ```dart
/// final stopwatch = Stopwatch()..start();
/// try {
///   ...fetch...
/// } finally {
///   await awaitMinimumLoaderTime(stopwatch);
///   isLoading.value = false;
/// }
/// ```
Future<void> awaitMinimumLoaderTime(
  Stopwatch stopwatch, {
  Duration minimum = kMinimumLoaderDuration,
}) async {
  final remaining = minimum - stopwatch.elapsed;
  if (remaining > Duration.zero) {
    await Future<void>.delayed(remaining);
  }
}
