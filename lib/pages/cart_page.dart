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
          return const Center(
            child: FadeSlideIn(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 44, color: kGrey),
                  SizedBox(height: 14),
                  Text(
                    'VOTRE PANIER EST VIDE',
                    style: TextStyle(letterSpacing: 2, color: kGrey),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Ajoutez des articles depuis l\'onglet Acheter.',
                    style: TextStyle(fontSize: 12, color: kGrey),
                  ),
                ],
              ),
            ),
          );
        }

        final remaining = _freeShipping - total;

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: kSoft,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    remaining > 0
                        ? 'Plus que ${remaining.toStringAsFixed(2)} € pour la livraison offerte'
                        : 'Livraison offerte !',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: (total / _freeShipping).clamp(0.0, 1.0)),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (_, v, __) => LinearProgressIndicator(
                      value: v,
                      minHeight: 3,
                      color: kBlack,
                      backgroundColor: kLine,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 80,
                              height: 100,
                              color: kSoft,
                              padding: const EdgeInsets.all(6),
                              child: ClothingImage(
                                clothing: c,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 16),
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
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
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
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Retirer',
                              icon: const Icon(Icons.close, size: 20),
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
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: kLine)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ARTICLES',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.5,
                          color: kGrey,
                        ),
                      ),
                      Text(
                        '${items.length}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL',
                        style: TextStyle(
                          fontSize: 13,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: total),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        builder: (_, v, __) => Text(
                          '${v.toStringAsFixed(2)} €',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
