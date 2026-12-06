import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';

/// Bandeau promotionnel discret. Un seul libellé est monté à la fois.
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

  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _index = (_index + 1) % _messages.length);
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
      height: 34,
      width: double.infinity,
      color: kBlack,
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        layoutBuilder: (currentChild, previousChildren) =>
            currentChild ?? const SizedBox.shrink(),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, .3),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: Text(
          _messages[_index],
          key: ValueKey(_index),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            letterSpacing: 1.7,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
