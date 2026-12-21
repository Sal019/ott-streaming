import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

/// Base URL for the local one-api server.
const String apiBaseUrl = 'http://127.0.0.1:3000';

/// API service for the OTT streaming app.
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// GET a path and return parsed JSON.
  Future<Map<String, dynamic>> _getJson(String path, {Map<String, String>? query}) async {
    final uri = Uri.parse('$apiBaseUrl$path').replace(queryParameters: query);
    final response = await _client.get(uri, headers: {
      'Accept': 'application/json',
      'Accept-Encoding': 'gzip, br',
      'Origin': 'http://127.0.0.1',
    }).timeout(const Duration(seconds: 30));
    if (response.statusCode >= 400) {
      throw ApiException('Request failed: ${response.statusCode}', response.statusCode);
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }

  /// Homepage sections.
  Future<List<HomeSection>> getHomeSections() async {
    final data = await _getJson('/api/home-sections');
    final sections = (data['sections'] as List<dynamic>?)
        ?.map((e) => HomeSection.fromJson(e as Map<String, dynamic>))
        .toList() ?? [];
    return sections;
  }

  /// Items within a section / tab.
  Future<List<ContentItem>> getSectionItems({
    required String opId,
    String? tabId,
    int page = 1,
    int perPage = 24,
  }) async {
    final data = await _getJson(
      '/api/home-sections/$opId',
      query: {
        if (tabId != null) 'tabId': tabId,
        'page': page.toString(),
        'perPage': perPage.toString(),
      },
    );
    final results = (data['results'] as List<dynamic>?)
        ?.map((e) => ContentItem.fromJson(e as Map<String, dynamic>))
        .toList() ?? [];
    return results;
  }

  /// Browse catalog by channel.
  Future<List<ContentItem>> browse({
    int channelId = 1,
    int page = 1,
    int perPage = 36,
    String sort = 'Latest',
    String? genre,
    String? country,
    String? year,
    String? tag,
  }) async {
    final data = await _getJson(
      '/api/browse',
      query: {
        'channelId': channelId.toString(),
        'page': page.toString(),
        'perPage': perPage.toString(),
        'sort': sort,
        if (genre != null) 'genre': genre,
        if (country != null) 'country': country,
        if (year != null) 'year': year,
        if (tag != null) 'tag': tag,
      },
    );
    final results = (data['results'] as List<dynamic>?)
        ?.map((e) => ContentItem.fromJson(e as Map<String, dynamic>))
        .toList() ?? [];
    return results;
  }

  /// Search titles.
  Future<SearchResult> search({required String q, int page = 1, int perPage = 24}) async {
    final data = await _getJson(
      '/api/search',
      query: {
        'q': q,
        'page': page.toString(),
        'perPage': perPage.toString(),
      },
    );
    return SearchResult.fromJson(data);
  }

  /// Full detail of a title.
  Future<ContentDetail> getDetail(String subjectId) async {
    final data = await _getJson('/api/app/detail/$subjectId');
    return ContentDetail.fromJson(data);
  }

  /// Episodes for a series / anime / short TV.
  Future<List<EpisodeItem>> getEpisodes(String subjectId, {int se = 1}) async {
    final data = await _getJson('/api/app/episodes/$subjectId?se=$se');
    final episodes = (data['episodes'] as List<dynamic>?)
        ?.map((e) => EpisodeItem.fromJson(e as Map<String, dynamic>))
        .toList() ?? [];
    return episodes;
  }

  /// Playback info for a title.
  Future<PlayInfo> getPlayInfo({
    required String subjectId,
    required int se,
    required int ep,
    required String detailPath,
  }) async {
    final data = await _getJson(
      '/api/app/play/$subjectId',
      query: {
        'se': se.toString(),
        'ep': ep.toString(),
        'detailPath': detailPath,
      },
    );
    return PlayInfo.fromJson(data);
  }

  /// Proxy subtitle track (returns WebVTT text).
  Future<String> getSubtitleText(String url) async {
    final encoded = Uri.encodeComponent(url);
    final response = await _client.get(
      Uri.parse('$apiBaseUrl/api/subtitle?url=$encoded'),
      headers: {'Accept': 'text/vtt, text/plain, */*'},
    ).timeout(const Duration(seconds: 30));
    if (response.statusCode >= 400) {
      throw ApiException('Subtitle failed: ${response.statusCode}', response.statusCode);
    }
    return response.body;
  }

  /// Trending titles.
  Future<List<ContentItem>> getTrending({String? tabId, int page = 1, int perPage = 24}) async {
    final data = await _getJson(
      '/api/trending',
      query: {
        if (tabId != null) 'tabId': tabId,
        'page': page.toString(),
        'perPage': perPage.toString(),
      },
    );
    final results = (data['results'] as List<dynamic>?)
        ?.map((e) => ContentItem.fromJson(e as Map<String, dynamic>))
        .toList() ?? [];
    return results;
  }

  /// Collections / featured lists.
  Future<List<CollectionItem>> getCollections({int page = 1, int perPage = 20}) async {
    final data = await _getJson(
      '/api/collections',
      query: {'page': page.toString(), 'perPage': perPage.toString()},
    );
    final results = (data['results'] as List<dynamic>?)
        ?.map((e) => CollectionItem.fromJson(e as Map<String, dynamic>))
        .toList() ?? [];
    return results;
  }

  void dispose() => _client.close();
}

/// API error.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

/// A single episode.
class EpisodeItem {
  final int se;
  final int ep;
  final String title;
  final String? thumbnail;
  final int? duration;
  final List<int> resolutions;

  EpisodeItem({
    required this.se,
    required this.ep,
    required this.title,
    this.thumbnail,
    this.duration,
    this.resolutions = const [],
  });

  factory EpisodeItem.fromJson(Map<String, dynamic> json) {
    return EpisodeItem(
      se: json['se'] is int ? json['se'] : int.tryParse(json['se']?.toString() ?? '1') ?? 1,
      ep: json['ep'] is int ? json['ep'] : int.tryParse(json['ep']?.toString() ?? '1') ?? 1,
      title: json['title'] ?? 'Episode',
      thumbnail: json['thumbnail'],
      duration: json['duration'] is int ? json['duration'] : int.tryParse(json['duration']?.toString() ?? '0') ?? 0,
      resolutions: (json['resolutions'] as List<dynamic>?)
          ?.map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0)
          .toList() ?? [],
    );
  }
}
