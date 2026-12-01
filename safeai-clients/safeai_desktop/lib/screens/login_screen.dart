import 'package:material_ui/material_ui.dart';
import 'package:safeai_core/safeai_core.dart';
import 'package:safeai_desktop/screens/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  // the error message (null = no error)
  String? errorMessage;

  // TODO 1: a bool isLoading, starting at false
  bool isLoading = false;

  final AuthService authService = AuthService();

  void _onLoginPressed() async {
    String username = usernameController.text.trim();
    String password = passwordController.text;

    // empty field → show the error and stop
    if (username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Please fill in all fields';
      });
      return;
    }

    setState(() {
      errorMessage = null;
      // TODO 2: isLoading becomes true (we start waiting)
      isLoading = true;
    });

    // null = login OK, a String = the error to show
    await Future.delayed(Duration(seconds: 2));
    String? answer = await authService.login(username, password);

    // the screen may have closed while we were waiting
    if (!mounted) {
      return;
    }

    if (answer != null) {
      setState(() {
        errorMessage = answer;
        // TODO 3: isLoading back to false
        isLoading = false;
      });
    } else {
      // login OK → ask the server for the role
      String? role = await authService.getRole();

      if (!mounted) {
        return;
      }

      // only admins can enter
      if (role == "admin") {
        print('Admin OK: $username');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardScreen(username: username),
          ),
        );
      } else {
        setState(() {
          errorMessage = 'Acceso denegado: solo administradores';
          // TODO 4: isLoading back to false
          isLoading = false;
        });
        // a non-admin must not keep the tokens
        await authService.logout();
      }
    }
  }

  // free the controllers when the screen disappears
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
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // the error, ONLY if there is one
              if (errorMessage != null)
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                ),
              if (errorMessage != null) const SizedBox(height: 16),

              ElevatedButton(
                // TODO 5: if isLoading → null (disabled), otherwise → _onLoginPressed
                onPressed: isLoading ? null : _onLoginPressed,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
