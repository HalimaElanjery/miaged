import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'add_clothing_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final String login;
  const ProfilePage({super.key, required this.login});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _loginCtrl;
  final _passwordCtrl = TextEditingController();
  final _birthdayCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _hidden = true;
  String _cityLabel = '';

  DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance.collection('users').doc(widget.login);

  @override
  void initState() {
    super.initState();
    _loginCtrl = TextEditingController(text: widget.login);
    _load();
  }

  @override
  void dispose() {
    _loginCtrl.dispose();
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
      _cityLabel = _cityCtrl.text;
    } catch (e) {
      debugPrint('Erreur chargement profil : $e');
    }
    if (mounted) setState(() => _loading = false);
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
    setState(() => _saving = true);
    try {
      await _doc.update({
        'password': _passwordCtrl.text,
        'birthday': _birthdayCtrl.text,
        'address': _addressCtrl.text,
        'postalCode': _postalCtrl.text,
        'city': _cityCtrl.text,
      });
      if (!mounted) return;
      setState(() => _cityLabel = _cityCtrl.text);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('PROFIL ENREGISTRÉ')));
    } catch (e) {
      debugPrint('Erreur sauvegarde profil : $e');
    }
    if (mounted) setState(() => _saving = false);
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 4),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 2,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                color: kSoft,
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: kBlack,
                      child: Text(
                        widget.login.isEmpty
                            ? '?'
                            : widget.login[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.login.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    if (_cityLabel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        _cityLabel,
                        style: const TextStyle(fontSize: 12, color: kGrey),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _section('INFORMATIONS PERSONNELLES'),
                    TextField(
                      controller: _loginCtrl,
                      readOnly: true,
                      style: const TextStyle(color: kGrey),
                      decoration: const InputDecoration(labelText: 'Login'),
                    ),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: _hidden,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _hidden
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                          ),
                          onPressed: () => setState(() => _hidden = !_hidden),
                        ),
                      ),
                    ),
                    TextField(
                      controller: _birthdayCtrl,
                      readOnly: true,
                      onTap: _pickBirthday,
                      decoration: const InputDecoration(
                        labelText: 'Anniversaire',
                        suffixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                        ),
                      ),
                    ),
                    _section('ADRESSE DE LIVRAISON'),
                    TextField(
                      controller: _addressCtrl,
                      decoration: const InputDecoration(labelText: 'Adresse'),
                    ),
                    TextField(
                      controller: _postalCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(5),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Code Postal',
                      ),
                    ),
                    TextField(
                      controller: _cityCtrl,
                      decoration: const InputDecoration(labelText: 'Ville'),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: const Text('VALIDER'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddClothingPage(),
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('AJOUTER UN VÊTEMENT'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: _logout,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFB3261E),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text(
                          'SE DÉCONNECTER',
                          style: TextStyle(
                            letterSpacing: 2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
