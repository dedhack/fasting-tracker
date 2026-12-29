import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FastingTrackerApp());
}

class FastingTrackerApp extends StatefulWidget {
  final AppState? initialState;

  const FastingTrackerApp({super.key, this.initialState});

  @override
  State<FastingTrackerApp> createState() => _FastingTrackerAppState();
}

class _FastingTrackerAppState extends State<FastingTrackerApp> {
  late final AppState _appState;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.initialState == null;
    _appState = widget.initialState ?? AppState();
    if (!_appState.initialized) {
      _appState.init();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'Fasting Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _appState.themeMode,
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
