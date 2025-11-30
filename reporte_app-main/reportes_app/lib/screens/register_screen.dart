import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.6;

    final nombreController = TextEditingController();
    final correoController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmarPasswordController = TextEditingController();

    Future<void> _guardarDatos() async {
      if (correoController.text.isEmpty ||
          passwordController.text.isEmpty ||
          confirmarPasswordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Por favor, llena todos los campos")),
        );
        return;
      }

      if (passwordController.text != confirmarPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Las contraseñas no coinciden")),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('correo', correoController.text.trim());
      await prefs.setString('password', passwordController.text.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registro exitoso")),
      );

      Navigator.pop(context); 
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Registro")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SizedBox(
                width: width,
                child: CustomInput(
                  label: "Nombre",
                  controller: nombreController,
                ),
              ),
              SizedBox(
                width: width,
                child: CustomInput(
                  label: "Correo",
                  controller: correoController,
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
              SizedBox(
                width: width,
                child: CustomInput(
                  label: "Confirmar Contraseña",
                  controller: confirmarPasswordController,
                  isPassword: true,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: width * 0.33,
                child: CustomButton(
                  texto: "Registrarse",
                  onPressed: _guardarDatos,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("¿Ya tienes cuenta? Inicia Sesión"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
