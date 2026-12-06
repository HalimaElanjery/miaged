import 'package:flutter/material.dart';

import '../theme.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  Widget _link(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, color: kGrey, height: 1.3),
    ),
  );

  Widget _column(String title, List<String> links) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          letterSpacing: 1.8,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 18),
      ...links.map(_link),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 60),
      color: kSoft,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              MediaQuery.sizeOf(context).width > 900 ? 48 : 22,
              54,
              MediaQuery.sizeOf(context).width > 900 ? 48 : 22,
              22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 760;
                    final columns = [
                      _column('Aide', [
                        'Livraison',
                        'Retours et échanges',
                        'Guide des tailles',
                        'Nous contacter',
                      ]),
                      _column('Boutique', [
                        'Nouveautés',
                        'Vêtements',
                        'Accessoires',
                        'Favoris',
                      ]),
                      _column('À propos', [
                        'Notre histoire',
                        'Engagements',
                        'Mentions légales',
                        'Confidentialité',
                      ]),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SUIVEZ-NOUS',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Une dose d’inspiration, de temps en temps.',
                            style: TextStyle(fontSize: 12, color: kGrey),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _socialIcon(Icons.camera_alt_outlined),
                              const SizedBox(width: 10),
                              _socialIcon(Icons.facebook),
                              const SizedBox(width: 10),
                              _socialIcon(Icons.alternate_email),
                            ],
                          ),
                        ],
                      ),
                    ];

                    if (compact) {
                      return Wrap(
                        spacing: 28,
                        runSpacing: 34,
                        children: columns
                            .map((column) => SizedBox(
                                  width: (constraints.maxWidth - 28) / 2,
                                  child: column,
                                ))
                            .toList(),
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: columns
                          .map((column) => Expanded(child: column))
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 42),
                Container(height: 1, color: kLine),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 760;
                    final newsletter = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LA LETTRE MIAGED',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 21,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Recevez nos nouveautés et nos inspirations.',
                          style: TextStyle(fontSize: 12, color: kGrey),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: compact ? double.infinity : 420,
                          child: TextField(
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              hintText: 'Votre adresse e-mail',
                              isDense: true,
                              filled: true,
                              fillColor: kCanvas,
                              suffixIcon: const Icon(Icons.arrow_forward, size: 18),
                              enabledBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: kBlack),
                              ),
                              focusedBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: kAccent),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );

                    return compact
                        ? newsletter
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const SizedBox(width: 280),
                              newsletter,
                            ],
                          );
                  },
                ),
                const SizedBox(height: 34),
                Container(height: 1, color: kLine),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      '© 2026 MIAGED · Tous droits réservés',
                      style: TextStyle(fontSize: 10, color: kGrey),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PAIEMENT SÉCURISÉ',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            color: kGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _paymentIcon(Icons.credit_card_outlined, 'CB'),
                            _paymentIcon(Icons.account_balance_wallet_outlined, 'WALLET'),
                            _paymentIcon(Icons.lock_outline, 'SECURE'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialIcon(IconData icon) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: kLine),
    ),
    child: Icon(icon, size: 16, color: kBlack),
  );

  Widget _paymentIcon(IconData icon, String label) => Padding(
    padding: const EdgeInsets.only(left: 8),
    child: Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: kCanvas,
        border: Border.all(color: kLine),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: kGrey),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 7,
              letterSpacing: .5,
              fontWeight: FontWeight.w600,
              color: kGrey,
            ),
          ),
        ],
      ),
    ),
  );
}
