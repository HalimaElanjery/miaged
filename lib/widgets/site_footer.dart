import 'package:flutter/material.dart';

import '../theme.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  Widget _column(String title, List<String> lines) => SizedBox(
    width: 150,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        ...lines.map(
          (l) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l, style: const TextStyle(fontSize: 12, color: kGrey)),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: const BoxDecoration(
        color: kSoft,
        border: Border(top: BorderSide(color: kLine)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 32,
            runSpacing: 24,
            children: [
              _column('AIDE', [
                'Livraison',
                'Retours et échanges',
                'Guide des tailles',
                'Contact',
              ]),
              _column('À PROPOS', [
                'Notre histoire',
                'Mentions légales',
                'Confidentialité',
              ]),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'SUIVEZ-NOUS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.camera_alt_outlined, size: 20),
                      SizedBox(width: 16),
                      Icon(Icons.facebook, size: 20),
                      SizedBox(width: 16),
                      Icon(Icons.alternate_email, size: 20),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 14),
          const Text(
            '© 2026 MIAGED  •  TP2 MIAGE - EMSI',
            style: TextStyle(fontSize: 11, letterSpacing: 1, color: kGrey),
          ),
        ],
      ),
    );
  }
}
