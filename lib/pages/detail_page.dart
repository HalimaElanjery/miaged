import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import '../widgets/clothing_image.dart';
import '../widgets/product_tile.dart';

class DetailPage extends StatelessWidget {
  final String login;
  final Clothing clothing;
  const DetailPage({super.key, required this.login, required this.clothing});

  DocumentReference<Map<String, dynamic>> get _cartDoc => FirebaseFirestore
      .instance
      .collection('users')
      .doc(login)
      .collection('cart')
      .doc(clothing.id);

  Future<void> _addToCart(BuildContext context) async {
    try {
      await _cartDoc.set(clothing.toMap());
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('AJOUTÉ AU PANIER')));
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
    }
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.5,
            color: kGrey,
          ),
        ),
        Text(value, style: const TextStyle(fontSize: 14)),
      ],
    ),
  );

  Widget _perk(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 800;

    final image = Hero(
      tag: 'img-${clothing.id}',
      child: Container(
        color: kSoft,
        padding: const EdgeInsets.all(24),
        child: ClothingImage(clothing: clothing, fit: BoxFit.contain),
      ),
    );

    final info = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            clothing.brand.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 2,
              color: kGrey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            clothing.title.toUpperCase(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${clothing.price.toStringAsFixed(2)} €',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 12),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _cartDoc.snapshots(),
            builder: (context, snap) {
              final inCart = snap.data?.exists ?? false;
              if (!inCart) return const SizedBox.shrink();
              return const Row(
                children: [
                  Icon(Icons.check, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'DANS VOTRE PANIER',
                    style: TextStyle(fontSize: 11, letterSpacing: 1.5),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          _row('Marque', clothing.brand),
          const Divider(height: 1),
          _row('Catégorie', clothing.category),
          const Divider(height: 1),
          _row('Taille', clothing.size),
          const Divider(height: 1),
          const SizedBox(height: 8),
          _perk(
            Icons.local_shipping_outlined,
            'Livraison offerte dès 50 € d\'achat',
          ),
          _perk(Icons.autorenew, 'Retours gratuits sous 30 jours'),
          _perk(Icons.lock_outline, 'Paiement 100 % sécurisé'),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('DÉTAIL')),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              children: [
                wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: SizedBox(height: 620, child: image)),
                          Expanded(child: info),
                        ],
                      )
                    : Column(
                        children: [
                          SizedBox(
                            height: 420,
                            width: double.infinity,
                            child: image,
                          ),
                          info,
                        ],
                      ),
                _Related(login: login, current: clothing),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kLine)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('RETOUR'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => _addToCart(context),
                    child: const Text('AJOUTER AU PANIER'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Related extends StatelessWidget {
  final String login;
  final Clothing current;
  const _Related({required this.login, required this.current});

  @override
  Widget build(BuildContext context) {
    if (current.category.isEmpty) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('clothes')
          .where('category', isEqualTo: current.category)
          .limit(8)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final items = snap.data!.docs
            .map((d) => Clothing.fromDoc(d))
            .where((c) => c.id != current.id)
            .toList();
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 0, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'VOUS AIMEREZ AUSSI',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 270,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => SizedBox(
                    width: 160,
                    child: ProductTile(
                      clothing: items[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetailPage(login: login, clothing: items[i]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
