import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nudge/features/auth/presentation/controllers/auth_controller.dart';

/// This is an EXAMPLE of how to use AuthController in your login screen
/// You can integrate this logic into your existing login screen

class ExampleLoginScreen extends StatefulWidget {
  const ExampleLoginScreen({super.key});

  @override
  State<ExampleLoginScreen> createState() => _ExampleLoginScreenState();
}

class _ExampleLoginScreenState extends State<ExampleLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authController = Get.find<AuthController>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in all fields',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final success = await _authController.signIn(
      email: email,
      password: password,
    );

    if (success) {
      // Navigate to home screen
      Get.offAllNamed('/home'); // Replace with your route
    } else {
      // Show error message
      Get.snackbar(
        'Login Failed',
        _authController.errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Example')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Email field
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            
            // Password field
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            
            // Login button with loading state
            Obx(() {
              return ElevatedButton(
                onPressed: _authController.isLoading ? null : _handleLogin,
                child: _authController.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Login'),
              );
            }),
            
            const SizedBox(height: 16),
            
            // Forgot password
            TextButton(
              onPressed: () async {
                final email = _emailController.text.trim();
                if (email.isEmpty) {
                  Get.snackbar('Error', 'Please enter your email');
                  return;
                }
                
                final success = await _authController.resetPassword(
                  email: email,
                );
                
                if (success) {
                  Get.snackbar(
                    'Success',
                    'Password reset email sent',
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                }
              },
              child: const Text('Forgot Password?'),
            ),
            
            // Sign up link
            TextButton(
              onPressed: () {
                // Navigate to sign up screen
                Get.toNamed('/signup'); // Replace with your route
              },
              child: const Text('Don\'t have an account? Sign Up'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Example Sign Up Screen
class ExampleSignUpScreen extends StatefulWidget {
  const ExampleSignUpScreen({super.key});

  @override
  State<ExampleSignUpScreen> createState() => _ExampleSignUpScreenState();
}

class _ExampleSignUpScreenState extends State<ExampleSignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _authController = Get.find<AuthController>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final phone = _phoneController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Email and password are required');
      return;
    }

    final success = await _authController.signUp(
      email: email,
      password: password,
      firstName: firstName.isEmpty ? null : firstName,
      lastName: lastName.isEmpty ? null : lastName,
      phone: phone.isEmpty ? null : phone,
    );

    if (success) {
      // Navigate to home screen or verification screen
      Get.offAllNamed('/home'); // Replace with your route
    } else {
      Get.snackbar(
        'Sign Up Failed',
        _authController.errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up Example')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'First Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _lastNameController,
              decoration: const InputDecoration(
                labelText: 'Last Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone (optional)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            
            Obx(() {
              return ElevatedButton(
                onPressed: _authController.isLoading ? null : _handleSignUp,
                child: _authController.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Sign Up'),
              );
            }),
            
            const SizedBox(height: 16),
            
            TextButton(
              onPressed: () {
                Get.back();
              },
              child: const Text('Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}
