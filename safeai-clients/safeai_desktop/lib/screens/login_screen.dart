import 'package:material_ui/material_ui.dart';
import 'package:safeai_core/safeai_core.dart';
// TODO 1: import the safeai_core package, to use AuthService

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

  // TODO 2: an AuthService field, to call login()
  final AuthService authService = AuthService();



  // what happens when the button is pressed
  void _onLoginPressed() async {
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
      errorMessage = null;
    });

    // TODO 3: call login() with await, and store its answer in a String? variable
    String? answer= await authService.login(username, password);

    // TODO 4: if the screen was closed while waiting (!mounted) → stop
    if(!mounted){
      return;
    }


    // TODO 5: if the answer is not null → show it as the error (inside setState)
    //         otherwise → print 'Login OK: <username>' (step 3 will check the role)
    if(answer!=null){
      setState(() {
        errorMessage = answer;
            });
    }else{
      print('Login OK: $username');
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