import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';

class DetailPage extends StatelessWidget {
  final String login;
  final Clothing clothing;
  const DetailPage({super.key, required this.login, required this.clothing});

  Future<void> _addToCart(BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(login)
          .collection('cart')
          .doc(clothing.id)
          .set(clothing.toMap());
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Ajouté au panier')));
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(
                clothing.imageUrl,
                height: 250,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported, size: 100),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              clothing.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Catégorie : ${clothing.category}'),
            Text('Taille : ${clothing.size}'),
            Text('Marque : ${clothing.brand}'),
            Text(
              'Prix : ${clothing.price.toStringAsFixed(2)} €',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Retour'),
                ),
                ElevatedButton(
                  onPressed: () => _addToCart(context),
                  child: const Text('Ajouter au panier'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
