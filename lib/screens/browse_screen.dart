import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../providers.dart';
import '../api.dart';
import '../widgets/content_card.dart';
import '../widgets/bottom_nav.dart';

class BrowseScreen extends StatefulWidget {
  final int channelId;
  const BrowseScreen({super.key, required this.channelId});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  List<ContentItem> _items = [];
  bool _loading = true;
  int _page = 1;
  String _channelName = 'Browse';

  static const Map<int, String> _channelNames = {
    1: 'Movies',
    2: 'TV Shows',
    4: 'Audio',
    5: 'Education',
    6: 'Music',
    7: 'Short TV',
    8: 'Live',
  };

  @override
  void initState() {
    super.initState();
    _channelName = _channelNames[widget.channelId] ?? 'Browse';
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = ApiService();
      final items = await api.browse(channelId: widget.channelId, page: _page, perPage: 36);
      api.dispose();
      if (mounted) setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0F),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 16),
            child: Row(
              children: [
                Text(
                  _channelName,
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Icon(Icons.filter_list, color: Color(0xFF94A3B8), size: 20),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34)))
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: _items.length,
                    itemBuilder: (context, i) => ContentCard(
                      width: double.infinity,
                      item: _items[i],
                      onTap: () => context.go('/detail/${_items[i].subjectId}'),
                    ),
                  ),
          ),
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
