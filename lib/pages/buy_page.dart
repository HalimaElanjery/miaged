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
  maxCrossAxisExtent: 300,
  mainAxisSpacing: 18,
  crossAxisSpacing: 12,
  childAspectRatio: 0.58,
);

class BuyPage extends StatefulWidget {
  final String login;
  const BuyPage({super.key, required this.login});

  @override
  State<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<BuyPage> {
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
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      decoration: const InputDecoration(
                        hintText: 'RECHERCHER UN VÊTEMENT OU UNE MARQUE',
                        prefixIcon: Icon(Icons.search, size: 20, color: kBlack),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: cats.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 24),
                      itemBuilder: (_, i) {
                        final selected = _category == cats[i];
                        return GestureDetector(
                          onTap: () => setState(() => _category = cats[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: selected ? kBlack : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (cats[i] == 'Favoris')
                                  const Padding(
                                    padding: EdgeInsets.only(right: 4),
                                    child: Icon(
                                      Icons.favorite,
                                      size: 12,
                                      color: Color(0xFFD32F2F),
                                    ),
                                  ),
                                Text(
                                  cats[i].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    letterSpacing: 1.5,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: selected ? kBlack : kGrey,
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
                const SliverToBoxAdapter(child: Divider(height: 1)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Text(
                            '${items.length} ARTICLE${items.length > 1 ? 'S' : ''}',
                            key: ValueKey(items.length),
                            style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.5,
                              color: kGrey,
                            ),
                          ),
                        ),
                        PopupMenuButton<_Sort>(
                          onSelected: (s) => setState(() => _sort = s),
                          shape: const RoundedRectangleBorder(),
                          itemBuilder: (_) => _Sort.values
                              .map(
                                (s) => PopupMenuItem(
                                  value: s,
                                  child: Text(_sortLabels[s]!),
                                ),
                              )
                              .toList(),
                          child: Row(
                            children: [
                              Text(
                                _sortLabels[_sort]!.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.swap_vert, size: 18),
                            ],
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
                    padding: const EdgeInsets.all(12),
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
  const _Slide(this.kicker, this.title, this.subtitle, this.color);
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
      const Color(0xFF111111),
    ),
    const _Slide(
      'LIVRAISON',
      'OFFERTE DÈS 50 €',
      'Retours gratuits sous 30 jours',
      Color(0xFF2B2B2B),
    ),
    const _Slide(
      'VENDEZ VOS VÊTEMENTS',
      'CATÉGORIE PAR IA',
      'Ajoutez une photo depuis votre profil',
      Color(0xFF3A2E27),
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
      height: 190,
      child: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            itemCount: _slides.length,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (_, i) {
              final s = _slides[i];
              return Container(
                color: s.color,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.centerLeft,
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
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3,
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
