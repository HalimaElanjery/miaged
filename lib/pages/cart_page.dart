import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import '../widgets/clothing_image.dart';
import '../widgets/fade_route.dart';
import '../widgets/fade_slide_in.dart';
import 'detail_page.dart';

const double _freeShipping = 50;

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

        if (items.isEmpty) {
          return Center(child: FadeSlideIn(child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(height: 230, width: double.infinity,
                    child: Stack(fit: StackFit.expand, children: [
                      Image.network('https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=1100&q=80', fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: kSoft)),
                      Container(color: Colors.black.withValues(alpha: .18)),
                      const Center(child: Icon(Icons.shopping_bag_outlined, size: 52, color: Colors.white)),
                    ]),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('VOTRE PANIER EST VIDE', style: TextStyle(fontSize: 13, letterSpacing: 2, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                const Text('Ajoutez des articles depuis l\'onglet Acheter.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: kGrey)),
              ]),
            ),
          )));
        }

        final remaining = _freeShipping - total;
        final wide = MediaQuery.sizeOf(context).width >= 900;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 24, wide ? 32 : 20, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('VOTRE SÉLECTION', style: TextStyle(color: kAccent, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text('Mon panier', style: TextStyle(fontSize: wide ? 28 : 23, fontWeight: FontWeight.w600, letterSpacing: -.5)),
                      ]),
                      Text('${items.length} ${items.length == 1 ? 'article' : 'articles'}', style: const TextStyle(fontSize: 12, color: kGrey)),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(color: kSoft, borderRadius: BorderRadius.circular(3)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.local_shipping_outlined, size: 17, color: kAccent),
                        const SizedBox(width: 10),
                        Expanded(child: Text(remaining > 0 ? 'Plus que ${remaining.toStringAsFixed(2)} € pour la livraison offerte' : 'Livraison offerte sur votre sélection', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
                      ]),
                      const SizedBox(height: 12),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: (total / _freeShipping).clamp(0.0, 1.0)),
                        duration: const Duration(milliseconds: 500), curve: Curves.easeOut,
                        builder: (_, v, __) => ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: v, minHeight: 4, color: kAccent, backgroundColor: Colors.white)),
                      ),
                    ]),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 12, wide ? 32 : 20, 24),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final c = items[i];
                  return FadeSlideIn(
                    key: ValueKey(c.id),
                    index: i,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        fadeRoute(DetailPage(login: login, clothing: c)),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: kLine), borderRadius: BorderRadius.circular(3)),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: Container(
                                width: wide ? 112 : 82,
                                height: wide ? 132 : 104,
                                color: kSoft,
                                child: ClipRect(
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
                            SizedBox(width: wide ? 20 : 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.brand.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 1.5,
                                      color: kGrey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    c.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Taille ${c.size}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: kGrey,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${c.price.toStringAsFixed(2)} €',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Retirer',
                              style: IconButton.styleFrom(foregroundColor: kGrey, backgroundColor: kSoft, visualDensity: VisualDensity.compact),
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () => _remove(c.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 16, wide ? 32 : 20, 20),
                  decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kLine))),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1116),
                      child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('TOTAL GÉNÉRAL', style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: kGrey, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('${items.length} ${items.length == 1 ? 'article' : 'articles'}', style: const TextStyle(fontSize: 12, color: kGrey)),
                      ]),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: total),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        builder: (_, v, __) => Text(
                          '${v.toStringAsFixed(2)} €',
                          style: TextStyle(
                            fontSize: wide ? 25 : 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                      ),
                    ),
                  ),
                ),
                ],
              ),
          ),
        );
      },
    );
  }
}
