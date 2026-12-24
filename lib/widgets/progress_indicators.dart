import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/progress.dart';

/// Colour-coded badge showing a topic's quiz progress status.
///
/// Completed is green, In Progress is orange, and Not Started (as well as
/// topics without a quiz) is grey.
class TopicStatusBadge extends StatelessWidget {
  const TopicStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    var foreground = AppColors.textSecondary;
    var background = AppColors.surfaceMuted;
    var icon = Icons.radio_button_unchecked_rounded;

    if (status == topicStatusCompleted) {
      foreground = AppColors.statusGreen;
      background = AppColors.statusGreenSoft;
      icon = Icons.check_circle_rounded;
    } else if (status == topicStatusInProgress) {
      foreground = AppColors.statusOrange;
      background = AppColors.statusOrangeSoft;
      icon = Icons.timelapse_rounded;
    } else if (status == topicStatusNoQuiz) {
      icon = Icons.help_outline_rounded;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: foreground.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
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
              icon,
              key: ValueKey<String>(status),
              size: 16,
              color: foreground,
            ),
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            status,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact chip showing the best score achieved for a topic's quiz.
class BestScoreChip extends StatelessWidget {
  const BestScoreChip({super.key, required this.score, required this.total});

  final int score;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 15,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            'Best score: ${formatScore(score, total)}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
