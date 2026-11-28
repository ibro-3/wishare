import 'package:material_ui/material_ui.dart';

/// Centers long-form content and caps its width on large screens.
///
/// From the responsive-layout skill: constrain full-width lists and prose so
/// they stay readable on tablets and desktop windows. My design decision
/// (not in M3): the 720dp default maximum and the top-aligned centering, which
/// keeps scroll views fill-height while their contents stay compact.
class WiContentWidth extends StatelessWidget {
  const WiContentWidth({required this.child, this.maxWidth = 720, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
