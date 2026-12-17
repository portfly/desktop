import 'package:flutter/widgets.dart';

abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 18;
  static const double xxl = 22;
  static const double xxxl = 28;

  static BorderRadius all(double r) => BorderRadius.all(Radius.circular(r));
}

abstract final class AppSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 10;
  static const double xl = 12;
  static const double xxl = 16;
  static const double xxxl = 20;
  static const double page = 24;
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 200);
  static const flash = Duration(milliseconds: 1200);
}

abstract final class AppText {
  static const family = 'Inter';
  static const _features = [FontFeature.tabularFigures()];

  static const display = TextStyle(fontFamily: family, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.64, height: 1.2, fontFeatures: _features);
  static const h1 = TextStyle(fontFamily: family, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.24, height: 1.25, fontFeatures: _features);
  static const h2 = TextStyle(fontFamily: family, fontSize: 20, fontWeight: FontWeight.w700, height: 1.3, fontFeatures: _features);
  static const h3 = TextStyle(fontFamily: family, fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.19, height: 1.3, fontFeatures: _features);
  static const title = TextStyle(fontFamily: family, fontSize: 16, fontWeight: FontWeight.w700, height: 1.35, fontFeatures: _features);
  static const bodyLg = TextStyle(fontFamily: family, fontSize: 15, fontWeight: FontWeight.w400, height: 1.4, fontFeatures: _features);
  static const body = TextStyle(fontFamily: family, fontSize: 14, fontWeight: FontWeight.w400, height: 1.35, fontFeatures: _features);
  static const caption = TextStyle(fontFamily: family, fontSize: 13, fontWeight: FontWeight.w400, height: 1.4, fontFeatures: _features);
  static const small = TextStyle(fontFamily: family, fontSize: 12, fontWeight: FontWeight.w400, height: 1.4, fontFeatures: _features);
  static const micro = TextStyle(fontFamily: family, fontSize: 11, fontWeight: FontWeight.w600, height: 1.3, fontFeatures: _features);
}
