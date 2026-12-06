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
  _Sort.name: 'Nom A–Z',
};

class BuyPage extends StatefulWidget {
  final String login;
  const BuyPage({super.key, required this.login});

  @override
  State<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<BuyPage> {
  final _searchController = TextEditingController();
  final _catalogueKey = GlobalKey();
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

  Future<void> _discover() async {
    final target = _catalogueKey.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
      alignment: .04,
    );
  }

  DateTime? _createdAt(Map<String, dynamic>? data) {
    final value = data?['createdAt'] ?? data?['created_at'];
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _favStream,
      builder: (context, favSnapshot) {
        final favoriteIds =
            favSnapshot.data?.docs.map((doc) => doc.id).toSet() ?? <String>{};
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _clothesStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Erreur : ${snapshot.error}'));
            }
            if (!snapshot.hasData) return _loadingPage();

            final documents = snapshot.data!.docs;
            final rawById = {for (final doc in documents) doc.id: doc.data()};
            final all = documents.map(Clothing.fromDoc).toList();
            final categories = <String>[
              'Tous',
              'Favoris',
              ...{
                ...all.map((item) => item.category.trim()).where(
                  (category) => category.isNotEmpty,
                ),
              },
            ];

            final query = _search.trim().toLowerCase();
            final items = all.where((item) {
              final categoryMatches = _category == 'Tous' ||
                  (_category == 'Favoris'
                      ? favoriteIds.contains(item.id)
                      : item.category == _category);
              final searchMatches = query.isEmpty ||
                  item.title.toLowerCase().contains(query) ||
                  item.brand.toLowerCase().contains(query) ||
                  item.category.toLowerCase().contains(query);
              return categoryMatches && searchMatches;
            }).toList();

            switch (_sort) {
              case _Sort.priceAsc:
                items.sort((a, b) => a.price.compareTo(b.price));
                break;
              case _Sort.priceDesc:
                items.sort((a, b) => b.price.compareTo(a.price));
                break;
              case _Sort.name:
                items.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
                break;
              case _Sort.news:
                items.sort((a, b) {
                  final aDate = _createdAt(rawById[a.id]);
                  final bDate = _createdAt(rawById[b.id]);
                  if (aDate == null && bDate == null) return 0;
                  if (aDate == null) return 1;
                  if (bDate == null) return -1;
                  return bDate.compareTo(aDate);
                });
                break;
            }

            final width = MediaQuery.sizeOf(context).width;
            final horizontalInset = width >= 1000 ? 48.0 : 20.0;

            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: PromoBar()),
                SliverToBoxAdapter(
                  child: _HeroCarousel(onDiscover: _discover),
                ),
                SliverToBoxAdapter(
                  child: _EditorialSection(onDiscover: _discover),
                ),
                SliverToBoxAdapter(
                  child: _SectionHeading(
                    eyebrow: 'LES PIÈCES DU MOMENT',
                    title: 'Explorer par catégorie',
                    padding: EdgeInsets.fromLTRB(horizontalInset, 48, horizontalInset, 20),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _CategoryRail(
                    categories: categories,
                    selected: _category,
                    onSelected: (category) => setState(() => _category = category),
                    inset: horizontalInset,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(horizontalInset, 42, horizontalInset, 0),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1400),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) => setState(() => _search = value),
                          decoration: InputDecoration(
                            hintText: 'Rechercher une pièce, une marque…',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _search.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Effacer la recherche',
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _search = '');
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _CatalogueHeader(
                    key: _catalogueKey,
                    category: _category,
                    count: items.length,
                    sort: _sort,
                    onSort: (sort) => setState(() => _sort = sort),
                    inset: horizontalInset,
                  ),
                ),
                if (items.isEmpty)
                  const SliverToBoxAdapter(child: _EmptyResults())
                else
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1400),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final availableWidth =
                                constraints.maxWidth - horizontalInset * 2;
                            final columns = availableWidth >= 1200
                                ? 5
                                : availableWidth >= 900
                                    ? 4
                                    : availableWidth >= 580
                                        ? 3
                                        : 2;
                            const gap = 22.0;
                            final cardWidth =
                                (availableWidth - gap * (columns - 1)) /
                                    columns;
                            return Padding(
                              padding: EdgeInsets.fromLTRB(
                                horizontalInset,
                                8,
                                horizontalInset,
                                18,
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: gap,
                                runSpacing: 38,
                                children: items.asMap().entries.map((entry) {
                                  final item = entry.value;
                                  final raw = rawById[item.id];
                                  final created = _createdAt(raw);
                                  final age = created == null
                                      ? null
                                      : DateTime.now().difference(created);
                                  final isNew = age != null &&
                                      !age.isNegative &&
                                      age.inDays <= 30;
                                  final secondImage = raw?['imageUrlHover'] ??
                                      raw?['imageUrl2'] ??
                                      raw?['secondaryImageUrl'];
                                  return SizedBox(
                                    width: cardWidth,
                                    child: FadeSlideIn(
                                      key: ValueKey(item.id),
                                      index: entry.key,
                                      child: ProductTile(
                                        login: widget.login,
                                        clothing: item,
                                        isNew: isNew,
                                        hoverImageUrl: secondImage is String
                                            ? secondImage
                                            : null,
                                        onTap: () => Navigator.push(
                                          context,
                                          fadeRoute(
                                            DetailPage(
                                              login: widget.login,
                                              clothing: item,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            );
                          },
                        ),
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

  Widget _loadingPage() => CustomScrollView(
    slivers: [
      const SliverToBoxAdapter(child: PromoBar()),
      SliverToBoxAdapter(
        child: _HeroCarousel(onDiscover: () {}),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(24),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 280,
            mainAxisSpacing: 24,
            crossAxisSpacing: 20,
            childAspectRatio: .58,
          ),
          delegate: SliverChildBuilderDelegate(
            (_, __) => const _SkeletonTile(),
            childCount: 8,
          ),
        ),
      ),
    ],
  );
}

class _SectionHeading extends StatelessWidget {
  final String eyebrow;
  final String title;
  final EdgeInsets padding;

  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1400),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: const TextStyle(
                color: kAccent,
                fontSize: 9,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontSize: 30,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CategoryRail extends StatelessWidget {
  static const Map<String, String> _categoryImages = {
    'tous': 'assets/images/img1p.jpg',
    'favoris': 'assets/images/img2p.jpg',
    'pantalon': 'assets/images/PANTALON.jpg',
    'haut': 'assets/images/haut.jpg',
    'veste': 'assets/images/veste.jpg',
    'veste en simili cuir': 'assets/images/vetste cuire.jpg',
    'veste en cuir': 'assets/images/vetste cuire.jpg',
  };

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;
  final double inset;

  const _CategoryRail({
    required this.categories,
    required this.selected,
    required this.onSelected,
    required this.inset,
  });

  String _normalize(String category) => category
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[àáâãäå]'), 'a')
      .replaceAll(RegExp(r'[èéêë]'), 'e')
      .replaceAll(RegExp(r'[ìíîï]'), 'i')
      .replaceAll(RegExp(r'[òóôõö]'), 'o')
      .replaceAll(RegExp(r'[ùúûü]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll('œ', 'oe')
      .replaceAll(RegExp(r'\s+'), ' ');

  String? _imageFor(String category) => _categoryImages[_normalize(category)];

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 142,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: inset),
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final category = categories[index];
        final active = category == selected;
        final imagePath = _imageFor(category);
        return InkWell(
          onTap: () => onSelected(category),
          child: SizedBox(
            width: 120,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 88,
                  height: 88,
                  padding: EdgeInsets.all(active ? 2 : 0),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: active ? kBlack : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: ClipRect(
                    child: Opacity(
                      opacity: active ? 1 : .72,
                      child: imagePath != null
                          ? Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              filterQuality: FilterQuality.high,
                              cacheWidth: 300,
                              errorBuilder: (_, __, ___) => _categoryFallback,
                            )
                          : _categoryFallback,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  category.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8.5,
                    height: 1.1,
                    letterSpacing: .65,
                    color: active ? kBlack : kGrey.withValues(alpha: .78),
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget get _categoryFallback => Container(
    color: kSoft,
    alignment: Alignment.center,
    child: const Icon(Icons.checkroom, color: kGrey, size: 24),
  );
}

class _EditorialSection extends StatelessWidget {
  final VoidCallback onDiscover;
  const _EditorialSection({required this.onDiscover});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1400),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width >= 1000 ? 48 : 20,
          vertical: 42,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 620;
            final height = compact ? 250.0 : 360.0;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _EditorialCard(
                    image: 'assets/images/img1p.jpg',
                    eyebrow: 'LES DERNIÈRES PIÈCES',
                    title: 'Nouveautés',
                    height: height,
                    onTap: onDiscover,
                  ),
                ),
                SizedBox(width: compact ? 12 : 22),
                Expanded(
                  child: _EditorialCard(
                    image: 'assets/images/img2p.jpg',
                    eyebrow: 'LE STYLE AU QUOTIDIEN',
                    title: 'Essentiels',
                    height: height,
                    onTap: onDiscover,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _EditorialCard extends StatelessWidget {
  final String image;
  final String eyebrow;
  final String title;
  final double height;
  final VoidCallback onTap;

  const _EditorialCard({
    required this.image,
    required this.eyebrow,
    required this.title,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            image,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            cacheWidth: 1100,
            errorBuilder: (_, __, ___) => Container(color: kSoft),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xB8000000)],
                stops: [.28, 1],
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 12,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    letterSpacing: 1.7,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Georgia',
                    fontSize: MediaQuery.sizeOf(context).width < 620 ? 22 : 32,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            right: 16,
            bottom: 20,
            child: Icon(Icons.arrow_outward, size: 18, color: Colors.white),
          ),
        ],
      ),
    ),
  );
}

class _HeroCarousel extends StatefulWidget {
  final VoidCallback onDiscover;
  const _HeroCarousel({required this.onDiscover});

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  Timer? _timer;
  int _page = 0;

  late final List<_HeroSlide> _slides = [
    _HeroSlide(
      eyebrow: 'MIAGED · COLLECTION 01',
      title: 'Le style\nessentiel.',
      subtitle: 'Des pièces choisies pour durer, pensées pour vous.',
      image: 'assets/images/ac1.jpg',
    ),
    const _HeroSlide(
      eyebrow: 'UNE ALLURE, CHAQUE JOUR',
      title: 'La simplicité\na du caractère.',
      subtitle: 'Découvrez une sélection contemporaine et facile à porter.',
      image: 'assets/images/ac2.jpg',
    ),
    const _HeroSlide(
      eyebrow: 'SECONDE VIE, NOUVELLE HISTOIRE',
      title: 'La mode\nse partage.',
      subtitle: 'Ajoutez vos vêtements depuis votre espace profil.',
      image: 'assets/images/ac3.jpg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final slide in _slides) {
        precacheImage(
          ResizeImage(AssetImage(slide.image), width: 1800),
          context,
        ).catchError((_) {});
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _page = (_page + 1) % _slides.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final desktopHeight = viewportHeight * .70;
    final bannerHeight = wide
        ? (desktopHeight < 420 ? 420.0 : desktopHeight)
        : viewportHeight * .55;

    return SizedBox(
      height: bannerHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 900),
            switchInCurve: Curves.easeInOutCubic,
            switchOutCurve: Curves.easeInOutCubic,
            layoutBuilder: (currentChild, previousChildren) => Stack(
              fit: StackFit.expand,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            ),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOutCubic,
              ),
              child: child,
            ),
            child: _HeroSlideContent(
              key: ValueKey(_page),
              slide: _slides[_page],
              wide: wide,
              onDiscover: widget.onDiscover,
            ),
          ),
          Positioned(
            right: wide ? 64 : 24,
            bottom: 31,
            child: Row(
              children: List.generate(_slides.length, (index) {
                final active = _page == index;
                return GestureDetector(
                  onTap: () => setState(() => _page = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: active ? 32 : 14,
                    height: 2,
                    margin: const EdgeInsets.only(left: 7),
                    color: active ? Colors.white : Colors.white54,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSlideContent extends StatelessWidget {
  final _HeroSlide slide;
  final bool wide;
  final VoidCallback onDiscover;

  const _HeroSlideContent({
    super.key,
    required this.slide,
    required this.wide,
    required this.onDiscover,
  });

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: ClipRect(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 1.075),
            duration: const Duration(seconds: 9),
            curve: Curves.easeInOut,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              child: child,
            ),
            child: Image.asset(
              slide.image,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              filterQuality: FilterQuality.high,
              cacheWidth: 1800,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF343230),
              ),
            ),
          ),
        ),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xC9000000),
              Color(0x70000000),
              Color(0x00000000),
            ],
            stops: [0, .48, 1],
          ),
        ),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0x99000000)],
            stops: [.38, 1],
          ),
        ),
      ),
      Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            wide ? MediaQuery.sizeOf(context).width * .095 : 24,
            36,
            24,
            wide ? 76 : 68,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slide.eyebrow,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  slide.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Georgia',
                    fontSize: wide ? 66 : 46,
                    height: 1.02,
                    letterSpacing: -1.1,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  slide.subtitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: 160,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: onDiscover,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.8,
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Découvrir'),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_downward, size: 15),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _HeroSlide {
  final String eyebrow;
  final String title;
  final String subtitle;
  final String image;

  const _HeroSlide({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.image,
  });
}

class _CatalogueHeader extends StatelessWidget {
  final String category;
  final int count;
  final _Sort sort;
  final ValueChanged<_Sort> onSort;
  final double inset;

  const _CatalogueHeader({
    super.key,
    required this.category,
    required this.count,
    required this.sort,
    required this.onSort,
    required this.inset,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1400),
      child: Padding(
        padding: EdgeInsets.fromLTRB(inset, 52, inset, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category == 'Tous' ? 'LA SÉLECTION' : category.toUpperCase(),
                  style: const TextStyle(
                    color: kAccent,
                    fontSize: 9,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  category == 'Tous' ? 'À découvrir' : category,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 30,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$count ${count == 1 ? 'article' : 'articles'}',
                  style: const TextStyle(fontSize: 11, color: kGrey),
                ),
              ],
            ),
            PopupMenuButton<_Sort>(
              onSelected: onSort,
              tooltip: 'Trier les articles',
              itemBuilder: (_) => _Sort.values
                  .map(
                    (value) => PopupMenuItem(
                      value: value,
                      child: Text(_sortLabels[value]!),
                    ),
                  )
                  .toList(),
              child: Container(
                padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: kBlack)),
                ),
                child: Row(
                  children: [
                    Text(
                      sort.name == 'news' ? 'TRIER PAR' : _sortLabels[sort]!.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.keyboard_arrow_down, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 72),
    child: Column(
      children: [
        const Icon(Icons.search_off, size: 34, color: kGrey),
        const SizedBox(height: 14),
        Text(
          'AUCUN RÉSULTAT',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 1.8,
                color: kGrey,
              ),
        ),
      ],
    ),
  );
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: ShimmerBox()),
      SizedBox(height: 11),
      ShimmerBox(height: 9, width: 70),
      SizedBox(height: 7),
      ShimmerBox(height: 12),
      SizedBox(height: 7),
      ShimmerBox(height: 11, width: 90),
    ],
  );
}
