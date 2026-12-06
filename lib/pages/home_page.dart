import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import 'buy_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  final String login;
  const HomePage({super.key, required this.login});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      BuyPage(login: widget.login),
      CartPage(login: widget.login),
      ProfilePage(login: widget.login),
    ];
    const titles = ['MIAGED', 'PANIER', 'PROFIL'];

    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _index == 0
              ? Text.rich(
                  const TextSpan(
                    children: [
                      TextSpan(text: 'MIA'),
                      TextSpan(
                        text: 'GED',
                        style: TextStyle(color: kAccent),
                      ),
                    ],
                  ),
                  key: const ValueKey('brand'),
                )
              : Text(titles[_index], key: ValueKey(_index)),
        ),
        automaticallyImplyLeading: false,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(_index), child: pages[_index]),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: kLine)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: kAccent,
          unselectedItemColor: kGrey,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(letterSpacing: 1.5),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              label: 'Acheter',
            ),
            BottomNavigationBarItem(
              icon: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(widget.login)
                    .collection('cart')
                    .snapshots(),
                builder: (context, snapshot) {
                  final count = snapshot.data?.docs.length ?? 0;
                  return Badge(
                    isLabelVisible: count > 0,
                    backgroundColor: kBlack,
                    label: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: Text('$count', key: ValueKey(count)),
                    ),
                    child: const Icon(Icons.shopping_bag_outlined),
                  );
                },
              ),
              label: 'Panier',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
