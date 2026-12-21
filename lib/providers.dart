import 'package:flutter/foundation.dart';
import 'api.dart';
import 'models.dart';

/// Central app state provider.
class AppProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  bool _isLoading = false;
  String? _error;
  List<HomeSection> _sections = [];
  Map<String, List<ContentItem>> _sectionItems = {}; // opId -> items
  List<ContentItem> _trending = [];
  ContentDetail? _detail;
  PlayInfo? _playInfo;
  List<EpisodeItem> _episodes = [];
  List<ContentItem> _searchResults = [];
  List<String> _searchSuggestions = [];
  bool _searchLoading = false;
  int _currentBottomNav = 0;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<HomeSection> get sections => _sections;
  List<ContentItem> get trending => _trending;
  ContentDetail? get detail => _detail;
  PlayInfo? get playInfo => _playInfo;
  List<EpisodeItem> get episodes => _episodes;
  List<ContentItem> get searchResults => _searchResults;
  List<String> get searchSuggestions => _searchSuggestions;
  bool get searchLoading => _searchLoading;
  int get currentBottomNav => _currentBottomNav;

  List<ContentItem> getSectionItems(String opId) =>
      _sectionItems[opId] ?? [];

  /// Load homepage sections.
  Future<void> loadHome() async {
    _setLoading(true);
    try {
      _sections = await _api.getHomeSections();
      // Preload items for the first tab of multi-tab sections
      for (final section in _sections) {
        if (section.subjects.isNotEmpty) {
          _sectionItems[section.opId] = List.from(section.subjects);
        }
        if (section.tabs.isNotEmpty && section.subjects.isEmpty) {
          final items = await _api.getSectionItems(
            opId: section.opId,
            tabId: section.tabs.first.tabId,
            perPage: 24,
          );
          _sectionItems[section.opId] = items;
        }
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Load items for a section.
  Future<void> loadSectionItems(String opId, {String? tabId}) async {
    try {
      final items = await _api.getSectionItems(opId: opId, tabId: tabId, perPage: 24);
      _sectionItems[opId] = items;
      notifyListeners();
    } catch (e) {
      // silently fail for section items - they're supplementary
    }
  }

  /// Load trending items.
  Future<void> loadTrending({String? tabId}) async {
    try {
      _trending = await _api.getTrending(tabId: tabId, perPage: 24);
      notifyListeners();
    } catch (e) {
      _trending = [];
    }
  }

  /// Load detail for a title.
  Future<bool> loadDetail(String subjectId) async {
    _setLoading(true);
    try {
      _detail = await _api.getDetail(subjectId);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Load episodes for a title.
  Future<void> loadEpisodes(String subjectId, {int se = 1}) async {
    try {
      _episodes = await _api.getEpisodes(subjectId, se: se);
      notifyListeners();
    } catch (e) {
      _episodes = [];
    }
  }

  /// Load playback info.
  Future<bool> loadPlayInfo({
    required String subjectId,
    required int se,
    required int ep,
    required String detailPath,
  }) async {
    _setLoading(true);
    try {
      _playInfo = await _api.getPlayInfo(
        subjectId: subjectId,
        se: se,
        ep: ep,
        detailPath: detailPath,
      );
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Search.
  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      _searchSuggestions = [];
      notifyListeners();
      return;
    }
    _searchLoading = true;
    notifyListeners();
    try {
      final result = await _api.search(q: query, perPage: 24);
      _searchResults = result.results;
      _searchSuggestions = result.suggestions;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
      _searchSuggestions = [];
    } finally {
      _searchLoading = false;
      notifyListeners();
    }
  }

  /// Set bottom nav index.
  void setBottomNav(int index) {
    _currentBottomNav = index;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}
