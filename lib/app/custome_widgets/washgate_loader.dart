import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../helpers/loading_time.dart';
import 'loader.dart';

/// Branded loading animation: `assets/animations/washgate-loader.json`
/// (a 200×200 Lottie, 60 frames at 60 fps ⇒ a 1 second loop).
///
/// **Same look on every device:** the animation is drawn at a *fixed logical
/// size* rather than a fraction of the screen, so it is identical on small
/// phones, large phones and tablets. Never replace [size] with a
/// `MediaQuery.of(context).size` based value.
class WashGateLoader extends StatelessWidget {
  const WashGateLoader({super.key, this.size = 96});

  /// Fixed diameter in logical pixels.
  final double size;

  static const String asset = 'assets/animations/washgate-loader.json';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: Lottie.asset(
          asset,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          repeat: true,
          errorBuilder: (context, error, stackTrace) {
            // Missing/corrupt asset: fall back to a plain spinner of the same
            // size so the screen never shows an empty white hole.
            debugPrint('WashGateLoader: failed to load $asset: $error');
            return loader(size: size * 0.8);
          },
        ),
      ),
    );
  }
}

/// Veil used when the loader is drawn *over* the current screen (login,
/// register, dialogs): white but translucent, so the form underneath stays a
/// little bit visible instead of the screen going blank white.
const Color kWashGateLoaderVeil = Color(0xC0FFFFFF);

/// Full-screen, blocking loader: white background with the droplets animation
/// centred. Used as the body of a screen while its data loads and as the
/// overlay shown by [showWashGateLoader].
class WashGateFullScreenLoader extends StatelessWidget {
  const WashGateFullScreenLoader({
    super.key,
    this.color = Colors.white,
    this.size = 110,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Blocks every tap/scroll while loading.
        ModalBarrier(dismissible: false, color: color),
        Center(child: WashGateLoader(size: size)),
      ],
    );
  }
}

/// Runs [task] behind the full-screen loader and keeps the loader visible for
/// at least [minimum] (2 s by default).
///
/// * Fast response → the loader stays for the whole [minimum].
/// * Slow response → the loader keeps spinning until the request finishes.
/// * The overlay lives on the root overlay, so it survives navigation (e.g.
///   login → dashboard) and is removed afterwards.
///
/// Pass [isLoading] (the controller's flag) so a task that rejects the form
/// before touching the network — validation failures never set that flag — does
/// not flash the loader:
///
/// ```dart
/// onPressed: () => showWashGateLoader(
///   controller.loginPartner,
///   isLoading: controller.isLoading,
/// ),
/// ```
Future<T> showWashGateLoader<T>(
  Future<T> Function() task, {
  RxBool? isLoading,
  Duration minimum = kMinimumLoaderDuration,
  Color barrierColor = kWashGateLoaderVeil,
}) async {
  final stopwatch = Stopwatch()..start();
  final taskFuture = task();

  // Let the synchronous part of the task run (validations return before they
  // set `isLoading = true`), so a rejected form closes without any loader.
  await Future<void>.delayed(Duration.zero);
  final didStart = isLoading == null || isLoading.value;
  if (!didStart) {
    return taskFuture;
  }

  final overlay = Get.key.currentState?.overlay;
  OverlayEntry? entry;
  if (overlay != null) {
    entry = OverlayEntry(
      builder: (_) => WashGateFullScreenLoader(color: barrierColor),
    );
    overlay.insert(entry);
  }

  try {
    try {
      return await taskFuture;
    } finally {
      await awaitMinimumLoaderTime(stopwatch, minimum: minimum);
    }
  } finally {
    entry?.remove();
  }
}
