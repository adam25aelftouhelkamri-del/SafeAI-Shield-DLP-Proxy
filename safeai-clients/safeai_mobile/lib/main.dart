import 'package:material_ui/material_ui.dart';
import 'package:safeai_mobile/screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // TODO 2: title → 'SafeAI Shield'
      title: 'SafeAI Shield',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // TODO 3: home : const LoginScreen()
      home: const LoginScreen(),
    );
  }
}
