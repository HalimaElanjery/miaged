import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// Cœur animé : ajoute / retire un vêtement des favoris (users/{login}/favorites).
class FavoriteButton extends StatelessWidget {
  final String login;
  final String clothingId;
  const FavoriteButton({
    super.key,
    required this.login,
    required this.clothingId,
  });

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(login)
        .collection('favorites')
        .doc(clothingId);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ref.snapshots(),
      builder: (context, snap) {
        final fav = snap.data?.exists ?? false;
        return GestureDetector(
          onTap: () async {
            try {
              if (fav) {
                await ref.delete();
              } else {
                await ref.set({'at': FieldValue.serverTimestamp()});
              }
            } catch (e) {
              debugPrint('Erreur favori : $e');
            }
          },
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                fav ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(fav),
                size: 18,
                color: fav ? const Color(0xFFD32F2F) : kBlack,
              ),
            ),
          ),
        );
      },
    );
  }
}
