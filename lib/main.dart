import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'models/topic.dart';
import 'screens/topic_detail_screen.dart';
import 'screens/topic_list_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Entry point: loads saved bookmarks and best scores before showing the UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  try {
    await appState.load();
  } catch (_) {
    // AppStorage already swallows storage errors; keep startup resilient even
    // if a custom storage implementation throws.
  }
  runApp(MyApp(appState: appState));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.appState});

  /// State loaded before [runApp]. When omitted (for example in tests or
  /// previews) the app creates its own state and loads it before showing the
  /// first screen.
  final AppState? appState;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppState _appState;
  late final bool _ownsAppState;
  late final Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _ownsAppState = widget.appState == null;
    _appState = widget.appState ?? AppState();
    _loadFuture = _appState.isLoaded ? Future<void>.value() : _loadState();
  }

  Future<void> _loadState() async {
    try {
      await _appState.load();
    } catch (_) {
      // Never block the UI on a storage failure; the app starts with whatever
      // state is available.
    }
  }

  @override
  void dispose() {
    if (_ownsAppState) {
      _appState.dispose();
    }
    super.dispose();
  }

  void _openTopics(BuildContext context) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TopicListScreen(
            appState: _appState,
            onTopicTap: (topic) => _openTopic(context, topic),
          ),
        ),
      ),
    );
  }

  void _openTopic(BuildContext context, Topic topic) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TopicDetailScreen(topic: topic, appState: _appState),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AwareVA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          final ready =
              _appState.isLoaded ||
              snapshot.connectionState == ConnectionState.done;
          if (!ready) {
            return const _AppLoadingScreen();
          }
          return Builder(
            builder: (context) =>
                WelcomeScreen(onExplore: () => _openTopics(context)),
          );
        },
      ),
    );
  }
}

class _AppLoadingScreen extends StatelessWidget {
  const _AppLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: ValueKey('app-loading'),
      body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
}
