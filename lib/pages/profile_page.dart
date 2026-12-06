import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets/fade_slide_in.dart';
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
  bool _saved = false;
  bool _hidden = true;
  String _cityLabel = '';
  Timer? _savedTimer;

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
    _savedTimer?.cancel();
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
      final data = (await _doc.get()).data() ?? <String, dynamic>{};
      _passwordCtrl.text = '${data['password'] ?? ''}';
      _birthdayCtrl.text = '${data['birthday'] ?? ''}';
      _addressCtrl.text = '${data['address'] ?? ''}';
      _postalCtrl.text = '${data['postalCode'] ?? ''}';
      _cityCtrl.text = '${data['city'] ?? ''}';
      _cityLabel = _cityCtrl.text;
    } catch (error) {
      debugPrint('Erreur chargement profil : $error');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickBirthday() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: kBlack,
                secondary: kAccent,
              ),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    setState(() => _birthdayCtrl.text = '$day/$month/${date.year}');
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saved = false;
    });

    try {
      await _doc.update({
        'password': _passwordCtrl.text,
        'birthday': _birthdayCtrl.text,
        'address': _addressCtrl.text,
        'postalCode': _postalCtrl.text,
        'city': _cityCtrl.text,
      });
      if (!mounted) return;
      setState(() {
        _cityLabel = _cityCtrl.text;
        _saved = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Profil enregistré.')),
        );
      _savedTimer?.cancel();
      _savedTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _saved = false);
      });
    } catch (error) {
      debugPrint('Erreur sauvegarde profil : $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Impossible d’enregistrer le profil.')),
          );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 850;
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: wide
                  ? _desktopLayout(constraints.maxWidth)
                  : _mobileLayout,
            ),
          ),
        );
      },
    );
  }

  Widget _desktopLayout(double availableWidth) {
    final identityWidth = (availableWidth * .29).clamp(260.0, 320.0).toDouble();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: identityWidth,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 30, 22, 24),
            child: FadeSlideIn(index: 0, child: _identityCard),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 30, 30, 38),
            child: FadeSlideIn(index: 1, child: _profileForm(desktop: true)),
          ),
        ),
      ],
    );
  }

  Widget get _mobileLayout => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
    child: Column(
      children: [
        FadeSlideIn(index: 0, child: _identityCard),
        const SizedBox(height: 20),
        FadeSlideIn(index: 1, child: _profileForm(desktop: false)),
      ],
    ),
  );

  Widget get _identityCard => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: kLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VOTRE ESPACE',
          style: TextStyle(
            color: kAccent,
            fontSize: 9,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 25),
        Center(
          child: Container(
            width: 116,
            height: 116,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kLine, width: 1),
            ),
            child: CircleAvatar(
              backgroundColor: kSoft,
              child: Text(
                widget.login.isEmpty ? '?' : widget.login[0].toUpperCase(),
                style: const TextStyle(
                  color: kBlack,
                  fontFamily: 'Georgia',
                  fontSize: 42,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 19),
        Center(
          child: Text(
            widget.login.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
        ),
        if (_cityLabel.isNotEmpty) ...[
          const SizedBox(height: 7),
          Center(
            child: Text(
              _cityLabel,
              style: const TextStyle(fontSize: 11, color: kGrey),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: const BoxDecoration(color: kSoft),
            child: const Text(
              'MEMBRE MIAGED',
              style: TextStyle(
                fontSize: 8,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Divider(height: 1, color: kLine),
        const SizedBox(height: 19),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _doc.collection('cart').snapshots(),
          builder: (context, cartSnapshot) => StreamBuilder<
            QuerySnapshot<Map<String, dynamic>>>(
            stream: _doc.collection('favorites').snapshots(),
            builder: (context, favoriteSnapshot) => Row(
              children: [
                Expanded(
                  child: _stat(
                    '${cartSnapshot.data?.docs.length ?? 0}',
                    'ARTICLES',
                    Icons.shopping_bag_outlined,
                  ),
                ),
                Container(width: 1, height: 38, color: kLine),
                Expanded(
                  child: _stat(
                    '${favoriteSnapshot.data?.docs.length ?? 0}',
                    'FAVORIS',
                    Icons.favorite_border,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _stat(String count, String label, IconData icon) => Column(
    children: [
      Icon(icon, size: 16, color: kAccent),
      const SizedBox(height: 8),
      Text(
        count,
        style: const TextStyle(fontFamily: 'Georgia', fontSize: 22),
      ),
      const SizedBox(height: 3),
      Text(
        label,
        style: const TextStyle(
          fontSize: 8,
          letterSpacing: 1.2,
          color: kGrey,
        ),
      ),
    ],
  );

  Widget _profileForm({required bool desktop}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.only(left: 2, bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VOS INFORMATIONS',
              style: TextStyle(
                color: kAccent,
                fontSize: 9,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 7),
            Text(
              'Profil personnel',
              style: TextStyle(fontFamily: 'Georgia', fontSize: 30),
            ),
          ],
        ),
      ),
      _sectionCard(
        eyebrow: '01 · COMPTE',
        title: 'Informations personnelles',
        children: [
          _field(
            label: 'LOGIN',
            controller: _loginCtrl,
            icon: Icons.lock_outline,
            readOnly: true,
            helper: 'Identifiant non modifiable',
          ),
          _field(
            label: 'MOT DE PASSE',
            controller: _passwordCtrl,
            icon: Icons.key_outlined,
            obscureText: _hidden,
            suffix: IconButton(
              tooltip: _hidden ? 'Afficher le mot de passe' : 'Masquer le mot de passe',
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: Icon(
                _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 18,
              ),
            ),
          ),
          _field(
            label: 'ANNIVERSAIRE',
            controller: _birthdayCtrl,
            icon: Icons.calendar_today_outlined,
            readOnly: true,
            onTap: _pickBirthday,
            suffix: const Icon(Icons.expand_more, color: kGrey),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _sectionCard(
        eyebrow: '02 · LIVRAISON',
        title: 'Adresse de livraison',
        children: [
          _field(
            label: 'ADRESSE',
            controller: _addressCtrl,
            icon: Icons.home_outlined,
            textCapitalization: TextCapitalization.sentences,
          ),
          if (desktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _field(
                    label: 'CODE POSTAL',
                    controller: _postalCtrl,
                    icon: Icons.location_on_outlined,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: _field(
                    label: 'VILLE',
                    controller: _cityCtrl,
                    icon: Icons.location_city_outlined,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
              ],
            )
          else ...[
            _field(
              label: 'CODE POSTAL',
              controller: _postalCtrl,
              icon: Icons.location_on_outlined,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
            ),
            _field(
              label: 'VILLE',
              controller: _cityCtrl,
              icon: Icons.location_city_outlined,
              textCapitalization: TextCapitalization.words,
            ),
          ],
        ],
      ),
      const SizedBox(height: 22),
      _actionButtons(desktop),
      const SizedBox(height: 21),
      const Divider(height: 1, color: kLine),
      const SizedBox(height: 10),
      Align(
        alignment: desktop ? Alignment.centerLeft : Alignment.center,
        child: TextButton.icon(
          onPressed: _logout,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF9B514C),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          ),
          icon: const Icon(Icons.logout, size: 16),
          label: const Text(
            'Se déconnecter',
            style: TextStyle(fontSize: 11, letterSpacing: .3),
          ),
        ),
      ),
    ],
  );

  Widget _sectionCard({
    required String eyebrow,
    required String title,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: kLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: kAccent,
            fontSize: 8,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 22,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 22),
        ...children,
      ],
    ),
  );

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
    bool obscureText = false,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    VoidCallback? onTap,
    Widget? suffix,
    String? helper,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 17),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8,
            letterSpacing: 1.35,
            color: kGrey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          readOnly: readOnly,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          onTap: onTap,
          style: TextStyle(
            color: readOnly ? kGrey : kBlack,
            fontSize: 12,
            letterSpacing: .15,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: readOnly ? kSoft : Colors.white,
            prefixIcon: Icon(icon, size: 17, color: readOnly ? kGrey : kAccent),
            prefixIconConstraints: const BoxConstraints(minWidth: 43),
            suffixIcon: suffix,
            suffixIconConstraints: const BoxConstraints(minWidth: 42),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            isDense: true,
            border: const UnderlineInputBorder(
              borderSide: BorderSide(color: kLine),
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: kLine),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: kBlack, width: 1.2),
            ),
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: 5),
          Text(helper, style: const TextStyle(fontSize: 9, color: kGrey)),
        ],
      ],
    ),
  );

  Widget _actionButtons(bool desktop) {
    final saveButton = SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: _saving ? null : _save,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _saving
              ? const SizedBox(
                  key: ValueKey('saving'),
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : _saved
                  ? const Row(
                      key: ValueKey('saved'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check, size: 16),
                        SizedBox(width: 8),
                        Text('Enregistré'),
                      ],
                    )
                  : const Text('Valider', key: ValueKey('validate')),
        ),
      ),
    );

    final addButton = SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddClothingPage()),
        ),
        icon: const Icon(Icons.add, size: 17),
        label: const Text('Ajouter un vêtement'),
      ),
    );

    if (!desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          saveButton,
          const SizedBox(height: 10),
          addButton,
        ],
      );
    }

    return Row(
      children: [
        Expanded(flex: 5, child: saveButton),
        const SizedBox(width: 12),
        Expanded(flex: 6, child: addButton),
      ],
    );
  }
}
