import 'package:car_wash_partner/app/custome_widgets/washgate_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

void main() {
  testWidgets('full-screen loader renders the animation at a fixed size',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: WashGateFullScreenLoader())),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);

    // The animation really is built (not the CircularProgressIndicator
    // fallback from `errorBuilder`) ...
    expect(find.byType(LottieBuilder), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // ... at a fixed 110x110, independent of the screen size.
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(WashGateLoader),
          matching: find.byType(SizedBox),
        ),
      ),
      const Size(110, 110),
    );
  });

  testWidgets('the loader fills the screen and blocks taps', (tester) async {
    var tapped = false;

    // The veil used over login/register must not be fully opaque, the screen
    // behind has to stay a little bit visible.
    expect(kWashGateLoaderVeil.a, lessThan(1.0));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: ElevatedButton(
                  onPressed: () => tapped = true,
                  child: const Text('under'),
                ),
              ),
              const Positioned.fill(child: WashGateFullScreenLoader()),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();

    expect(tapped, isFalse);
    expect(find.byType(WashGateFullScreenLoader), findsOneWidget);
  });

  testWidgets('showWashGateLoader keeps the overlay for the minimum time',
      (tester) async {
    final isLoading = false.obs;

    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(body: SizedBox.expand()),
      ),
    );

    final future = showWashGateLoader<bool>(
      () async {
        isLoading.value = true;
        await Future<void>.delayed(const Duration(milliseconds: 10));
        isLoading.value = false;
        return true;
      },
      isLoading: isLoading,
      minimum: const Duration(seconds: 1),
    );

    // A fast response keeps the loader up for the whole minimum anyway.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(WashGateFullScreenLoader), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(WashGateFullScreenLoader), findsNothing);

    expect(await future, isTrue);
  });

  testWidgets('showWashGateLoader skips the overlay when nothing started',
      (tester) async {
    final isLoading = false.obs;

    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(body: SizedBox.expand()),
      ),
    );

    // Mimics a controller rejecting the form: isLoading never becomes true.
    final future = showWashGateLoader<bool>(
      () async => false,
      isLoading: isLoading,
      minimum: const Duration(seconds: 1),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(WashGateFullScreenLoader), findsNothing);
    expect(await future, isFalse);
  });
}
