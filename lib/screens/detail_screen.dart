import 'dart:html' as html;
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../providers.dart';
import '../api.dart';
import '../widgets/glass_card.dart';
import '../widgets/content_card.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/bottom_nav.dart';

class DetailScreen extends StatefulWidget {
  final String subjectId;
  const DetailScreen({super.key, required this.subjectId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _loaded = false;
  bool _isPlaying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      context.read<AppProvider>().loadDetail(widget.subjectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF0A0B0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.bookmark, color: Colors.white), onPressed: _toggleWatchlist),
          IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: _share),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final detail = provider.detail;
          if (detail == null) {
            if (provider.error != null) {
              return _errorView(context, provider);
            }
            return const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34)));
          }
          return _buildDetail(context, detail, provider);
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

  Widget _errorView(BuildContext context, AppProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 40),
          const SizedBox(height: 12),
          Text(provider.error ?? 'Failed to load', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => context.read<AppProvider>().loadDetail(widget.subjectId), child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildDetail(BuildContext context, ContentDetail detail, AppProvider provider) {
    final backdrop = detail.backdropUrl.isNotEmpty ? detail.backdropUrl : null;
    final poster = detail.posterUrl.isNotEmpty ? detail.posterUrl : null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Backdrop hero
          if (backdrop != null) ...[
            Stack(
              children: [
                Image.network(
                  backdrop,
                  width: double.infinity,
                  height: 320,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _backdropPlaceholder(),
                ),
                Container(
                  width: double.infinity,
                  height: 320,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF0A0B0F).withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
                // Play button
                Positioned(
                  bottom: 32,
                  left: 24,
                  right: 24,
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isPlaying ? null : () => _playNow(context, detail, provider),
                      icon: const Icon(Icons.play_arrow, size: 20),
                      label: const Text('Play Trailer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFBB2A34),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ] else ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: ElevatedButton.icon(
                  onPressed: _isPlaying ? null : () => _playNow(context, detail, provider),
                  icon: const Icon(Icons.play_arrow, size: 20),
                  label: const Text('Play Trailer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFBB2A34),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ),
          ],

          // Info card (glass)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (poster != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            poster,
                            width: 120,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _posterPlaceholder(),
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detail.title,
                              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.15),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFBB2A34),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    detail.typeLabel.toUpperCase(),
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                                  ),
                                ),
                                if (detail.isAnime) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7C3AED),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text('ANIME', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                                const Spacer(),
                                if ((detail.imdbRating ?? 0) > 0)
                                  Row(
                                    children: [
                                      const Icon(Icons.star, color: Color(0xFFF59E0B), size: 16),
                                      const SizedBox(width: 4),
                                      Text((detail.imdbRating ?? 0).toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                if (detail.year != null && detail.year! > 0)
                                  Text('${detail.year}', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w500)),
                                if (detail.year != null && detail.year! > 0)
                                  const SizedBox(width: 10),
                                if (detail.country != null && detail.country!.isNotEmpty)
                                  Text(detail.country!.join('  •  '), style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w500)),
                                if (detail.country != null && detail.country!.isNotEmpty && detail.genre != null && detail.genre!.isNotEmpty)
                                  const SizedBox(width: 10),
                                if (detail.genre != null && detail.genre!.isNotEmpty)
                                  Text(detail.genre!.join('  •  '), style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w500)),
                              ],
                            ),
                            if (detail.duration != null && detail.duration! > 0) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${detail.duration ~/ 60} min',
                                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (detail.description != null && detail.description!.isNotEmpty) ...[
                    Text('About', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(
                      detail.description!,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14, height: 1.5),
                    ),
                    const SizedBox(height: 18),
                  ],
                  // Languages
                  if (detail.languages.isNotEmpty) ...[
                    Text('Audio Languages', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: detail.languages.map((lang) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: lang.original ? const Color(0xFFBB2A34).withValues(alpha: 0.15) : const Color(0x1AFFFFFF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: lang.original ? const Color(0xFFBB2A34) : Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (lang.original)
                                const Icon(Icons.star, size: 12, color: Color(0xFFBB2A34)),
                              if (lang.original) const SizedBox(width: 4),
                              Text(lang.name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                  ],
                  // Cast
                  if (detail.cast.isNotEmpty) ...[
                    Text('Cast', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 95,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: detail.cast.length.clamp(0, 8),
                        itemBuilder: (context, i) {
                          final member = detail.cast[i];
                          return Container(
                            width: 72,
                            margin: const EdgeInsets.only(right: 12),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: member.avatarUrl.isNotEmpty
                                      ? Image.network(
                                          member.avatarUrl,
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => _avatarPlaceholder(),
                                        )
                                      : _avatarPlaceholder(),
                                ),
                                const SizedBox(height: 6),
                                Text(member.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(member.character ?? member.role ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11)),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  // Seasons / Episodes
                  if (detail.totalSeasons > 1 || (detail.totalSeasons == 1 && detail.typeLabel.toLowerCase() != 'movie')) ...[
                    Text('Seasons', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: detail.seasons.length,
                        itemBuilder: (context, i) {
                          final season = detail.seasons[i];
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: GestureDetector(
                              onTap: () => provider.loadEpisodes(detail.subjectId, se: season.se),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0x1AFFFFFF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('S${season.se}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                                    Text('${season.maxEp} eps', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ],
              ),
            ),
          ),

          // Episodes section
          if (provider.episodes.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Episodes', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  Text('${provider.episodes.length} episodes', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: provider.episodes.length,
                itemBuilder: (context, i) {
                  final ep = provider.episodes[i];
                  return _episodeCard(ep, detail, provider);
                },
              ),
            ),
            const SizedBox(height: 30),
          ],

          // Related content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('More Like This', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                TextButton(onPressed: () {}, child: const Text('See All', style: TextStyle(color: Color(0xFFBB2A34), fontWeight: FontWeight.w600))),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 210,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 6,
                itemBuilder: (context, i) => ContentCard(
                  width: 150,
                  item: ContentItem(
                    subjectId: 'rel_$i',
                    title: 'Related Title $i',
                    typeLabel: 'Movie',
                    imdbRating: 7.0 + (i * 0.3),
                    genre: ['Drama'],
                  ),
                  onTap: () {},
                ),
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _episodeCard(EpisodeItem ep, ContentDetail detail, AppProvider provider) {
    return Container(
      width: 110,
      decoration: BoxDecoration(
        color: const Color(0x0DFFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  child: ep.thumbnail != null && ep.thumbnail!.isNotEmpty
                      ? Image.network(
                          ep.thumbnail!,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _episodePlaceholder(),
                        )
                      : _episodePlaceholder(),
                ),
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(5)),
                    child: Text('E${ep.ep}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(ep.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  ep.duration != null && ep.duration! > 0 ? '${ep.duration! ~/ 60} min' : '',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => _playEpisode(context, ep, detail, provider),
              child: const Text('Play', style: TextStyle(color: Color(0xFFBB2A34), fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _backdropPlaceholder() {
    return Container(width: double.infinity, height: 320, color: const Color(0xFF1E232E));
  }

  Widget _posterPlaceholder() {
    return Container(width: 120, height: 180, color: const Color(0xFF1E232E), child: Center(child: Icon(Icons.movie, color: Color(0xFF4B5563), size: 32)));
  }

  Widget _avatarPlaceholder() {
    return Container(width: 72, height: 72, color: const Color(0xFF1E232E), child: const Center(child: Icon(Icons.person, color: Color(0xFF4B5563), size: 28)));
  }

  Widget _episodePlaceholder() {
    return Container(color: const Color(0xFF1E232E), child: const Center(child: Icon(Icons.play_arrow, color: Color(0xFF4B5563), size: 28)));
  }

  void _toggleWatchlist() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to watchlist'), backgroundColor: Color(0xFFBB2A34)));
  }

  void _share() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Share link copied'), backgroundColor: Color(0xFFBB2A34)));
  }

  void _playNow(BuildContext context, ContentDetail detail, AppProvider provider) async {
    final se = detail.totalSeasons > 0 ? 1 : 0;
    final ep = 0;
    final path = detail.detailPath ?? '';
    setState(() => _isPlaying = true);
    final ok = await provider.loadPlayInfo(
      subjectId: detail.subjectId,
      se: se,
      ep: ep,
      detailPath: path,
    );
    setState(() => _isPlaying = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to load stream'), backgroundColor: const Color(0xFFEF4444)),
      );
      return;
    }
    context.go('/play/${detail.subjectId}?se=$se&ep=$ep&detailPath=${Uri.encodeComponent(path)}');
  }

  void _playEpisode(BuildContext context, EpisodeItem ep, ContentDetail detail, AppProvider provider) async {
    setState(() => _isPlaying = true);
    final path = detail.detailPath ?? '';
    final ok = await provider.loadPlayInfo(
      subjectId: detail.subjectId,
      se: ep.se,
      ep: ep.ep,
      detailPath: path,
    );
    setState(() => _isPlaying = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to load stream'), backgroundColor: const Color(0xFFEF4444)),
      );
      return;
    }
    context.go('/play/${detail.subjectId}?se=${ep.se}&ep=${ep.ep}&detailPath=${Uri.encodeComponent(path)}');
  }
}
