import 'package:flutter/material.dart';

/// Bounces at the ends instead of using Android's stretch effect.
///
/// The stretch draws the list in its own transparent layer, so glass inside it
/// would lose the background it is supposed to show.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
