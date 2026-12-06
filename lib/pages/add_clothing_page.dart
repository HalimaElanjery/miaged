import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/ai_service.dart';
import '../theme.dart';

class AddClothingPage extends StatefulWidget {
  const AddClothingPage({super.key});

  @override
  State<AddClothingPage> createState() => _AddClothingPageState();
}

class _AddClothingPageState extends State<AddClothingPage> {
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  Uint8List? _imageBytes;
  bool _detecting = false;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _sizeCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 500,
      imageQuality: 70,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _detecting = true;
      _categoryCtrl.text = 'Analyse en cours...';
    });
    final category = await detectCategory(
      bytes,
      picked.mimeType ?? 'image/jpeg',
    );
    if (!mounted) return;
    setState(() {
      _categoryCtrl.text = category;
      _detecting = false;
    });
  }

  Future<void> _save() async {
    if (_imageBytes == null) return _msg('AJOUTEZ UNE PHOTO');
    if (_detecting) return _msg('ANALYSE DE L\'IMAGE EN COURS');
    if (_titleCtrl.text.trim().isEmpty ||
        _sizeCtrl.text.trim().isEmpty ||
        _brandCtrl.text.trim().isEmpty ||
        _priceCtrl.text.isEmpty) {
      return _msg('REMPLISSEZ TOUS LES CHAMPS');
    }
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('clothes').add({
        'title': _titleCtrl.text.trim(),
        'category': _categoryCtrl.text,
        'size': _sizeCtrl.text.trim(),
        'brand': _brandCtrl.text.trim(),
        'price': double.tryParse(_priceCtrl.text) ?? 0,
        'imageUrl': '',
        'imageBase64': base64Encode(_imageBytes!),
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur ajout vêtement : $e');
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NOUVEAU VÊTEMENT')),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 280,
                      color: kSoft,
                      child: _imageBytes == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 40,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'AJOUTER UNE PHOTO',
                                  style: TextStyle(
                                    fontSize: 12,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            )
                          : Padding(
                              padding: const EdgeInsets.all(12),
                              child: Image.memory(
                                _imageBytes!,
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  TextField(
                    controller: _categoryCtrl,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Catégorie',
                      helperText: 'Détectée automatiquement par IA',
                      suffixIcon: _detecting
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : const Icon(Icons.auto_awesome, size: 18),
                    ),
                  ),
                  TextField(
                    controller: _sizeCtrl,
                    decoration: const InputDecoration(labelText: 'Taille'),
                  ),
                  TextField(
                    controller: _brandCtrl,
                    decoration: const InputDecoration(labelText: 'Marque'),
                  ),
                  TextField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Prix (€)',
                      suffixText: '€',
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('VALIDER'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
