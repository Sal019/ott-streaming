import 'package:flutter/material.dart';

import '../models.dart';
import 'content_card.dart';

/// Auto-playing hero carousel with featured content.
class HeroSlider extends StatefulWidget {
  final List<ContentItem> items;
  final double height;
  final VoidCallback? onItemTap;

  const HeroSlider({super.key, required this.items, this.height = 320, this.onItemTap});

  @override
  State<HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<HeroSlider> {
  final PageController _pageController = PageController();
  int _current = 0;

  @override
  void initState() {
    super.initState();
    if (widget.items.isNotEmpty) {
      Future.delayed(const Duration(seconds: 4), _autoPlay);
    }
  }

  void _autoPlay() {
    if (!mounted) return;
    final next = (_current + 1) % widget.items.length;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    ).then((_) {
      if (mounted) setState(() => _current = next);
      Future.delayed(const Duration(seconds: 4), _autoPlay);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox(height: 320, child: Center(child: Text('No featured content', style: TextStyle(color: Color(0xFF94A3B8)))));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.items.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (context, index) {
              final item = widget.items[index];
              return _buildHeroCard(context, item);
            },
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(widget.items.length, (i) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _current == i ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _current == i ? const Color(0xFFBB2A34) : Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context, ContentItem item) {
    final poster = item.posterUrl.isNotEmpty ? item.posterUrl : null;
    final backdrop = item.backdropUrl.isNotEmpty ? item.backdropUrl : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GestureDetector(
        onTap: widget.onItemTap != null ? () => widget.onItemTap!() : null,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: backdrop != null
                  ? Image.network(
                      backdrop,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: widget.height,
                      errorBuilder: (_, __, ___) => _placeholder(),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          width: double.infinity,
                          height: widget.height,
                          color: const Color(0xFF1E232E),
                          child: const Center(child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3))),
                        );
                      },
                    )
                  : _placeholder(),
            ),
            // Gradient overlay - glass effect
            Container(
              width: double.infinity,
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF0A0B0F).withValues(alpha: 0.3),
                    const Color(0xFF0A0B0F).withValues(alpha: 0.85),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            // Content
            Positioned(
              bottom: 24,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: Text(
                          item.typeLabel.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      if (item.isAnime) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7C3AED),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_arrow, size: 11, color: Colors.white),
                              SizedBox(width: 4),
                              Text('ANIME', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    item.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      shadows: [Shadow(blurRadius: 12, color: Colors.black)],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (item.year != null && item.year! > 0)
                        Text(
                          '${item.year}',
                          style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 14, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 4, color: Colors.black)]),
                        ),
                      if (item.year != null && item.year! > 0)
                        const SizedBox(width: 10),
                      if (item.genre != null && item.genre!.isNotEmpty)
                        ...item.genre!.take(2).map((g) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                g,
                                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w500, shadows: [Shadow(blurRadius: 4, color: Colors.black)]),
                              ),
                            )),
                      if (item.genre != null && item.genre!.isNotEmpty && item.year != null && item.year! > 0)
                        const SizedBox(width: 6),
                      const Spacer(),
                      if ((item.imdbRating ?? 0) > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, size: 14, color: Colors.white),
                              const SizedBox(width: 5),
                              Text(item.ratingText, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Play button overlay
            Positioned(
              bottom: 24,
              right: 20,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFBB2A34),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: const Color(0xFFBB2A34).withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: const Icon(Icons.play_arrow, color: Colors.white, size: 26),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: double.infinity,
      height: widget.height,
      color: const Color(0xFF1E232E),
      child: const Center(child: Icon(Icons.movie, color: Color(0xFF4B5563), size: 48)),
    );
  }
}
