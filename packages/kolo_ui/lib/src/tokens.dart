import 'dart:math';

import 'package:flutter/widgets.dart';

abstract final class KoloSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Corners of things that hold content. Things that are pressed or counted
/// are fully round instead.
abstract final class KoloRadius {
  static const mark = BorderRadius.all(Radius.circular(8));
  static const inner = BorderRadius.all(Radius.circular(16));
  static const container = BorderRadius.all(Radius.circular(24));
}

/// Keeps columns and changing values from shifting.
const koloTabularFigures = [FontFeature.tabularFigures()];

/// [duration], or none when the system asks for no animations.
Duration koloDuration(BuildContext context, Duration duration) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

/// Material's window classes: a navigation rail replaces the bottom bar from
/// [koloMediumWidth]; a screen may split into two panes from [koloExpandedWidth].
const koloMediumWidth = 600.0;
const koloExpandedWidth = 840.0;

const koloMaxContentWidth = 600.0;

/// The side margin that centres a [koloMaxContentWidth] column in [width].
double koloGutter(double width) => max(0, (width - koloMaxContentWidth) / 2);

/// The side padding of screen content at [width].
double koloSidePadding(double width) => KoloSpace.md + koloGutter(width);
