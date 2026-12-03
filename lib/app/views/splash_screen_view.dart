// // my_new_app/lib/app/views/splash_screen_view.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controllers/splash_screen_controller.dart';
// import '../theme/app_theme.dart';

// class SplashScreenView extends GetView<SplashScreenController> {
//   const SplashScreenView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     // Start navigation timer in controller
//     controller.startTimer(context);

//     final customTheme = CustomTheme.of(context);
//     final textTheme = Theme.of(context).textTheme;

//     return Scaffold(
//         backgroundColor: customTheme.bgColor,
//         body: Center(
//             child: Text("Splash Screen",
//                 style: TextStyle(
//                     fontSize: textTheme.bodyLarge?.fontSize,
//                     fontWeight: FontWeight.bold))));
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../controllers/splash_screen_controller.dart';
import '../theme/app_theme.dart';

class SplashScreenView extends GetView<SplashScreenController> {
  const SplashScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final customTheme = CustomTheme.of(context);

    return Scaffold(
      backgroundColor: customTheme.bgColor,
      // The animation is the whole splash: no text, no spinner.
      body: _SplashAnimation(controller: controller),
    );
  }
}

/// Plays `assets/animations/washgate-splash.json` exactly once.
///
/// The Lottie file has no `Duration` constant anywhere in Dart: its length is
/// stored inside the JSON (`op` frames / `fr` fps). We therefore drive our own
/// [AnimationController] and take the duration from the loaded composition,
/// then navigate from its completion callback — so the screen is shown for
/// precisely the animation's real length and never cuts it short.
class _SplashAnimation extends StatefulWidget {
  const _SplashAnimation({required this.controller});

  final SplashScreenController controller;

  @override
  State<_SplashAnimation> createState() => _SplashAnimationState();
}

class _SplashAnimationState extends State<_SplashAnimation>
    with SingleTickerProviderStateMixin {
  static const String _asset = 'assets/animations/washgate-splash.json';

  late final AnimationController _animationController;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleLoaded(LottieComposition composition) {
    if (_hasStarted) return;
    _hasStarted = true;

    _animationController
      ..duration = composition.duration
      ..reset()
      ..forward().whenComplete(() {
        if (!mounted) return;
        widget.controller.onSplashAnimationComplete();
      });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        _asset,
        controller: _animationController,
        // The artwork is 1080x1400 with no full-canvas background layer, so
        // `contain` keeps all of it visible on tall/short screens alike
        // (the Scaffold's bgColor fills the leftover space).
        fit: BoxFit.contain,
        alignment: Alignment.center,
        repeat: false,
        onLoaded: _handleLoaded,
        errorBuilder: (context, error, stackTrace) {
          // Missing/corrupt asset: don't trap the user on the splash.
          debugPrint('Splash: failed to load $_asset: $error');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.controller.onSplashAnimationFailed();
          });
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
