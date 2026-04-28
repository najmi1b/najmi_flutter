import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // Controllers same as your early class code
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final nameController = TextEditingController();
  final auth = FirebaseAuth.instance;

  Future<void> signUp() async {
    String email = emailController.text.trim();
    String password = passController.text.trim();

    if(email.isEmpty || password.isEmpty || !email.contains('@')){
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields correctly'))
      );
      return;
    }

    try {
      await auth.createUserWithEmailAndPassword(email: email, password: password);
      await auth.signOut(); // Ensure they have to login manually
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Success! Please login.'))
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Matching the clean, simple background of the login page
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Multimedia 1: Matching Icon Style
              const Icon(Icons.person_add_outlined, size: 80, color: Color(0xff0052ff)),
              const SizedBox(height: 20),
              const Text(
                  "Create Account",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 30),

              // Inputs matching your LoginPage style
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                      labelText: "Full Name",
                      border: OutlineInputBorder()
                  )
              ),
              const SizedBox(height: 20),

              TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder()
                  )
              ),
              const SizedBox(height: 20),

              TextField(
                  controller: passController,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: "Password",
                      border: OutlineInputBorder()
                  )
              ),

              const SizedBox(height: 30),

              // Button matching LoginPage width and style
              SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                      onPressed: signUp,
                      child: const Text("Register")
                  )
              ),

              const SizedBox(height: 10),

              // Navigation back to Login
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Already have an account? Login")
              )
            ],
          ),
        ),
      ),
    );
  }
}