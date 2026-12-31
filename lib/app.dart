import 'package:material_ui/material_ui.dart';

import 'models/topic.dart';
import 'providers/app_state.dart';
import 'screens/login_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/topic_detail_screen.dart';
import 'screens/topic_list_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

class AwarevaApp extends StatefulWidget {
  const AwarevaApp({super.key});

  @override
  State<AwarevaApp> createState() => _AwarevaAppState();
}

class _AwarevaAppState extends State<AwarevaApp> {
  final AppState _appState = AppState();

  @override
  void initState() {
    super.initState();
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  void _openTopicList(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => _TopicListWrapper(
          appState: _appState,
          onLogout: () async {
            await _appState.logout();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(
                builder: (ctx) => _buildWelcome(ctx),
              ),
              (_) => false,
            );
          },
          onTopicTap: (topic) => _openTopicDetail(context, topic),
        ),
      ),
    );
  }

  void _openTopicDetail(BuildContext context, Topic topic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (detailCtx) => TopicDetailScreen(
          topic: topic,
          appState: _appState,
          onTestKnowledge: () {
            Navigator.of(detailCtx).push(
              MaterialPageRoute<void>(
                builder: (_) => QuizScreen(
                  topic: topic,
                  appState: _appState,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcome(BuildContext context) {
    return Builder(
      builder: (welcomeCtx) => WelcomeScreen(
        onLogin: () {
          Navigator.of(welcomeCtx).push(
            MaterialPageRoute<void>(
              builder: (loginCtx) => LoginScreen(
                onLoginSuccess: () async {
                  await _appState.login();
                  if (!loginCtx.mounted) return;
                  _openTopicList(loginCtx);
                },
              ),
            ),
          );
        },
        onExplore: () => _openTopicList(welcomeCtx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Awareva',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: Builder(builder: _buildWelcome),
    );
  }
}

class _TopicListWrapper extends StatelessWidget {
  const _TopicListWrapper({
    required this.appState,
    required this.onLogout,
    required this.onTopicTap,
  });

  final AppState appState;
  final VoidCallback onLogout;
  final ValueChanged<Topic> onTopicTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TopicListScreen(
          appState: appState,
          onTopicTap: onTopicTap,
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 6,
          right: 8,
          child: IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: AppTheme.cream),
            onPressed: onLogout,
          ),
        ),
      ],
    );
  }
}
