import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../providers.dart';
import '../widgets/glass_card.dart';
import '../widgets/content_card.dart';
import '../widgets/bottom_nav.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0F),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
            child: GlassCard(
              color: const Color(0x1AFFFFFF),
              padding: EdgeInsets.zero,
              borderRadius: BorderRadius.circular(16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search movies, shows, anime...',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8), size: 20),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF94A3B8), size: 18),
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                            context.read<AppProvider>().search('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                ),
                onChanged: (v) => setState(() => _query = v),
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty) {
                    context.read<AppProvider>().search(v.trim());
                  }
                },
              ),
            ),
          ),
          if (_query.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text('Results for "$_query"', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Consumer<AppProvider>(
                builder: (context, provider, child) {
                  if (provider.searchLoading && provider.searchResults.isEmpty) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34)));
                  }
                  if (provider.searchResults.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search, color: Color(0xFF4B5563), size: 48),
                          const SizedBox(height: 12),
                          Text('No results found', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 16)),
                        ],
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: provider.searchResults.length,
                    itemBuilder: (context, i) => ContentCard(
                      width: double.infinity,
                      item: provider.searchResults[i],
                      onTap: () => context.go('/detail/${provider.searchResults[i].subjectId}'),
                    ),
                  );
                },
              ),
            ),
          ] else ...[
            // Trending suggestions
            Expanded(
              child: Consumer<AppProvider>(
                builder: (context, provider, child) {
                  if (provider.trending.isEmpty) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34)));
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Text('Trending', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: provider.trending.length,
                          itemBuilder: (context, i) => ContentCard(
                            width: double.infinity,
                            item: provider.trending[i],
                            onTap: () => context.go('/detail/${provider.trending[i].subjectId}'),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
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
}
