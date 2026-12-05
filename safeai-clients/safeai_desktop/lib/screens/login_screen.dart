import 'package:material_ui/material_ui.dart';
import 'package:safeai_core/safeai_core.dart';
import 'package:safeai_desktop/screens/dashboard_screen.dart';

// Pantalla de login del administrador: solo el rol "admin" puede entrar
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  // mensaje de error (null = sin error)
  String? errorMessage;
  bool isLoading = false;

  final AuthService authService = AuthService();

  void _onLoginPressed() async {
    String username = usernameController.text.trim();
    String password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Rellena todos los campos';
      });
      return;
    }

    setState(() {
      errorMessage = null;
      isLoading = true;
    });

    // null = login correcto; un String = el error que se muestra
    String? answer = await authService.login(username, password);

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

    // login correcto → se pregunta al servidor el rol del usuario
    String? role = await authService.getRole();

    if (!mounted) {
      return;
    }

    if (role == 'admin') {
      print('Acceso de administrador: $username');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardScreen(username: username),
        ),
      );
    } else {
      setState(() {
        errorMessage = 'Acceso denegado: solo administradores';
        isLoading = false;
      });
      // un usuario que no es admin no debe conservar los tokens
      await authService.logout();
    }
  }

  // liberar los controladores cuando la pantalla desaparece
  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SafeAI Shield — Admin')),
      body: Center(
        child: SizedBox(
          width: 400,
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
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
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

              ElevatedButton(
                onPressed: isLoading ? null : _onLoginPressed,
                child: isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Entrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}