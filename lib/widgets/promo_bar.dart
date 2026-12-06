import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';

/// Bandeau noir en haut de l'accueil : les messages défilent toutes les 3 s.
class PromoBar extends StatefulWidget {
  const PromoBar({super.key});

  @override
  State<PromoBar> createState() => _PromoBarState();
}

class _PromoBarState extends State<PromoBar> {
  static const _messages = [
    'LIVRAISON OFFERTE DÈS 50 € D\'ACHAT',
    'RETOURS GRATUITS SOUS 30 JOURS',
    'NOUVELLE COLLECTION DISPONIBLE',
  ];
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) setState(() => _i = (_i + 1) % _messages.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 34,
      color: kBlack,
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.6),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: Text(
          _messages[_i],
          key: ValueKey(_i),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10.5,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
