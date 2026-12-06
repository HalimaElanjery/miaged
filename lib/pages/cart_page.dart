import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import '../widgets/clothing_image.dart';
import '../widgets/fade_route.dart';
import '../widgets/fade_slide_in.dart';
import 'detail_page.dart';

const double _freeShipping = 50;
const Duration _removeDuration = Duration(milliseconds: 320);

class CartPage extends StatefulWidget {
  final String login;
  const CartPage({super.key, required this.login});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Set<String> _removingIds = {};

  CollectionReference<Map<String, dynamic>> get _cart => FirebaseFirestore
      .instance
      .collection('users')
      .doc(widget.login)
      .collection('cart');

  Future<void> _remove(String id) async {
    if (_removingIds.contains(id)) return;
    setState(() => _removingIds.add(id));

    try {
      await Future<void>.delayed(_removeDuration);
      await _cart.doc(id).delete();
    } catch (error) {
      if (!mounted) return;
      setState(() => _removingIds.remove(id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de retirer cet article.')),
      );
      debugPrint('Erreur suppression panier : $error');
    }
  }

  void _clearCompletedRemovals(Set<String> currentIds) {
    if (!_removingIds.any((id) => !currentIds.contains(id))) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _removingIds.removeWhere((id) => !currentIds.contains(id)));
    });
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

        final items = snapshot.data!.docs.map(Clothing.fromDoc).toList();
        final currentIds = items.map((item) => item.id).toSet();
        _clearCompletedRemovals(currentIds);

        if (items.isEmpty) return const _EmptyCart();

        final activeItems = items
            .where((item) => !_removingIds.contains(item.id))
            .toList();
        final total = activeItems.fold<double>(
          0,
          (sum, item) => sum + item.price,
        );
        final wide = MediaQuery.sizeOf(context).width >= 900;

        return LayoutBuilder(
          builder: (context, constraints) => SizedBox.expand(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    _pageHeading(activeItems.length, wide),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: wide ? 28 : 18,
                        ),
                        child: wide
                            ? _desktopLayout(
                                items: items,
                                activeCount: activeItems.length,
                                total: total,
                              )
                            : _mobileLayout(
                                items: items,
                                activeCount: activeItems.length,
                                total: total,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _pageHeading(int count, bool wide) => Padding(
    padding: EdgeInsets.fromLTRB(wide ? 28 : 20, wide ? 26 : 20, wide ? 28 : 20, 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'MIAGED · SÉLECTION',
              style: TextStyle(
                color: kAccent,
                fontSize: 9,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Mon panier',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: wide ? 34 : 28,
                height: 1.05,
              ),
            ),
          ],
        ),
        Text(
          '$count ${count == 1 ? 'article' : 'articles'}',
          style: const TextStyle(fontSize: 11, color: kGrey),
        ),
      ],
    ),
  );

  Widget _desktopLayout({
    required List<Clothing> items,
    required int activeCount,
    required double total,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 65,
          child: Column(
            children: [
              _shippingProgress(total),
              const SizedBox(height: 12),
              Expanded(child: _itemsList(items, wide: true)),
            ],
          ),
        ),
        const SizedBox(width: 42),
        Expanded(
          flex: 35,
          child: Align(
            alignment: Alignment.topCenter,
            child: _summaryCard(activeCount: activeCount, total: total),
          ),
        ),
      ],
    );
  }

  Widget _mobileLayout({
    required List<Clothing> items,
    required int activeCount,
    required double total,
  }) {
    return Column(
      children: [
        _shippingProgress(total),
        const SizedBox(height: 8),
        Expanded(child: _itemsList(items, wide: false)),
        _mobileTotalBar(activeCount: activeCount, total: total),
      ],
    );
  }

  Widget _shippingProgress(double total) {
    final remaining =
        (_freeShipping - total).clamp(0.0, _freeShipping).toDouble();
    final message = total >= _freeShipping
        ? 'Livraison offerte'
        : 'Plus que ${remaining.toStringAsFixed(2)} € pour la livraison offerte';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
      decoration: BoxDecoration(
        color: kSoft,
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined, size: 17, color: kAccent),
              const SizedBox(width: 9),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    message,
                    key: ValueKey(message),
                    style: const TextStyle(fontSize: 11, color: kBlack),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (total / _freeShipping).clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 3,
                color: kAccent,
                backgroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemsList(List<Clothing> items, {required bool wide}) {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 4, bottom: 22),
      itemCount: items.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: kLine),
      itemBuilder: (context, index) {
        final item = items[index];
        final removing = _removingIds.contains(item.id);
        return FadeSlideIn(
          key: ValueKey(item.id),
          index: index,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: removing ? 0.0 : 1.0),
            duration: _removeDuration,
            curve: Curves.easeInOutCubic,
            builder: (context, value, child) => ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: value,
                child: Opacity(opacity: value, child: child),
              ),
            ),
            child: _cartLine(item, wide: wide, removing: removing),
          ),
        );
      },
    );
  }

  Widget _cartLine(
    Clothing item, {
    required bool wide,
    required bool removing,
  }) {
    final imageWidth = wide ? 104.0 : 82.0;
    final imageHeight = imageWidth * 4 / 3;

    return InkWell(
      onTap: removing
          ? null
          : () => Navigator.push(
                context,
                fadeRoute(DetailPage(login: widget.login, clothing: item)),
              ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(1),
            child: SizedBox(
              width: imageWidth,
              height: imageHeight,
              child: ClothingImage(
                clothing: item,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),
          SizedBox(width: wide ? 20 : 14),
          Expanded(
            child: InkWell(
              onTap: removing
                  ? null
                  : () => Navigator.push(
                        context,
                        fadeRoute(
                          DetailPage(login: widget.login, clothing: item),
                        ),
                      ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.brand.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: kGrey,
                        fontSize: 9,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Taille ${item.size}',
                      style: const TextStyle(fontSize: 11, color: kGrey),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${item.price.toStringAsFixed(2)} €',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          IconButton(
            tooltip: 'Retirer',
            onPressed: removing ? null : () => _remove(item.id),
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              foregroundColor: kGrey,
              disabledForegroundColor: kGrey.withValues(alpha: .3),
            ),
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
        ),
      ),
    );
  }

  Widget _summaryCard({required int activeCount, required double total}) {
    final remaining =
        (_freeShipping - total).clamp(0.0, _freeShipping).toDouble();
    final delivery = total >= _freeShipping
        ? 'Offerte'
        : 'Plus que ${remaining.toStringAsFixed(2)} €';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 23, 22, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RÉCAPITULATIF',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 22),
          _summaryRow(
            'Articles',
            '$activeCount ${activeCount == 1 ? 'article' : 'articles'}',
          ),
          const SizedBox(height: 15),
          _summaryRow('Sous-total', '${total.toStringAsFixed(2)} €'),
          const SizedBox(height: 15),
          _summaryRow('Livraison', delivery),
          const SizedBox(height: 22),
          const Divider(height: 1, color: kLine),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'TOTAL GÉNÉRAL',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _AnimatedTotal(total: total, fontSize: 23),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Le total correspond au prix des articles de votre panier.',
            style: TextStyle(fontSize: 10, color: kGrey, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(fontSize: 12, color: kGrey)),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    ],
  );

  Widget _mobileTotalBar({required int activeCount, required double total}) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 11),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kLine)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'TOTAL GÉNÉRAL',
                      style: TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$activeCount ${activeCount == 1 ? 'article' : 'articles'}',
                      style: const TextStyle(fontSize: 10, color: kGrey),
                    ),
                  ],
                ),
              ),
              _AnimatedTotal(total: total, fontSize: 21),
            ],
          ),
        ),
      );
}

class _AnimatedTotal extends StatelessWidget {
  final double total;
  final double fontSize;

  const _AnimatedTotal({required this.total, required this.fontSize});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: total),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) => Text(
      '${value.toStringAsFixed(2)} €',
      textAlign: TextAlign.right,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: -.3,
      ),
    ),
  );
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRect(
              child: AspectRatio(
                aspectRatio: 1.45,
                child: Image.asset(
                  'assets/images/img5p.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  cacheWidth: 900,
                  errorBuilder: (_, __, ___) => Container(
                    color: kSoft,
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 42,
                      color: kAccent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'VOTRE PANIER EST VIDE',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Retrouvez vos pièces préférées dans l’onglet Acheter.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: kGrey, height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}
