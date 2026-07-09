import 'package:flutter/material.dart';

class AppShadows {
  // Premium deep shadows
  static final List<BoxShadow> soft = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.15),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static final List<BoxShadow> card = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.25),
      blurRadius: 32,
      offset: const Offset(0, 16),
      spreadRadius: -4,
    ),
  ];

  static final List<BoxShadow> none = [];
}
