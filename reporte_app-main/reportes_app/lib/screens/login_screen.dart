import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final width = MediaQuery.of(context).size.width * 0.33;

    Future<void> _iniciarSesion() async {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('correo');
      final savedPassword = prefs.getString('password');

      if (savedEmail == null || savedPassword == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No hay usuarios registrados")),
        );
        return;
      }

      if (emailController.text.trim() == savedEmail &&
          passwordController.text.trim() == savedPassword) {
        Navigator.pushNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Correo o contraseña incorrectos")),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Iniciar Sesión")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: width,
                child: CustomInput(
                  label: "Correo",
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              SizedBox(
                width: width,
                child: CustomInput(
                  label: "Contraseña",
                  controller: passwordController,
                  isPassword: true,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: width * 0.6,
                child: CustomButton(
                  texto: "Iniciar Sesión",
                  onPressed: _iniciarSesion,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: width * 0.6,
                child: CustomButton(
                  texto: "Obtener GPS",
                  onPressed: () {
                    Navigator.pushNamed(context, '/nueva');
                  },
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/registro');
                },
                child: const Text("¿No tienes cuenta? Regístrate"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
