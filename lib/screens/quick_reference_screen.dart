import 'package:material_ui/material_ui.dart';

import '../models/topic.dart';
import '../theme/app_theme.dart';

/// Condensed revision view for a topic: summary, key points and law references.
class QuickReferenceScreen extends StatelessWidget {
  const QuickReferenceScreen({super.key, required this.topic});

  final Topic topic;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasNotes =
        topic.keyPoints.isNotEmpty || topic.lawReferences.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Reference')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.category.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    topic.title,
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 28,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      topic.summary,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.55,
                      ),
                    ),
                  ),
                  if (!hasNotes) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'No quick reference notes for this topic.',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                  if (topic.keyPoints.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    const _SectionTitle('Key Points'),
                    const SizedBox(height: AppSpacing.md),
                    for (var i = 0; i < topic.keyPoints.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      _KeyPointRow(text: topic.keyPoints[i]),
                    ],
                  ],
                  if (topic.lawReferences.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    const _SectionTitle('Law References'),
                    const SizedBox(height: AppSpacing.md),
                    for (var i = 0; i < topic.lawReferences.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      _LawReferenceRow(reference: topic.lawReferences[i]),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Back to Topic'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: const BoxDecoration(
            color: AppColors.accent,
            borderRadius: AppRadius.pillAll,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _KeyPointRow extends StatelessWidget {
  const _KeyPointRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: AppColors.statusGreen,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _LawReferenceRow extends StatelessWidget {
  const _LawReferenceRow({required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.button,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.menu_book_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              reference,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textPrimary, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
