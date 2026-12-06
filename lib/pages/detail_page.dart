import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import '../widgets/clothing_image.dart';
import '../widgets/fade_route.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_tile.dart';
import '../widgets/size_selector.dart';

class DetailPage extends StatefulWidget {
  final String login;
  final Clothing clothing;
  const DetailPage({super.key, required this.login, required this.clothing});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _added = false;
  Timer? _timer;

  DocumentReference<Map<String, dynamic>> get _cartDoc => FirebaseFirestore
      .instance
      .collection('users')
      .doc(widget.login)
      .collection('cart')
      .doc(widget.clothing.id);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _addToCart() async {
    try {
      await _cartDoc.set(widget.clothing.toMap());
      if (!mounted) return;
      setState(() => _added = true);
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _added = false);
      });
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
    final c = widget.clothing;
    final wide = MediaQuery.of(context).size.width > 800;

    final image = Stack(
      children: [
        Positioned.fill(
          child: ClipRect(
            child: Hero(
              tag: 'img-${c.id}',
              child: Container(
                color: kSoft,
                child: ClothingImage(
                  clothing: c,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: FavoriteButton(login: widget.login, clothingId: c.id),
        ),
      ],
    );

    final info = FadeSlideIn(
      index: 1,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              c.brand.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 2,
                color: kGrey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              c.title.toUpperCase(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${c.price.toStringAsFixed(2)} €',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 12),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _cartDoc.snapshots(),
              builder: (context, snap) {
                final inCart = snap.data?.exists ?? false;
                return AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  child: inCart
                      ? const Row(
                          children: [
                            Icon(Icons.check, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'DANS VOTRE PANIER',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        )
                      : const SizedBox(width: double.infinity),
                );
              },
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            _row('Marque', c.brand),
            const Divider(height: 1),
            _row('Catégorie', c.category),
            const Divider(height: 1),
            _row('Taille', c.size),
            const Divider(height: 1),
            const SizedBox(height: 16),
            SizeSelector(selected: c.size),
            const SizedBox(height: 8),
            _perk(
              Icons.local_shipping_outlined,
              'Livraison offerte dès 50 € d\'achat',
            ),
            _perk(Icons.autorenew, 'Retours gratuits sous 30 jours'),
            _perk(Icons.lock_outline, 'Paiement 100 % sécurisé'),
          ],
        ),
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
                FadeSlideIn(
                  index: 3,
                  child: _Related(login: widget.login, current: c),
                ),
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
                    child: const Text('Retour'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _addToCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _added
                          ? kAccent
                          : kBlack,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(scale: anim, child: child),
                      ),
                      child: _added
                          ? const Row(
                              key: ValueKey('added'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check, size: 18),
                                SizedBox(width: 8),
                                Text('Ajouté'),
                              ],
                            )
                          : const Text(
                              'Ajouter au panier',
                              key: ValueKey('add'),
                            ),
                    ),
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
                      login: login,
                      clothing: items[i],
                      onTap: () => Navigator.push(
                        context,
                        fadeRoute(DetailPage(login: login, clothing: items[i])),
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
