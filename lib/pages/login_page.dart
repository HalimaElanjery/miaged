import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final login = _loginCtrl.text.trim();
    final password = _passwordCtrl.text;

    // Champs vides : on ne fait rien, l'appli reste fonctionnelle
    if (login.isEmpty || password.isEmpty) {
      debugPrint('Login ou mot de passe vide');
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(login)
          .get();

      if (doc.exists && doc.data()?['password'] == password) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePage(login: login)),
        );
      } else {
        debugPrint('Utilisateur inconnu ou mot de passe incorrect');
      }
    } catch (e) {
      debugPrint('Erreur de connexion : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MIAGED'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _loginCtrl,
              decoration: const InputDecoration(labelText: 'Login'),
            ),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _connect,
              child: const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}
