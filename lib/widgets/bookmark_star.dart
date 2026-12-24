import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Star icon that smoothly scales and fades when the bookmark state changes.
///
/// Unbookmarked topics show an outline star in [unbookmarkedColor]; bookmarked
/// topics show a filled accent-coloured star.
class BookmarkStar extends StatelessWidget {
  const BookmarkStar({
    super.key,
    required this.isBookmarked,
    this.unbookmarkedColor = AppColors.textSecondary,
    this.size = 24,
  });

  final bool isBookmarked;
  final Color unbookmarkedColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Icon(
        isBookmarked ? Icons.star_rounded : Icons.star_border_rounded,
        key: ValueKey<bool>(isBookmarked),
        size: size,
        color: isBookmarked ? AppColors.accent : unbookmarkedColor,
      ),
    );
  }
}
