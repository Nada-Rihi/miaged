import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

const _gold = Color(0xFFB8975A);

/// (libellé affiché, valeur du filtre)
const menuCategories = <(String, String)>[
  ('Tout voir', 'Tout'),
  ('Pantalons', 'Pantalon'),
  ('Shorts', 'Short'),
  ('Hauts', 'Haut'),
  ('Vestes', 'Veste'),
  ('Manteaux', 'Manteau'),
  ('Robes', 'Robe'),
  ('Jupes', 'Jupe'),
  ('Chaussures', 'Chaussures'),
  ('Sacs', 'Sac'),
  ('Accessoires', 'Accessoire'),
];

Future<void> showSideMenu(
  BuildContext context, {
  required String currentFilter,
  required ValueChanged<String> onFilter,
  required ValueChanged<int> onTab,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fermer',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, _, _) => _SideMenu(
      currentFilter: currentFilter,
      onFilter: onFilter,
      onTab: onTab,
    ),
    transitionBuilder: (ctx, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return Stack(
        children: [
          // Fond flouté et assombri, un clic le ferme
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 10 * curved.value,
                  sigmaY: 10 * curved.value,
                ),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.3 * curved.value),
                ),
              ),
            ),
          ),
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ],
      );
    },
  );
}

class _SideMenu extends StatelessWidget {
  final String currentFilter;
  final ValueChanged<String> onFilter;
  final ValueChanged<int> onTab;

  const _SideMenu({
    required this.currentFilter,
    required this.onFilter,
    required this.onTab,
  });

  Widget _item(
    BuildContext context,
    String label,
    VoidCallback onTap, {
    bool selected = false,
    bool small = false,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: small ? 14 : 13),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: selected ? 20 : 0,
              height: 1.5,
              color: _gold,
            ),
            if (selected) const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: small ? 15 : 21,
                color: selected ? _gold : Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final panelWidth = width < 560 ? width * 0.88 : 460.0;

    return Align(
      alignment: Alignment.centerRight,
      child: Material(
        color: Colors.white,
        child: SizedBox(
          width: panelWidth,
          height: double.infinity,
          child: SafeArea(
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(48, 96, 24, 32),
                  children: [
                    for (final (label, value) in menuCategories)
                      _item(
                        context,
                        label,
                        () => onFilter(value),
                        selected: value == currentFilter,
                      ),
                    const SizedBox(height: 28),
                    _item(context, 'Mon panier', () => onTab(1), small: true),
                    _item(context, 'Mon profil', () => onTab(2), small: true),
                    _item(
                      context,
                      'World of MIAGED',
                      () {},
                      small: true,
                    ),
                  ],
                ),
                Positioned(
                  top: 20,
                  right: 20,
                  child: Material(
                    color: Colors.black,
                    shape: const CircleBorder(),
                    elevation: 6,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(context),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Icon(Icons.close, color: Colors.white, size: 22),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}