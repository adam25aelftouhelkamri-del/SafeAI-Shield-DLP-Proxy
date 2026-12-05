import 'package:material_ui/material_ui.dart';
import 'package:safeai_desktop/screens/login_screen.dart';

// App de escritorio para administradores: empieza en la pantalla de login
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeAI Shield Admin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const LoginScreen(),
    );
  }
}