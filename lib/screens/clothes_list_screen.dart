import 'dart:async';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../models/cloth.dart';
import '../models/cloth_sizes.dart';
import '../services/firestore_service.dart';
import '../widgets/cloth_card.dart';
import '../widgets/cloth_image.dart';
import 'cloth_detail_screen.dart';

class ClothesListScreen extends StatefulWidget {
  final String login;
  final String filter; // 'Tout' ou une catégorie
  const ClothesListScreen({
    super.key,
    required this.login,
    this.filter = 'Tout',
  });

  @override
  State<ClothesListScreen> createState() => _ClothesListScreenState();
}

class _ClothesListScreenState extends State<ClothesListScreen> {
  static const gold = Color(0xFFB8975A);
  static const _autoDelay = Duration(seconds: 5);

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
  void didUpdateWidget(covariant ClothesListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter != widget.filter) {
      _current = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) _pageController.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  bool _matches(Cloth cloth) {
    final f = widget.filter;
    if (f == 'Tout') return true;
    if (f == 'Chaussures') return shoeCategories.contains(cloth.category);
    return cloth.category == f;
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
      duration: const Duration(milliseconds: 800),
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

  /// Bandeau gris en haut, avec flèches et texte souligné.
  Widget _announcementBar(List<Cloth> featured) {
    final cloth = featured[_current];
    Widget arrow(IconData icon, int delta) => IconButton(
          icon: Icon(icon, size: 18, color: Colors.black),
          onPressed: () {
            _goTo(_current + delta);
            _startTimer();
          },
        );

    return Container(
      height: 44,
      color: const Color(0xFFDADADA),
      child: Row(
        children: [
          arrow(Icons.chevron_left, -1),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: GestureDetector(
                  key: ValueKey(_current),
                  onTap: () => _open(cloth),
                  child: Text(
                    'Découvrez ${cloth.title} · ${cloth.brand}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          ),
          arrow(Icons.chevron_right, 1),
        ],
      ),
    );
  }

  Widget _whiteButton(String label, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(letterSpacing: 2, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _heroSlide(Cloth cloth) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: ClothImage(source: cloth.imageUrl, fit: BoxFit.cover),
          ),
        ),
        Container(color: Colors.black38),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 190),
          child: ClothImage(source: cloth.imageUrl, fit: BoxFit.contain),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
              ),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 48,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                cloth.brand.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  letterSpacing: 12,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${cloth.title}  ·  ${cloth.price.toStringAsFixed(2)} €',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 18),
              _whiteButton('VOIR LA PIÈCE', () => _open(cloth)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dots(int count) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == _current ? 24 : 8,
              height: 3,
              color: i == _current ? Colors.white : Colors.white54,
            ),
        ],
      ),
    );
  }

  Widget _hero(List<Cloth> featured) {
    _count = featured.length;
    final height =
        (MediaQuery.of(context).size.height * 0.72).clamp(460.0, 720.0);

    return MouseRegion(
      onEnter: (_) => _stopTimer(),
      onExit: (_) => _startTimer(),
      child: Listener(
        onPointerDown: (_) => _stopTimer(),
        onPointerUp: (_) => _startTimer(),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: featured.length,
                onPageChanged: (i) => setState(() => _current = i),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => _open(featured[i]),
                  child: _heroSlide(featured[i]),
                ),
              ),
              _dots(featured.length),
            ],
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
        final clothes = snapshot.data!.where(_matches).toList();
        if (clothes.isEmpty) {
          _count = 0;
          return Center(
            child: Text(
              widget.filter == 'Tout'
                  ? 'Aucun vêtement'
                  : 'Aucune pièce dans « ${widget.filter} »',
              style: const TextStyle(letterSpacing: 2),
            ),
          );
        }
        final featured = clothes.take(6).toList();
        if (_current >= featured.length) _current = 0;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _announcementBar(featured)),
            SliverToBoxAdapter(child: _hero(featured)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 20),
                child: Text(
                  widget.filter == 'Tout'
                      ? 'TOUTES LES PIÈCES'
                      : widget.filter.toUpperCase(),
                  style: const TextStyle(letterSpacing: 5, fontSize: 12),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  childAspectRatio: 0.58,
                  crossAxisSpacing: 32,
                  mainAxisSpacing: 40,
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