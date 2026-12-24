import 'package:material_ui/material_ui.dart';

import '../models/topic.dart';
import '../theme/app_theme.dart';

/// Compact, scannable revision view for a topic.
///
/// Shows only the topic's key points and law references so the essentials can
/// be reviewed at a glance. Summary, explanation and examples are intentionally
/// left to the topic detail screen.
class ReferenceScreen extends StatelessWidget {
  const ReferenceScreen({super.key, required this.topic});

  final Topic topic;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasKeyPoints = topic.keyPoints.isNotEmpty;
    final hasLawReferences = topic.lawReferences.isNotEmpty;
    final hasNotes = hasKeyPoints || hasLawReferences;

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Reference')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.title,
                    style: textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (!hasNotes)
                    Text(
                      'No quick reference notes for this topic.',
                      style: textTheme.bodyMedium,
                    )
                  else ...[
                    if (hasKeyPoints) ...[
                      const _SectionHeading(
                        title: 'Key Points',
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.statusGreen,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _CompactCard(
                        children: [
                          for (final point in topic.keyPoints)
                            _CompactRow(
                              icon: Icons.check_circle_rounded,
                              iconColor: AppColors.statusGreen,
                              text: point,
                            ),
                        ],
                      ),
                    ],
                    if (hasKeyPoints && hasLawReferences)
                      const SizedBox(height: AppSpacing.lg),
                    if (hasLawReferences) ...[
                      const _SectionHeading(
                        title: 'Law References',
                        icon: Icons.menu_book_rounded,
                        iconColor: AppColors.primary,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _CompactCard(
                        children: [
                          for (final reference in topic.lawReferences)
                            _CompactRow(
                              icon: Icons.menu_book_rounded,
                              iconColor: AppColors.primary,
                              text: reference,
                            ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _CompactRow extends StatelessWidget {
  const _CompactRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textPrimary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
