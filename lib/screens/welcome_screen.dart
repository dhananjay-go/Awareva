import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onLogin,
    required this.onExplore,
  });

  final VoidCallback onLogin;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppTheme.gold.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.gold, width: 2),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 48,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Awareva',
                style: TextStyle(
                  color: AppTheme.cream,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'know your rights. Learn Safety.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.goldLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              AppButton(
                label: 'Login',
                icon: Icons.login,
                onPressed: onLogin,
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Explore',
                icon: Icons.explore_outlined,
                isOutlined: true,
                onPressed: onExplore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
