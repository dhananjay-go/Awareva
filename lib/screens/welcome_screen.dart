import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// First screen users see: the AwareVA brand, its tagline and a call to action.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onExplore});

  /// Called when the user taps "Explore Topics".
  ///
  /// The button stays enabled even when this is null so the visual design is
  /// stable; the app currently has no destination screen to navigate to yet.
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppSpacing.pagePadding,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: _WelcomeEmblem()),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'AwareVA',
                    textAlign: TextAlign.center,
                    style: textTheme.displayLarge?.copyWith(
                      fontSize: 40,
                      color: AppColors.primary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Know your rights. Learn safety.',
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      height: 1.45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: Container(
                      width: 56,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: AppRadius.pillAll,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                  FilledButton(
                    onPressed: onExplore ?? () {},
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Explore Topics'),
                        SizedBox(width: AppSpacing.sm),
                        Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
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

/// A navy shield with muted-gold scales of justice inside a soft cream medallion.
class _WelcomeEmblem extends StatelessWidget {
  const _WelcomeEmblem();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 136,
      height: 136,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: const Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.shield_rounded, size: 92, color: AppColors.primary),
            Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Icon(
                Icons.balance_rounded,
                size: 40,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
