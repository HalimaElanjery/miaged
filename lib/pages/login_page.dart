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
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    final form = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                const Text('MIAGED / STUDIO', style: TextStyle(fontSize: 11, color: kGrey, letterSpacing: 2)),
                const SizedBox(height: 42),
                const Text(
                  'Le style, en toute simplicité.',
                  style: TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.w600, letterSpacing: -1),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Connectez-vous pour découvrir la collection.',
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
                      : const Text('Se connecter'),
                ),
              ],
          ),
        ),
      ),
    );
    return Scaffold(
      appBar: isWide ? null : AppBar(title: const Text('MIAGED')),
      body: isWide
          ? Row(children: [
              Expanded(child: Stack(fit: StackFit.expand, children: [
                Image.network('https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1400&q=85', fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: kSoft)),
                Container(color: Colors.black.withValues(alpha: .25)),
                const Positioned(left: 48, bottom: 52, child: Text('NOUVELLE SAISON\nLIGNES ESSENTIELLES', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.4, letterSpacing: 2, fontWeight: FontWeight.w600))),
              ])),
              Expanded(child: form),
            ])
          : form,
    );
  }
}
