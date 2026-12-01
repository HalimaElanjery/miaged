import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';
import 'detail_page.dart';

class BuyPage extends StatelessWidget {
  final String login;
  const BuyPage({super.key, required this.login});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('clothes').snapshots(),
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
        if (items.isEmpty) {
          return const Center(child: Text('Aucun vêtement'));
        }
        return ListView.builder(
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
              subtitle: Text('Taille : ${c.size}'),
              trailing: Text(
                '${c.price.toStringAsFixed(2)} €',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPage(login: login, clothing: c),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
