import 'package:material_ui/material_ui.dart';

import 'screens/topic_list_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.loadFromStorage();
  runApp(MyApp(appState: appState));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppState _appState = widget.appState ?? AppState();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
    );
  }
}
