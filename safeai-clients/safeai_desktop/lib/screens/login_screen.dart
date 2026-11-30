import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // two controllers: one for each text field
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  // the error message (null = no error)
  String? errorMessage;

  // what happens when the button is pressed
  void _onLoginPressed() {
    String username = usernameController.text.trim();
    String password = passwordController.text;

    // if one is empty → show the error and stop
    if (username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Please fill in all fields';
      });
      return;
    }

    // otherwise → clear the error
    setState(() {
      errorMessage = null; // CHANGED: null instead of ""
    });
    print('Login pressed: $username');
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
              const SizedBox(height: 24), // CHANGED: spacing

              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(), // CHANGED: same border as the password
                ),
              ),
              const SizedBox(height: 16), // CHANGED: spacing

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16), // CHANGED: spacing

              // the error, ONLY if there is one
              if (errorMessage != null) // CHANGED: simpler condition
                Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                  ),
                ),
              if (errorMessage != null) const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _onLoginPressed, // CHANGED: shorter form
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}