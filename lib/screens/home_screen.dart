import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../providers.dart';
import '../api.dart';
import '../widgets/glass_card.dart';
import '../widgets/content_card.dart';
import '../widgets/hero_slider.dart';
import '../widgets/bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _didInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      _didInit = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<AppProvider>().loadHome();
        context.read<AppProvider>().loadTrending();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF0A0B0F),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.sections.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34)));
          }

          return RefreshIndicator(
            color: const Color(0xFFBB2A34),
            onRefresh: () => provider.loadHome(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context)),
                SliverToBoxAdapter(child: const SizedBox(height: 16)),
                SliverToBoxAdapter(child: _buildFeatured(context, provider)),
                SliverToBoxAdapter(child: const SizedBox(height: 24)),
                ...provider.sections.map((section) => _buildSection(context, section, provider)).toList(),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<AppProvider>(
        builder: (context, provider, child) => OttBottomNav(
          currentIndex: provider.currentBottomNav,
          onTap: (i) {
            provider.setBottomNav(i);
            switch (i) {
              case 0: context.go('/'); break;
              case 1: context.go('/browse/1'); break;
              case 2: context.go('/browse/2'); break;
              case 3: context.go('/browse/7'); break;
              case 4: context.go('/search'); break;
            }
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'OttStreaming',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFBB2A34), Color(0xFF9D1B2A)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('OS', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Discover what to watch next',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatured(BuildContext context, AppProvider provider) {
    final trending = provider.trending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(color: const Color(0xFFBB2A34), borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 12),
              Text('Featured', style: GoogleFontsStyle.titleLarge(context)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 340,
          child: trending.isNotEmpty
              ? HeroSlider(items: trending, height: 300, onItemTap: () {})
              : const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34))),
        ),
      ],
    );
  }

  Widget _buildSection(BuildContext context, HomeSection section, AppProvider provider) {
    final items = provider.getSectionItems(section.opId);
    final isMultiTab = section.tabs.isNotEmpty;

    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(
              children: [
                Text(
                  section.title,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (isMultiTab) ...[
                  ...section.tabs.take(5).map((tab) => Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: GestureDetector(
                          onTap: () => provider.loadSectionItems(section.opId, tabId: tab.tabId),
                          child: Text(
                            tab.title,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )),
                ],
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34))),
            )
          else
            SizedBox(
              height: 210,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _buildItemCard(context, item, provider);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, ContentItem item, AppProvider provider) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 14),
      child: GestureDetector(
        onTap: () => context.go('/detail/${item.subjectId}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: item.posterUrl.isNotEmpty
                      ? Image.network(
                          item.posterUrl,
                          width: 150,
                          height: 225,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _posterPlaceholder(),
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              width: 150,
                              height: 225,
                              color: const Color(0xFF1E232E),
                              child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                            );
                          },
                        )
                      : _posterPlaceholder(),
                ),
                if (item.typeLabel.isNotEmpty)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Text(
                        item.typeLabel.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                if (item.isAnime)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow, size: 10, color: Colors.white),
                          SizedBox(width: 4),
                          Text('ANIME', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                if ((item.imdbRating ?? 0) > 0)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 11, color: Colors.white),
                          const SizedBox(width: 3),
                          Text(item.ratingText, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, height: 1.15),
            ),
            const SizedBox(height: 3),
            Text(
              '${item.year ?? 0}  •  ${item.genre?.take(1).join('') ?? ''}',
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      width: 150,
      height: 225,
      color: const Color(0xFF1E232E),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.movie, color: Color(0xFF4B5563), size: 32),
            const SizedBox(height: 6),
            Text('No Image', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// Minimal GoogleFonts text style helper (avoid importing google_fonts everywhere)
class GoogleFontsStyle {
  static TextStyle titleLarge(BuildContext context) => Theme.of(context).textTheme.titleLarge ?? const TextStyle();
}
