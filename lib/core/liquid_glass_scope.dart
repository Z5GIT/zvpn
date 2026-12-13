import 'package:flutter/material.dart';
import 'package:glisse_flutter/glisse_flutter.dart';

/// Propagates the user's optional Liquid Glass preference through the UI.
/// When disabled, surface helpers return their child directly.
class LiquidGlassModeScope extends InheritedWidget {
  const LiquidGlassModeScope({
    super.key,
    required this.enabled,
    required this.refractionPercent,
    required super.child,
  });

  final bool enabled;
  final int refractionPercent;

  static LiquidGlassModeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LiquidGlassModeScope>();

  static bool enabledOf(BuildContext context) => maybeOf(context)?.enabled ?? false;

  @override
  bool updateShouldNotify(LiquidGlassModeScope oldWidget) =>
      enabled != oldWidget.enabled ||
      refractionPercent != oldWidget.refractionPercent;
}

/// A refracting pane for existing app-owned controls. Its child keeps its
/// original gesture handlers, so enabling glass does not change callbacks.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = 20,
  });

  final Widget child;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlassModeScope.enabledOf(context)) return child;

    // Paint the glass ABOVE the existing control. Existing app controls often
    // have opaque custom paints/containers; putting Glass behind those would
    // hide the effect. The overlay is pointer-transparent, so the original
    // gesture, focus and semantics paths remain the ones that receive input.
    final isLight = Theme.of(context).brightness == Brightness.light;
    final tint = isLight
        ? const Color(0x24FFFFFF)
        : const Color(0x24000000);
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: Glass(
              borderRadius: borderRadius,
              tint: tint,
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
