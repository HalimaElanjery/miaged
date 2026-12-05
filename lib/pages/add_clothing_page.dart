import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/ai_service.dart';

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
    if (_imageBytes == null || _titleCtrl.text.trim().isEmpty || _detecting) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image et titre obligatoires')),
      );
      return;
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
      appBar: AppBar(
        title: const Text('Ajouter un vêtement'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                color: Colors.grey.shade200,
                child: _imageBytes == null
                    ? const Center(
                        child: Text('Appuyer pour choisir une image'),
                      )
                    : Image.memory(_imageBytes!, fit: BoxFit.contain),
              ),
            ),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Titre'),
            ),
            TextField(
              controller: _categoryCtrl,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Catégorie (automatique)',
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
              decoration: const InputDecoration(labelText: 'Prix (€)'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}
