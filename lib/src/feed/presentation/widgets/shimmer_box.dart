import 'package:flutter/material.dart';

// ── Shared animation controller ─────────────────────────────────────────────

/// Place once above any subtree that contains [ShimmerBox] widgets.
/// All boxes inside share the same [AnimationController] so only one
/// ticker is running regardless of how many skeletons are visible.
class ShimmerScope extends StatefulWidget {
  const ShimmerScope({super.key, required this.child});
  final Widget child;

  @override
  State<ShimmerScope> createState() => _ShimmerScopeState();

  static _ShimmerScopeState? _of(BuildContext context) =>
      context.findAncestorStateOfType<_ShimmerScopeState>();
}

class _ShimmerScopeState extends State<ShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ── Individual shimmer box ───────────────────────────────────────────────────

/// A rounded rectangle that sweeps a highlight gradient using the parent
/// [ShimmerScope]'s controller. Falls back to a static grey if no scope
/// is found (e.g. in isolated widget tests).
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  final double width;
  final double height;
  final double borderRadius;

  static const _base = Color(0xFFE8ECF0);
  static const _highlight = Color(0xFFF5F7FA);

  @override
  Widget build(BuildContext context) {
    final scope = ShimmerScope._of(context);
    if (scope == null) {
      return _staticBox();
    }
    return AnimatedBuilder(
      animation: scope.controller,
      builder: (_, __) {
        final t = scope.controller.value;
        // Sweep the highlight from left-edge to right-edge.
        final begin = Alignment(-2 + t * 4, 0);
        final end = Alignment(-1 + t * 4, 0);
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: begin,
              end: end,
              colors: const [_base, _highlight, _base],
            ),
          ),
        );
      },
    );
  }

  Widget _staticBox() => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: _base,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      );
}
