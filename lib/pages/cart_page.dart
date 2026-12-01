import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';

class CartPage extends StatelessWidget {
  final String login;
  const CartPage({super.key, required this.login});

  CollectionReference<Map<String, dynamic>> get _cart => FirebaseFirestore
      .instance
      .collection('users')
      .doc(login)
      .collection('cart');

  Future<void> _remove(String id) async {
    try {
      await _cart.doc(id).delete();
    } catch (e) {
      debugPrint('Erreur suppression panier : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _cart.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!.docs
            .map((d) => Clothing.fromDoc(d))
            .toList();
        final total = items.fold<double>(0, (sum, c) => sum + c.price);

        return Column(
          children: [
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('Votre panier est vide'))
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final c = items[i];
                        return ListTile(
                          leading: SizedBox(
                            width: 60,
                            height: 60,
                            child: Image.network(
                              c.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported),
                            ),
                          ),
                          title: Text(c.title),
                          subtitle: Text(
                            'Taille : ${c.size} • ${c.price.toStringAsFixed(2)} €',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => _remove(c.id),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.teal.shade50,
              child: Text(
                'Total : ${total.toStringAsFixed(2)} €',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
