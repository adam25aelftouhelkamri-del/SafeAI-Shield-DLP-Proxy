import 'package:material_ui/material_ui.dart';
import 'package:safeai_core/safeai_core.dart';
import 'package:safeai_mobile/screens/chat_screen.dart';

// TODO 5 (step 4): import the chat screen when it exists

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // the error message (null = no error)
  String? errorMessage;
  bool isLoading = false;

  final AuthService authService = AuthService();

  // TODO 1: a function bool _isValidEmail(String email)
  //         that returns true if the email has a valid format (see RegExp explanation)
  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  void _onLoginPressed() async {
    String email = emailController.text.trim();
    String password = passwordController.text;

    // empty field → show the error and stop
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Rellena todos los campos';
      });
      return;
    }

    // TODO 2: if the email is NOT valid (use _isValidEmail with !)
    //         → setState errorMessage = 'Formato de correo no válido', then return
    if (!_isValidEmail(email)) {
      setState(() {
        errorMessage = 'Formato de correo no válido';
      });
      return;
    }

    setState(() {
      errorMessage = null;
      isLoading = true;
    });

    // null = login OK, a String = the error to show
    String? answer = await authService.login(email, password);

    if (!mounted) {
      return;
    }

    if (answer != null) {
      setState(() {
        errorMessage = answer;
        isLoading = false;
      });
    } else {
      // login OK → any employee can enter (no role check here)
      print('Login OK: $email');
      // TODO 6 (step 4): Navigator.pushReplacement → ChatScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => ChatScreen(email: email)),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SafeAI Shield')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Iniciar sesión',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              TextField(
                controller: emailController,
                // TODO 3: keyboardType → TextInputType.emailAddress
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              if (errorMessage != null)
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
              if (errorMessage != null) const SizedBox(height: 16),

              // TODO 4: make the button full width → wrap it in SizedBox(width: double.infinity, child: ...)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _onLoginPressed,
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Entrar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
