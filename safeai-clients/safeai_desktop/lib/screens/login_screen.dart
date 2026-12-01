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
    });

    // null = login OK, a String = the error to show
    String? answer = await authService.login(username, password);

    // the screen may have closed while we were waiting
    if (!mounted) {
      return;
    }

    if (answer != null) {
      setState(() {
        errorMessage = answer;
      });
    } else {
      // US-05 step 3: login OK → now check the role
      // TODO 1: String? role = ... await the getRole() of authService
      String? role=await authService.getRole();

      // TODO 2: if the screen is no longer mounted, return
      if(!mounted){
        return;
      }

      // TODO 3: if role is exactly 'admin':
      //         else:
      //           a) await authService.logout()   ← a non-admin must not keep the tokens
      //           b) setState → errorMessage = 'Acceso denegado: solo administradores'
      if(role=="admin"){
        print('Admin OK: $username');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen(username: username)),
        );
      }else{
        setState(() {
                  errorMessage='Acceso denegado: solo administradores';
                });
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
      appBar: AppBar(
        title: const Text('SafeAI Shield — Admin'),
      ),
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
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                  ),
                ),
              if (errorMessage != null) const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _onLoginPressed,
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}