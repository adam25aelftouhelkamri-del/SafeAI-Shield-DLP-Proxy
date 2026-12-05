import 'package:material_ui/material_ui.dart';
import 'package:safeai_core/safeai_core.dart';
import 'package:safeai_mobile/screens/chat_screen.dart';

// Pantalla de login del empleado: valida el correo antes de llamar a la API
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // mensaje de error (null = sin error)
  String? errorMessage;
  bool isLoading = false;

  final AuthService authService = AuthService();

  // formato mínimo: texto + @ + texto + . + texto (sin espacios)
  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  void _onLoginPressed() async {
    String email = emailController.text.trim();
    String password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Rellena todos los campos';
      });
      return;
    }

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

    // null = login correcto; un String = el error que se muestra
    String? answer = await authService.login(email, password);

    // la pantalla puede haberse cerrado mientras se esperaba
    if (!mounted) {
      return;
    }

    if (answer != null) {
      setState(() {
        errorMessage = answer;
        isLoading = false;
      });
      return;
    }

    // cualquier empleado puede entrar: aquí no se comprueba el rol
    print('Login correcto: $email');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ChatScreen(email: email)),
    );
  }

  // liberar los controladores cuando la pantalla desaparece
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

              // el error, solo si hay uno
              if (errorMessage != null)
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
              if (errorMessage != null) const SizedBox(height: 16),

              // botón a todo el ancho, más fácil de pulsar en el móvil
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