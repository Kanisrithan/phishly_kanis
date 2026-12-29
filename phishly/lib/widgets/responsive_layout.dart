import 'package:flutter/material.dart';

/// Responsive breakpoint utilities using MediaQuery and LayoutBuilder
/// to keep Phishly consistent across compact phones, large phones, and tablets.
class ResponsiveBreakpoints {
  ResponsiveBreakpoints._();

  static const double tablet = 600;
  static const double desktop = 1024;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tablet;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tablet &&
      MediaQuery.sizeOf(context).width < desktop;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;

  static EdgeInsets screenPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktop) {
      return const EdgeInsets.symmetric(horizontal: 36, vertical: 20);
    }
    if (width >= tablet) {
      return const EdgeInsets.symmetric(horizontal: 28, vertical: 18);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 14);
  }
}

/// Centers content with a comfortable max width on larger screens while
/// filling phone screens cleanly without overflow.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 760,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding != null
            ? Padding(padding: padding!, child: child)
            : child,
      ),
    );
  }
}
