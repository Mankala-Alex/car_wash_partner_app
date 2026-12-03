import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/constants.dart';

/// App-wide toast helpers.
///
/// The previous implementation delegated to `fluttertoast`, which on iOS is
/// rendered by the OS as a translucent grey "glass" bubble that is easy to
/// miss and looks nothing like the rest of the design. Every message in the
/// app now goes through one in-app overlay so the result is identical on
/// Android and iOS:
///
/// * [successToast] -> solid green bubble with a check mark.
/// * [errorToast]   -> solid red bubble with an error mark.
///
/// These are the only two toast styles in the app — do not add snackbars or
/// platform "glass" toasts.

OverlayEntry? _activeToastEntry;

/// Shows a green "everything worked" toast.
void successToast(dynamic message) => _showAppToast(message, isError: false);

/// Shows a red "something failed" toast.
void errorToast(dynamic message) => _showAppToast(message, isError: true);

void _showAppToast(dynamic message, {required bool isError}) {
  final text = (message ?? '').toString().trim();
  if (text.isEmpty) return;

  final overlay = Get.key.currentState?.overlay ??
      (Get.context != null ? Overlay.maybeOf(Get.context!) : null);

  // No overlay (e.g. before the first frame) — nothing we can show.
  if (overlay == null) return;

  _removeActiveToast();

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ToastBubble(
      message: text,
      isError: isError,
      onDismissed: () {
        if (_activeToastEntry == entry) {
          _activeToastEntry = null;
        }
        if (entry.mounted) entry.remove();
      },
    ),
  );

  _activeToastEntry = entry;
  overlay.insert(entry);
}

void _removeActiveToast() {
  final entry = _activeToastEntry;
  _activeToastEntry = null;
  if (entry != null && entry.mounted) entry.remove();
}

class _ToastBubble extends StatefulWidget {
  const _ToastBubble({
    required this.message,
    required this.isError,
    required this.onDismissed,
  });

  final String message;
  final bool isError;
  final VoidCallback onDismissed;

  @override
  State<_ToastBubble> createState() => _ToastBubbleState();
}

class _ToastBubbleState extends State<_ToastBubble>
    with SingleTickerProviderStateMixin {
  static const Duration _visibleFor = Duration(seconds: 3);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.35),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
  );

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(_visibleFor, _hide);
  }

  Future<void> _hide() async {
    _timer?.cancel();
    if (!mounted) return;
    await _controller.reverse();
    if (!mounted) return;
    widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final background =
        widget.isError ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32);

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 28),
          child: IgnorePointer(
            child: FadeTransition(
              opacity: _controller,
              child: SlideTransition(
                position: _slide,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 460),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.20),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.isError
                              ? Icons.error_outline
                              : Icons.check_circle_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            widget.message,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

loadingPopUp(show) {
  if (show) {
    return showDialog(
      barrierDismissible: false,
      context: Get.context!,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          alignment: FractionalOffset.center,
          height: 60,
          padding: const EdgeInsets.all(8),
          child: CircularProgressIndicator(color: Constants.primaryColor),
        ),
      ),
    );
  } else {
    Get.back();
  }
}
