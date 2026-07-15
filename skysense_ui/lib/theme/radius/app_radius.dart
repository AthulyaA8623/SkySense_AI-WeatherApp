import 'package:flutter/material.dart';

class AppRadius {
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 28.0;
  static const double xxl = 30.0;

  // Semantic border radiuses
  static BorderRadius custom(double value) => BorderRadius.circular(value);
  
  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius cardLarge = BorderRadius.circular(xl);
  static final BorderRadius cardExtraLarge = BorderRadius.circular(xxl);
  static final BorderRadius pill = BorderRadius.circular(100.0);
}
