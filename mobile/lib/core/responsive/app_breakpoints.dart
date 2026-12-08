import 'package:material_ui/material_ui.dart';

enum ScreenSizeClass { compact, medium, expanded }

abstract final class AppBreakpoints {
  static const double mediumMinWidth = 600;
  static const double expandedMinWidth = 1024;
  static const double maxReadingWidth = 760;
  static const double maxContentWidth = 1200;

  static ScreenSizeClass ofWidth(double width) {
    if (width >= expandedMinWidth) return ScreenSizeClass.expanded;
    if (width >= mediumMinWidth) return ScreenSizeClass.medium;
    return ScreenSizeClass.compact;
  }

  static ScreenSizeClass of(BuildContext context) {
    return ofWidth(MediaQuery.sizeOf(context).width);
  }

  static EdgeInsets pagePadding(ScreenSizeClass sizeClass) {
    return switch (sizeClass) {
      ScreenSizeClass.compact => const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ScreenSizeClass.medium => const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      ScreenSizeClass.expanded => const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
    };
  }

  static int gridColumns(ScreenSizeClass sizeClass) {
    return switch (sizeClass) {
      ScreenSizeClass.compact => 1,
      ScreenSizeClass.medium => 2,
      ScreenSizeClass.expanded => 3,
    };
  }
}

final class ResponsiveContentContainer extends StatelessWidget {
  const ResponsiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
  });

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