import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/fade_route.dart';

import '../theme.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final login = _loginCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (login.isEmpty || password.isEmpty) {
      debugPrint('Login ou mot de passe vide');
      setState(
        () => _error = 'Veuillez saisir votre login et votre mot de passe',
      );
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(login)
          .get();

      if (doc.exists && doc.data()?['password'] == password) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          fadeRoute(HomePage(login: login)),
        );
        return;
      }
      debugPrint('Utilisateur inconnu ou mot de passe incorrect');
      setState(() => _error = 'Login ou mot de passe incorrect');
    } catch (e) {
      debugPrint('Erreur de connexion : $e');
      setState(() => _error = 'Connexion impossible, réessayez');
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MIAGED')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'IDENTIFIEZ-VOUS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Connectez-vous pour accéder à la boutique.',
                  style: TextStyle(color: kGrey, fontSize: 13),
                ),
                const SizedBox(height: 36),
                TextField(
                  controller: _loginCtrl,
                  decoration: const InputDecoration(labelText: 'Login'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  onSubmitted: (_) => _connect(),
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: Color(0xFFB3261E),
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _loading ? null : _connect,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('SE CONNECTER'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
