import 'package:flutter/material.dart';
import 'package:ae2/components/bottom_bar.dart';
import 'package:ae2/Pages/register_page.dart';
import 'package:ae2/providers/task_provider.dart';
import 'package:ae2/services/auth_services.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // declared inside the function so it resets every call, not wired to the ui yet
    bool _isLoading = false;
    final email = _usernameController.text.trim();
    final password = _passwordController.text;
    // do nothing if either box is empty
    if (email.isEmpty || password.isEmpty) return;

    setState(() => _isLoading = true);
    final ok = await AuthService.login(email, password);
    // screen could be closed during the await so check mounted
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (ok) {
      // clear any tasks left over from the last user
      context.read<TaskProvider>().clear();
      // admins and students get sent to different home pages
      Navigator.of(context).pushReplacementNamed(
        AuthService.role == 'admin' ? AdminRoutes.home : '/home',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed. Check your credentials.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // nudge the logo up a bit, it had too much space above
                Transform.translate(
                  offset: const Offset(0, -15),
                  child: Image.asset('assets/tutorly_logo.png', height: 160),
                ),

                const Text(
                  'Log in to your account',
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _login,
                    child: const Text('Log in'),
                  ),
                ),

                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                  ),
                  child: const Text("Register here"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
