import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models.dart';
import '../providers.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/bottom_nav.dart';

class PlayScreen extends StatefulWidget {
  final String subjectId;
  final int se;
  final int ep;
  final String detailPath;
  const PlayScreen({super.key, required this.subjectId, required this.se, required this.ep, required this.detailPath});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      context.read<AppProvider>().loadPlayInfo(
        subjectId: widget.subjectId,
        se: widget.se,
        ep: widget.ep,
        detailPath: widget.detailPath,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0B0F),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final playInfo = provider.playInfo;
          if (playInfo == null) {
            if (provider.error != null) {
              return _errorView(context, provider);
            }
            return const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34)));
          }
          return _buildPlayer(context, playInfo, provider);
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
          Text(provider.error ?? 'Failed to load stream', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () {
            context.read<AppProvider>().loadPlayInfo(
              subjectId: widget.subjectId,
              se: widget.se,
              ep: widget.ep,
              detailPath: widget.detailPath,
            );
          }, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildPlayer(BuildContext context, PlayInfo playInfo, AppProvider provider) {
    // Find subtitles
    String? subtitleUrl;
    if (playInfo.captions.isNotEmpty) {
      subtitleUrl = playInfo.captions.first.url;
    }

    return Column(
      children: [
        Expanded(
          child: CustomVideoPlayer(playInfo: playInfo, subtitleUrl: subtitleUrl),
        ),
        // Bottom info bar
        Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          color: const Color(0xFF0A0B0F),
          child: Row(
            children: [
              const Icon(Icons.play_arrow, color: Color(0xFFBB2A34), size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Now Playing', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.w500)),
                    Text('Season ${playInfo.se} · Episode ${playInfo.ep}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
