import 'package:material_ui/material_ui.dart';

import '../models/topic.dart';
import '../theme/app_theme.dart';

/// Displays key points and law references for quick lookup.
class ReferenceScreen extends StatelessWidget {
  const ReferenceScreen({super.key, required this.topic});

  final Topic topic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          '${topic.title} — Reference',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(topic.category, style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.xs),
              Text(
                topic.title,
                style: AppTextStyles.displayTitle.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _ReferenceCard(
                title: 'Key Points',
                icon: Icons.check_circle_outline,
                iconColor: AppColors.statusSuccess,
                items: topic.keyPoints,
              ),
              const SizedBox(height: AppSpacing.md),
              _ReferenceCard(
                title: 'Law References',
                icon: Icons.gavel_outlined,
                iconColor: AppColors.primary,
                items: topic.lawReferences,
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Topic'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: AppSpacing.sm),
                Text(title, style: AppTextStyles.sectionTitle),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Expanded(child: Text(item, style: AppTextStyles.body)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
