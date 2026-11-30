import 'package:material_ui/material_ui.dart';
// 1. import your login screen file (it's in the screens folder, next to main.dart)
import 'package:safeai_desktop/screens/login_screen.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // 2. a title for the app, e.g. 'SafeAI Shield Admin'
      title: 'SafeAI Shield Admin',

      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),

      // 3. the first screen: your LoginScreen (instead of MyHomePage)
      home: const LoginScreen(),
    );
  }
}

// 4. delete everything below MyApp: the classes MyHomePage and _MyHomePageState