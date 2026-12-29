import 'package:material_ui/material_ui.dart';
import 'core/theme.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  appState.loadFromStorage();
  runApp(TameerProApp(appState: appState));
}

class TameerProApp extends StatelessWidget {
  final AppState appState;

  const TameerProApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TameerPro — Construction Super App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: HomeShell(appState: appState),
    );
  }
}
