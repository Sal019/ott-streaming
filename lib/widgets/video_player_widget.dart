import 'dart:async';
import 'dart:html' as html;
import 'package:flutter/material.dart';

import 'package:video_player/video_player.dart';
import '../models.dart';

/// A custom premium video player with controls, subtitles, and fullscreen.
class CustomVideoPlayer extends StatefulWidget {
  final PlayInfo playInfo;
  final String? subtitleUrl;

  const CustomVideoPlayer({super.key, required this.playInfo, this.subtitleUrl});

  @override
  State<CustomVideoPlayer> createState() => _CustomVideoPlayerState();
}

class _CustomVideoPlayerState extends State<CustomVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isFullscreen = false;
  bool _isBuffering = false;
  bool _muted = false;
  double _volume = 1.0;
  Timer? _controlsTimer;
  String? _error;
  StreamSubscription? _fullscreenSubscription;

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _enableFullscreenListener();
  }

  Future<void> _initPlayer() async {
    try {
      final stream = widget.playInfo.bestWebStream;
      final playUrl = stream.proxyUrl ?? stream.url;

      _controller = VideoPlayerController.networkUrl(
        Uri.parse(playUrl),
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
        ),
      );

      // Add headers if direct play
      if (stream.proxyUrl == null && widget.playInfo.headers != null) {
        // video_player web doesn't easily support custom headers on networkUrl;
        // the proxy URL handles this server-side.
      }

      await _controller!.initialize();
      if (!mounted) return;

      setState(() {
        _isInitialized = true;
        _isPlaying = true;
      });
      _controller!.play();

      _controller!.addListener(() {
        if (!mounted) return;
        setState(() {
          _isPlaying = _controller!.value.isPlaying;
          _isBuffering = _controller!.value.isBuffering;
        });
      });

      _controller!.setLooping(false);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  void _enableFullscreenListener() {
    _fullscreenSubscription = html.document.onFullscreenChange.listen((_) {
      if (mounted) {
        setState(() => _isFullscreen = html.document.fullscreenElement != null);
      }
    });
  }

  void _togglePlay() {
    if (!_isInitialized || _controller == null) return;
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _controller!.play();
      } else {
        _controller!.pause();
      }
    });
    _resetControlsTimer();
  }

  void _toggleMute() {
    if (_controller == null) return;
    setState(() {
      _muted = !_muted;
      _controller!.setVolume(_muted ? 0.0 : _volume);
    });
    _resetControlsTimer();
  }

  void _setVolume(double v) {
    setState(() {
      _volume = v;
      _muted = v == 0;
      _controller?.setVolume(v);
    });
    _resetControlsTimer();
  }

  void _seekToRelative(int seconds) {
    if (_controller == null) return;
    final pos = _controller!.value.position.inSeconds + seconds;
    final duration = _controller!.value.duration.inSeconds;
    final newPos = pos.clamp(0, duration);
    _controller!.seekTo(Duration(seconds: newPos));
    _resetControlsTimer();
  }

  void _toggleFullscreen() async {
    if (_controller == null) return;
    final elem = html.document.querySelector('video') as html.VideoElement?;
    if (elem == null) return;
    if (!_isFullscreen) {
      elem.requestFullscreen();
    } else {
      html.document.exitFullscreen();
    }
  }

  void _resetControlsTimer() {
    _controlsTimer?.cancel();
    if (_isPlaying) {
      _controlsTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _showControls = false);
      });
    } else {
      setState(() => _showControls = true);
    }
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _controlsTimer?.cancel();
    _fullscreenSubscription?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _errorView();
    }

    if (!_isInitialized || _controller == null) {
      return _loadingView();
    }

    final size = MediaQuery.of(context).size;
    final position = _controller!.value.position;
    final duration = _controller!.value.duration;

    return Stack(
      children: [
        // Video
        GestureDetector(
          onTap: () => setState(() => _showControls = !_showControls),
          child: AspectRatio(
            aspectRatio: _controller!.value.aspectRatio,
            child: Stack(
              children: [
                VideoPlayer(_controller!),
                if (_isBuffering)
                  Container(
                    color: Colors.black.withValues(alpha: 0.6),
                    child: const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34))),
                  ),
                // Center play/pause
                if (_showControls && !_isPlaying && !_isBuffering)
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.play_arrow, color: Colors.white, size: 36),
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Controls overlay
        if (_showControls) _controlsOverlay(position, duration, size),
      ],
    );
  }

  Widget _loadingView() {
    return Container(
      color: const Color(0xFF0A0B0F),
      child: const Center(child: CircularProgressIndicator(color: Color(0xFFBB2A34))),
    );
  }

  Widget _errorView() {
    return Container(
      color: const Color(0xFF0A0B0F),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 40),
            const SizedBox(height: 12),
            const Text('Unable to play video', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(_error ?? '', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() => _error = null);
                _initPlayer();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlsOverlay(Duration position, Duration duration, Size size) {
    final progress = duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.0),
              Colors.black.withValues(alpha: 0.0),
              Colors.black.withValues(alpha: 0.55),
              Colors.black.withValues(alpha: 0.85),
            ],
            stops: const [0.0, 0.5, 0.75, 1.0],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Progress bar
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Column(
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFFBB2A34),
                      inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
                      thumbColor: const Color(0xFFBB2A34),
                      overlayColor: const Color(0xFFBB2A34).withValues(alpha: 0.2),
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      value: progress.clamp(0.0, 1.0),
                      onChanged: (v) {
                        if (_controller == null) return;
                        _controller!.seekTo(Duration(milliseconds: (v * duration.inMilliseconds).round()));
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(position), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                        Text(_formatDuration(duration), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Control buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Row(
                children: [
                  // Rewind 10s
                  _controlButton(Icons.replay, '−10s', () => _seekToRelative(-10)),
                  const SizedBox(width: 16),
                  // Play / Pause
                  GestureDetector(
                    onTap: _togglePlay,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFBB2A34),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: const Color(0xFFBB2A34).withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Forward 10s
                  _controlButton(Icons.forward, '+10s', () => _seekToRelative(10)),
                  const Spacer(),
                  // Volume
                  _volumeControl(),
                  const SizedBox(width: 12),
                  // Fullscreen
                  _controlButton(
                    _isFullscreen ? Icons.cast : Icons.cast,
                    _isFullscreen ? 'Exit Fullscreen' : 'Fullscreen',
                    _toggleFullscreen,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(child: Icon(icon, color: Colors.white, size: 20)),
        ),
      ),
    );
  }

  Widget _volumeControl() {
    return Tooltip(
      message: _muted ? 'Unmute' : 'Volume',
      child: GestureDetector(
        onTap: _toggleMute,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _muted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                  size: 18,
                ),
                if (_volume > 0 && !_muted)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    height: 4,
                    width: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFFBB2A34),
                      borderRadius: BorderRadius.circular(2),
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
