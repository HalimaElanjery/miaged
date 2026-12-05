import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import '../widgets/product_tile.dart';
import 'detail_page.dart';

enum _Sort { news, priceAsc, priceDesc, name }

const _sortLabels = {
  _Sort.news: 'Nouveautés',
  _Sort.priceAsc: 'Prix croissant',
  _Sort.priceDesc: 'Prix décroissant',
  _Sort.name: 'Nom A-Z',
};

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
        final all = snapshot.data!.docs
            .map((d) => Clothing.fromDoc(d))
            .toList();
        final cats = [
          'Tous',
          ...{...all.map((c) => c.category).where((c) => c.isNotEmpty)},
        ];
        final q = _search.toLowerCase();
        final items = all.where((c) {
          final okCat = _category == 'Tous' || c.category == _category;
          final okSearch =
              q.isEmpty ||
              c.title.toLowerCase().contains(q) ||
              c.brand.toLowerCase().contains(q);
          return okCat && okSearch;
        }).toList();

        switch (_sort) {
          case _Sort.priceAsc:
            items.sort((a, b) => a.price.compareTo(b.price));
          case _Sort.priceDesc:
            items.sort((a, b) => b.price.compareTo(a.price));
          case _Sort.name:
            items.sort(
              (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
            );
          case _Sort.news:
            break;
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Banner(login: widget.login)),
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
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: selected ? kBlack : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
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
                    Text(
                      '${items.length} ARTICLE${items.length > 1 ? 'S' : ''}',
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.5,
                        color: kGrey,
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
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off, size: 40, color: kGrey),
                      SizedBox(height: 12),
                      Text(
                        'AUCUN RÉSULTAT',
                        style: TextStyle(letterSpacing: 2, color: kGrey),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 300,
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.58,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => ProductTile(
                      clothing: items[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPage(
                            login: widget.login,
                            clothing: items[i],
                          ),
                        ),
                      ),
                    ),
                    childCount: items.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  final String login;
  const _Banner({required this.login});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: kBlack,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BONJOUR, ${login.toUpperCase()}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'NOUVELLE COLLECTION',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Livraison offerte dès 50 € d\'achat',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
