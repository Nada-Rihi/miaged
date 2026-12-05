import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cloth.dart';
import '../services/firestore_service.dart';
import '../widgets/cloth_card.dart';
import '../widgets/cloth_image.dart';
import 'cloth_detail_screen.dart';

class ClothesListScreen extends StatefulWidget {
  final String login;
  const ClothesListScreen({super.key, required this.login});

  @override
  State<ClothesListScreen> createState() => _ClothesListScreenState();
}

class _ClothesListScreenState extends State<ClothesListScreen> {
  static const gold = Color(0xFFB8975A);
  static const _autoDelay = Duration(seconds: 4);

  final _service = FirestoreService();
  late final Stream<List<Cloth>> _stream = _service.getClothes();
  final _pageController = PageController();
  Timer? _timer;
  int _current = 0;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_autoDelay, (_) => _goTo(_current + 1));
  }

  void _stopTimer() => _timer?.cancel();

  void _goTo(int index) {
    if (_count == 0 || !_pageController.hasClients) return;
    final target = index < 0 ? _count - 1 : index % _count;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
    );
  }

  void _open(Cloth cloth) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) =>
            ClothDetailScreen(cloth: cloth, login: widget.login),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Widget _arrow(IconData icon, VoidCallback onTap) {
    return CircleAvatar(
      backgroundColor: Colors.black,
      radius: 20,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: () {
          onTap();
          _startTimer();
        },
      ),
    );
  }

  Widget _slide(Cloth cloth, bool active) {
    return AnimatedScale(
      scale: active ? 1.0 : 0.93,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTap: () => _open(cloth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: ClipRect(
                  child: ClothImage(
                    source: cloth.imageUrl,
                    fit: BoxFit.cover, // l'image remplit tout le cadre
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              cloth.brand.toUpperCase(),
              style: const TextStyle(
                color: gold,
                letterSpacing: 3,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              cloth.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 2),
            Text(
              'Taille ${cloth.size}  ·  ${cloth.price.toStringAsFixed(2)} €',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dots(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == _current ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == _current ? gold : Colors.black26,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }

  Widget _carousel(List<Cloth> featured) {
    _count = featured.length;
    return MouseRegion(
      onEnter: (_) => _stopTimer(),
      onExit: (_) => _startTimer(),
      child: Listener(
        onPointerDown: (_) => _stopTimer(),
        onPointerUp: (_) => _startTimer(),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                SizedBox(
                  height: 540,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: featured.length,
                        onPageChanged: (i) => setState(() => _current = i),
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 36),
                          child: _slide(featured[i], i == _current),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        child: _arrow(
                          Icons.chevron_left,
                          () => _goTo(_current - 1),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        child: _arrow(
                          Icons.chevron_right,
                          () => _goTo(_current + 1),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _dots(featured.length),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Cloth>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final clothes = snapshot.data!;
        if (clothes.isEmpty) {
          return const Center(child: Text('Aucun vêtement'));
        }
        final featured = clothes.take(8).toList();
        if (_current >= featured.length) _current = 0;

        return CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 28, 24, 16),
                child: Text(
                  'NOUVELLE COLLECTION',
                  style: TextStyle(letterSpacing: 5, fontSize: 12),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _carousel(featured)),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 40, 24, 16),
                child: Text(
                  'TOUTES LES PIÈCES',
                  style: TextStyle(letterSpacing: 5, fontSize: 12),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  childAspectRatio: 0.58,
                  crossAxisSpacing: 32, // espace horizontal entre les pièces
                  mainAxisSpacing: 40, // espace vertical entre les pièces
                ),
                itemCount: clothes.length,
                itemBuilder: (context, i) => ClothCard(
                  cloth: clothes[i],
                  onTap: () => _open(clothes[i]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}