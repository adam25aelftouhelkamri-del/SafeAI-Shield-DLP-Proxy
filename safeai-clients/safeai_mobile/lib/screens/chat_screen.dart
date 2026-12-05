import 'package:material_ui/material_ui.dart';

// Pantalla provisional del chat: el chat real con la IA llega en US-12
class ChatScreen extends StatelessWidget {
  final String email;

  const ChatScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente IA'),
      ),
      body: Center(
        child: Text('Hola, $email', style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}