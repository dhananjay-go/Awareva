import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/progress_utils.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final TopicStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, String label) = switch (status) {
      TopicStatus.completed => (
          AppTheme.success.withValues(alpha: 0.14),
          AppTheme.success,
          ProgressUtils.topicStatusLabel(status),
        ),
      TopicStatus.inProgress => (
          AppTheme.warning.withValues(alpha: 0.14),
          AppTheme.warning,
          ProgressUtils.topicStatusLabel(status),
        ),
      TopicStatus.notStarted => (
          AppTheme.navy.withValues(alpha: 0.10),
          AppTheme.navy,
          ProgressUtils.topicStatusLabel(status),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
