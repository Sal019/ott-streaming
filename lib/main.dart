import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'api.dart';
import 'models.dart';
import 'providers.dart';
import 'screens/home_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/play_screen.dart';
import 'screens/search_screen.dart';
import 'screens/browse_screen.dart';

void main() {
  runApp(const OttApp());
}

class OttApp extends StatelessWidget {
  const OttApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp.router(
        title: 'OttStreaming',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        routerConfig: _router,
      ),
    );
  }

  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/browse/:channelId', builder: (context, state) {
        final channelId = int.tryParse(state.pathParameters['channelId'] ?? '1') ?? 1;
        return BrowseScreen(channelId: channelId);
      }),
      GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
      GoRoute(
        path: '/detail/:subjectId',
        builder: (context, state) => DetailScreen(subjectId: state.pathParameters['subjectId']!),
      ),
      GoRoute(
        path: '/play/:subjectId',
        builder: (context, state) => PlayScreen(
          subjectId: state.pathParameters['subjectId']!,
          se: int.tryParse(state.uri.queryParameters['se'] ?? '0') ?? 0,
          ep: int.tryParse(state.uri.queryParameters['ep'] ?? '0') ?? 0,
          detailPath: state.uri.queryParameters['detailPath'] ?? '',
        ),
      ),
    ],
  );

  static ThemeData _buildTheme() {
    final ColorScheme dark = const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFBB2A34),
      onPrimary: Colors.white,
      secondary: Color(0xFF374151),
      onSecondary: Colors.white,
      surface: Color(0xFF111318),
      onSurface: Colors.white,
      surfaceVariant: Color(0xFF1C1F26),
      onSurfaceVariant: Color(0xFFCBD5E1),
      background: Color(0xFF0A0B0F),
      onBackground: Colors.white,
      error: Color(0xFFEF4444),
      onError: Colors.white,
      outline: Color(0xFF2A2D36),
      shadow: Colors.black,
      inverseSurface: Color(0xFF1F232B),
      onInverseSurface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: dark,
      scaffoldBackgroundColor: dark.background,
      cardColor: dark.surface,
      dividerColor: dark.outline,
      textTheme: GoogleFonts.soraTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.sora(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
        displayMedium: GoogleFonts.sora(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white),
        headlineLarge: GoogleFonts.sora(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
        headlineMedium: GoogleFonts.sora(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        titleLarge: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
        titleMedium: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
        bodyLarge: GoogleFonts.sora(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.white),
        bodyMedium: GoogleFonts.sora(fontSize: 14, fontWeight: FontWeight.w400, color: Color(0xFFE2E8F0)),
        labelLarge: GoogleFonts.sora(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        bodySmall: GoogleFonts.sora(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF94A3B8)),
        labelSmall: GoogleFonts.sora(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF94A3B8)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: dark.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dark.outline.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dark.primary),
        ),
        hintStyle: GoogleFonts.sora(color: Color(0xFF64748B), fontSize: 14),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: const Color(0xFF0A0B0F).withValues(alpha: 0.85),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: Color(0xFF64748B),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedIconTheme: const IconThemeData(size: 26),
        unselectedIconTheme: const IconThemeData(size: 22),
      ),
    );
  }
}
