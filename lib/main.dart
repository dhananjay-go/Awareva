import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screens/topic_detail_screen.dart';
import 'screens/topic_list_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.load();
  runApp(MyApp(appState: appState));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.appState});

  /// State loaded before [runApp]. When omitted (for example in tests or
  /// previews) the app creates its own state and loads it on startup.
  final AppState? appState;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppState _appState;
  late final bool _ownsAppState;

  @override
  void initState() {
    super.initState();
    _ownsAppState = widget.appState == null;
    _appState = widget.appState ?? AppState();
    if (!_appState.isLoaded) {
      unawaited(_appState.load());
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicListScreen(
          appState: _appState,
          onTopicTap: (topic) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    TopicDetailScreen(topic: topic, appState: _appState),
              ),
            );
          },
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
      home: Builder(
        builder: (context) =>
            WelcomeScreen(onExplore: () => _openTopics(context)),
      ),
    );
  }
}
