import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'add_clothing_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final String login;

  const ProfilePage({super.key, required this.login});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _passwordCtrl = TextEditingController();
  final _birthdayCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  bool _loading = true;

  DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance.collection('users').doc(widget.login);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _birthdayCtrl.dispose();
    _addressCtrl.dispose();
    _postalCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = (await _doc.get()).data() ?? {};

      _passwordCtrl.text = data['password'] ?? '';
      _birthdayCtrl.text = data['birthday'] ?? '';
      _addressCtrl.text = data['address'] ?? '';
      _postalCtrl.text = data['postalCode'] ?? '';
      _cityCtrl.text = data['city'] ?? '';
    } catch (e) {
      debugPrint('Erreur chargement profil : $e');
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickBirthday() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      final d = date.day.toString().padLeft(2, '0');
      final m = date.month.toString().padLeft(2, '0');

      _birthdayCtrl.text = '$d/$m/${date.year}';
    }
  }

  Future<void> _save() async {
    try {
      await _doc.update({
        'password': _passwordCtrl.text,
        'birthday': _birthdayCtrl.text,
        'address': _addressCtrl.text,
        'postalCode': _postalCtrl.text,
        'city': _cityCtrl.text,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profil enregistré')));
    } catch (e) {
      debugPrint('Erreur sauvegarde profil : $e');
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _addClothing() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddClothingPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: TextEditingController(text: widget.login),
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Login'),
          ),

          TextField(
            controller: _passwordCtrl,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),

          TextField(
            controller: _birthdayCtrl,
            readOnly: true,
            onTap: _pickBirthday,
            decoration: const InputDecoration(labelText: 'Anniversaire'),
          ),

          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(labelText: 'Adresse'),
          ),

          TextField(
            controller: _postalCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Code Postal'),
          ),

          TextField(
            controller: _cityCtrl,
            decoration: const InputDecoration(labelText: 'Ville'),
          ),

          const SizedBox(height: 24),

          // Bouton Ajouter un vêtement
          ElevatedButton(
            onPressed: _addClothing,
            child: const Text('Ajouter un vêtement'),
          ),

          const SizedBox(height: 12),

          // Bouton Valider
          ElevatedButton(onPressed: _save, child: const Text('Valider')),

          const SizedBox(height: 12),

          // Bouton Déconnexion
          ElevatedButton(
            onPressed: _logout,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}
