import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Bottom navigation bar with Home / Movies / Anime / Shorts / Search.
class OttBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const OttBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<_NavItem> _items = [
    _NavItem('Home', Icons.home, Icons.home, '/'),
    _NavItem('Movies', Icons.movie, Icons.movie, '/browse/1'),
    _NavItem('Anime', Icons.play_arrow, Icons.play_arrow, '/browse/2'),
    _NavItem('Shorts', Icons.local_fire_department, Icons.local_fire_department, '/browse/7'),
    _NavItem('Search', Icons.search, Icons.search, '/search'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      decoration: BoxDecoration(
        color: const Color(0x0DFFFFFF),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final isSelected = currentIndex == i;
              return _buildNavItem(context, item, isSelected, i);
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, _NavItem item, bool selected, int index) {
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 70,
        height: double.infinity,
        decoration: BoxDecoration(
          color: selected ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? item.fillIcon : item.regularIcon,
              size: selected ? 26 : 22,
              color: selected ? Colors.white : const Color(0xFF94A3B8),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF94A3B8),
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Navigate to the route for a given tab index.
  static String routeFor(int index) => _items[index].route;
}

class _NavItem {
  final String label;
  final IconData regularIcon;
  final IconData fillIcon;
  final String route;
  const _NavItem(this.label, this.regularIcon, this.fillIcon, this.route);
}
