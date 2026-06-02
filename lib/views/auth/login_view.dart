import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../../services/auth_services.dart';
import '../home_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final authService = AuthServices();

  bool isLoading = false;

  void login() async{
    setState(() => isLoading = true);

    try {
      final result = await authService.login(
        emailController.text,
        passwordController.text
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeView())
      );

      setState(() => isLoading = false);

      print(result);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content : Text("Login Berhasil")),
      );
    } catch (e) {
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content : Text("Login Gagal: $e "))
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),

            SizedBox(height: 20),

            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: "Password"),
            ),

            SizedBox(height: 20),

            isLoading ? CircularProgressIndicator() : ElevatedButton(onPressed: login, child: Text("Login"))
          ],
        )
      ),
    );
  }
}