import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screens/topic_list_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = await _createAppState();
  runApp(MyApp(appState: appState));
}

Future<AppState> _createAppState() async {
  final appState = AppState();
  await appState.loadFromStorage();
  return appState;
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppState _appState;
  bool _ownsAppState = false;

  @override
  void initState() {
    super.initState();
    final provided = widget.appState;
    if (provided != null) {
      _appState = provided;
    } else {
      _appState = AppState();
      _ownsAppState = true;
      unawaited(_appState.loadFromStorage());
    }
  }

  @override
  void dispose() {
    if (_ownsAppState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: _appState,
      child: MaterialApp(
        title: 'Awareva',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => WelcomeScreen(
            onExploreTopics: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TopicListScreen(appState: _appState),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
