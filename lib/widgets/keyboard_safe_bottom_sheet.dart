import 'package:flutter/material.dart';

/// Keeps modal-sheet content above the software keyboard on every platform.
class KeyboardSafeBottomSheet extends StatelessWidget {
  const KeyboardSafeBottomSheet({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: child,
    );
  }
}
