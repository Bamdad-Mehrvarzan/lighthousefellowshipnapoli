import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

final class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.fallbackIcon = Icons.church_rounded,
    this.gradientColors = const [AppColors.navy, AppColors.tealAccent],
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final IconData fallbackIcon;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    Widget content;

    if (url == null || url.isEmpty) {
      content = _FallbackBanner(
        icon: fallbackIcon,
        gradientColors: gradientColors,
      );
    } else {
      content = CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (context, _) => _FallbackBanner(
          icon: fallbackIcon,
          gradientColors: gradientColors,
        ),
        errorWidget: (context, _, _) => _FallbackBanner(
          icon: fallbackIcon,
          gradientColors: gradientColors,
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: content,
      ),
    );
  }
}

final class _FallbackBanner extends StatelessWidget {
  const _FallbackBanner({
    required this.icon,
    required this.gradientColors,
  });

  final IconData icon;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          color: AppColors.gold.withValues(alpha: 0.78),
          size: 34,
        ),
      ),
    );
  }
}