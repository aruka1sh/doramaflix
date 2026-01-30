// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController(); // Для второго пароля
  bool _isLoading = false;

  void _register() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String confirmPassword = _confirmPasswordController.text;

    // 1. Проверка на пустые поля
    if (_usernameController.text.isEmpty || email.isEmpty || password.isEmpty) {
      _showError('Заполните все поля');
      return;
    }

    // 2. Проверка корректности Email (наличие @)
    if (!email.contains('@')) {
      _showError('Введите корректный Email (должен содержать @)');
      return;
    }

    // 3. Проверка совпадения паролей
    if (password != confirmPassword) {
      _showError('Пароли не совпадают');
      return;
    }

    setState(() => _isLoading = true);

    final result = await ApiService.register(
      _usernameController.text.trim(),
      email,
      password,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result != null && result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Регистрация успешна! Теперь войдите.')),
      );
      Navigator.pop(context); 
    } else {
      _showError('Ошибка регистрации. Возможно, этот Email уже занят.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text('Регистрация', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _buildInput(_usernameController, 'Имя пользователя', Icons.person),
            const SizedBox(height: 15),
            _buildInput(_emailController, 'Email', Icons.email, type: TextInputType.emailAddress),
            const SizedBox(height: 15),
            _buildInput(_passwordController, 'Пароль', Icons.lock, obscure: true),
            const SizedBox(height: 15),
            _buildInput(_confirmPasswordController, 'Подтвердите пароль', Icons.lock_outline, obscure: true),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator(color: Colors.red)
                : ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Зарегистрироваться', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String hint, IconData icon, 
      {bool obscure = false, TextInputType type = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}