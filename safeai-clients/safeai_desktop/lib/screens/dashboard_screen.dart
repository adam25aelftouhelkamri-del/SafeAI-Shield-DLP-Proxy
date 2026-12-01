import 'package:material_ui/material_ui.dart';

// A placeholder for now: the real dashboard comes in later user stories
class DashboardScreen extends StatelessWidget {
  final String username;

  const DashboardScreen({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SafeAI Shield — Dashboard'),
      ),
      body: Center(
        child: Text('Bienvenido, $username', style: TextStyle(fontSize: 24)),
      ),
    );
  }
}