import 'package:material_ui/material_ui.dart';

// Placeholder: the real chat with the AI comes in US-12
class ChatScreen extends StatelessWidget {
  // TODO A: a final String email field
  final String email;

  // TODO B: a const constructor with super.key and required this.email
  const ChatScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    // TODO C: return a Scaffold with:
    //   appBar: AppBar with title 'Asistente IA'
    //   body: Center → Text('Hola, $email'), fontSize 24
    return Scaffold(
      appBar: AppBar(
        title: Text('Asistente IA'),
      ),
      body: Center(
        child: Text('Hola, $email'),
      ),
    );
  }
}