import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import '../widgets/fade_route.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/product_tile.dart';
import '../widgets/promo_bar.dart';
import '../widgets/shimmer_box.dart';
import '../widgets/site_footer.dart';
import 'detail_page.dart';

enum _Sort { news, priceAsc, priceDesc, name }

const _sortLabels = {
  _Sort.news: 'Nouveautés',
  _Sort.priceAsc: 'Prix croissant',
  _Sort.priceDesc: 'Prix décroissant',
  _Sort.name: 'Nom A-Z',
};

const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 320,
  mainAxisSpacing: 24,
  crossAxisSpacing: 18,
  childAspectRatio: 0.62,
);

class BuyPage extends StatefulWidget {
  final String login;
  const BuyPage({super.key, required this.login});

  @override
  State<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<BuyPage> {
  final _searchController = TextEditingController();
  String _search = '';
  String _category = 'Tous';
  _Sort _sort = _Sort.news;

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _clothesStream =
      FirebaseFirestore.instance.collection('clothes').snapshots();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _favStream =
      FirebaseFirestore.instance
          .collection('users')
          .doc(widget.login)
          .collection('favorites')
          .snapshots();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _favStream,
      builder: (context, favSnap) {
        final favIds =
            favSnap.data?.docs.map((d) => d.id).toSet() ?? <String>{};
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _clothesStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Erreur : ${snapshot.error}'));
            }

            // Chargement : squelettes qui brillent
            if (!snapshot.hasData) {
              return CustomScrollView(
                physics: const NeverScrollableScrollPhysics(),
                slivers: [
                  const SliverToBoxAdapter(child: PromoBar()),
                  SliverToBoxAdapter(child: _HeroCarousel(login: widget.login)),
                  SliverPadding(
                    padding: const EdgeInsets.all(12),
                    sliver: SliverGrid(
                      gridDelegate: _gridDelegate,
                      delegate: SliverChildBuilderDelegate(
                        (_, __) => const _SkeletonTile(),
                        childCount: 6,
                      ),
                    ),
                  ),
                ],
              );
            }

            final all = snapshot.data!.docs
                .map((d) => Clothing.fromDoc(d))
                .toList();
            final cats = [
              'Tous',
              'Favoris',
              ...{...all.map((c) => c.category).where((c) => c.isNotEmpty)},
            ];
            final q = _search.toLowerCase();
            final items = all.where((c) {
              final okCat =
                  _category == 'Tous' ||
                  (_category == 'Favoris'
                      ? favIds.contains(c.id)
                      : c.category == _category);
              final okSearch =
                  q.isEmpty ||
                  c.title.toLowerCase().contains(q) ||
                  c.brand.toLowerCase().contains(q);
              return okCat && okSearch;
            }).toList();

            switch (_sort) {
              case _Sort.priceAsc:
                items.sort((a, b) => a.price.compareTo(b.price));
                break;
              case _Sort.priceDesc:
                items.sort((a, b) => b.price.compareTo(a.price));
                break;
              case _Sort.name:
                items.sort(
                  (a, b) =>
                      a.title.toLowerCase().compareTo(b.title.toLowerCase()),
                );
                break;
              case _Sort.news:
                break;
            }

            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: PromoBar()),
                SliverToBoxAdapter(child: _HeroCarousel(login: widget.login)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      MediaQuery.sizeOf(context).width > 900 ? 48 : 20,
                      24,
                      MediaQuery.sizeOf(context).width > 900 ? 48 : 20,
                      10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('LA SÉLECTION MIAGED', style: TextStyle(fontSize: 10, letterSpacing: 2, color: kAccent, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text('Trouvez votre essentiel', style: TextStyle(fontSize: MediaQuery.sizeOf(context).width > 700 ? 25 : 21, letterSpacing: -.5, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _search = v),
                          decoration: InputDecoration(
                            hintText: 'Rechercher un vêtement ou une marque',
                            prefixIcon: const Icon(Icons.search, size: 20, color: kBlack),
                            suffixIcon: _search.isEmpty ? null : IconButton(
                              tooltip: 'Effacer la recherche',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _search = '');
                              },
                              icon: const Icon(Icons.close, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text('CATÉGORIES', style: TextStyle(fontSize: 10, letterSpacing: 1.7, color: kGrey, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width > 900 ? 48 : 20),
                      itemCount: cats.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final selected = _category == cats[i];
                        return GestureDetector(
                          onTap: () => setState(() => _category = cats[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? kBlack : kSoft,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                if (cats[i] == 'Favoris')
                                  Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: Icon(Icons.favorite, size: 12, color: selected ? Colors.white : kAccent),
                                  ),
                                Text(
                                  cats[i].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    letterSpacing: 1.2,
                                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                                    color: selected ? Colors.white : kGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 18)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(MediaQuery.sizeOf(context).width > 900 ? 48 : 20, 8, MediaQuery.sizeOf(context).width > 900 ? 48 : 20, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_category == 'Tous' ? 'À découvrir' : _category, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -.4)),
                          const SizedBox(height: 4),
                          Text('${items.length} ${items.length == 1 ? 'article' : 'articles'}', style: const TextStyle(fontSize: 12, color: kGrey)),
                        ]),
                        PopupMenuButton<_Sort>(
                          onSelected: (s) => setState(() => _sort = s),
                          shape: const RoundedRectangleBorder(),
                          itemBuilder: (_) => _Sort.values.map((s) => PopupMenuItem(value: s, child: Text(_sortLabels[s]!))).toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(border: Border.all(color: kLine)),
                            child: Row(children: [
                              const Icon(Icons.swap_vert, size: 17),
                              const SizedBox(width: 6),
                              Text(_sortLabels[_sort]!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (items.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _category == 'Favoris'
                                ? Icons.favorite_border
                                : Icons.search_off,
                            size: 40,
                            color: kGrey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _category == 'Favoris'
                                ? 'AUCUN FAVORI POUR LE MOMENT'
                                : 'AUCUN RÉSULTAT',
                            style: const TextStyle(
                              letterSpacing: 2,
                              color: kGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      MediaQuery.sizeOf(context).width > 900 ? 48 : 20,
                      18,
                      MediaQuery.sizeOf(context).width > 900 ? 48 : 20,
                      32,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: _gridDelegate,
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => FadeSlideIn(
                          key: ValueKey(items[i].id),
                          index: i,
                          child: ProductTile(
                            login: widget.login,
                            clothing: items[i],
                            onTap: () => Navigator.push(
                              context,
                              fadeRoute(
                                DetailPage(
                                  login: widget.login,
                                  clothing: items[i],
                                ),
                              ),
                            ),
                          ),
                        ),
                        childCount: items.length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SiteFooter()),
              ],
            );
          },
        );
      },
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: ShimmerBox()),
        SizedBox(height: 10),
        ShimmerBox(height: 9, width: 70),
        SizedBox(height: 6),
        ShimmerBox(height: 12),
        SizedBox(height: 6),
        ShimmerBox(height: 12, width: 100),
      ],
    );
  }
}

class _Slide {
  final String kicker;
  final String title;
  final String subtitle;
  final Color color;
  final String image;
  const _Slide(this.kicker, this.title, this.subtitle, this.color, this.image);
}

class _HeroCarousel extends StatefulWidget {
  final String login;
  const _HeroCarousel({required this.login});

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _ctrl = PageController();
  Timer? _timer;
  int _page = 0;

  late final List<_Slide> _slides = [
    _Slide(
      'BONJOUR, ${widget.login.toUpperCase()}',
      'NOUVELLE COLLECTION',
      'Découvrez les dernières arrivées',
      kBlack,
      'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1800&q=85',
    ),
    const _Slide(
      'LIVRAISON',
      'OFFERTE DÈS 50 €',
      'Retours gratuits sous 30 jours',
      kAccent,
      'https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1800&q=85',
    ),
    const _Slide(
      'VENDEZ VOS VÊTEMENTS',
      'CATÉGORIE PAR IA',
      'Ajoutez une photo depuis votre profil',
      Color(0xFF46534A),
      'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=1800&q=85',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_ctrl.hasClients) return;
      _ctrl.animateToPage(
        (_page + 1) % _slides.length,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).width > 700 ? 360 : 270,
      child: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            itemCount: _slides.length,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (_, i) {
              final s = _slides[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(s.image, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: s.color)),
                  Container(color: Colors.black.withValues(alpha: .38)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width > 700 ? 64 : 24),
                      child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.kicker,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: MediaQuery.sizeOf(context).width > 700 ? 38 : 25,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            left: 20,
            bottom: 14,
            child: Row(
              children: List.generate(_slides.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 6),
                  width: active ? 22 : 6,
                  height: 3,
                  color: active ? Colors.white : Colors.white38,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
