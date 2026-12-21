import 'dart:convert';

/// A normalized content card returned by the API.
class ContentItem {
  final String subjectId;
  final String title;
  final String typeLabel;
  final String? poster;
  final String? backdrop;
  final String? detailPath;
  final int? year;
  final double? imdbRating;
  final List<String>? genre;
  final bool isAnime;
  final int subjectType;
  final int totalSeasons;
  final int totalEpisodes;
  final bool hasResource;
  final String? releaseDate;

  ContentItem({
    required this.subjectId,
    required this.title,
    required this.typeLabel,
    this.poster,
    this.backdrop,
    this.detailPath,
    this.year,
    this.imdbRating,
    this.genre,
    this.isAnime = false,
    this.subjectType = 1,
    this.totalSeasons = 0,
    this.totalEpisodes = 0,
    this.hasResource = false,
    this.releaseDate,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      subjectId: json['subjectId']?.toString() ?? '',
      title: json['title'] ?? '',
      typeLabel: json['typeLabel'] ?? '',
      poster: json['poster'],
      backdrop: json['backdrop'],
      detailPath: json['detailPath'],
      year: json['year'] is int ? json['year'] : int.tryParse(json['year']?.toString() ?? '0'),
      imdbRating: json['imdbRating'] is num ? (json['imdbRating'] as num).toDouble() : double.tryParse(json['imdbRating']?.toString() ?? '0'),
      genre: (json['genre'] as List<dynamic>?)?.cast<String>(),
      isAnime: json['isAnime'] == true,
      subjectType: json['subjectType'] is int ? json['subjectType'] : int.tryParse(json['subjectType']?.toString() ?? '1') ?? 1,
      totalSeasons: json['totalSeasons'] is int ? json['totalSeasons'] : int.tryParse(json['totalSeasons']?.toString() ?? '0') ?? 0,
      totalEpisodes: json['totalEpisodes'] is int ? json['totalEpisodes'] : int.tryParse(json['totalEpisodes']?.toString() ?? '0') ?? 0,
      hasResource: json['hasResource'] == true,
      releaseDate: json['releaseDate']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subjectId': subjectId,
      'title': title,
      'typeLabel': typeLabel,
      'poster': poster,
      'backdrop': backdrop,
      'detailPath': detailPath,
      'year': year,
      'imdbRating': imdbRating,
      'genre': genre,
      'isAnime': isAnime,
      'subjectType': subjectType,
      'totalSeasons': totalSeasons,
      'totalEpisodes': totalEpisodes,
      'hasResource': hasResource,
      'releaseDate': releaseDate,
    };
  }

  String get posterUrl => poster != null ? Uri.parse(poster!).toString() : '';
  String get backdropUrl => backdrop != null ? Uri.parse(backdrop!).toString() : '';
  bool get isMovie => typeLabel.toLowerCase() == 'movie';
  bool get isSeries => typeLabel.toLowerCase() == 'series' || typeLabel.toLowerCase() == 'tv show';
  bool get isShortTv => subjectType == 7 || typeLabel.toLowerCase() == 'shorttv';
  String get ratingText => imdbRating != null ? imdbRating!.toStringAsFixed(1) : '—';
}

/// Full detail of a title.
class ContentDetail {
  final String subjectId;
  final String title;
  final String typeLabel;
  final String? poster;
  final String? backdrop;
  final String? detailPath;
  final String? description;
  final int? year;
  final double? imdbRating;
  final List<String>? genre;
  final List<String>? country;
  final List<String>? subtitles;
  final List<ContentLanguage> languages;
  final List<CastMember> cast;
  final List<SeasonInfo> seasons;
  final String? trailerUrl;
  final bool isAnime;
  final int totalSeasons;
  final int totalEpisodes;
  final int duration;
  final bool hasResource;

  ContentDetail({
    required this.subjectId,
    required this.title,
    required this.typeLabel,
    this.poster,
    this.backdrop,
    this.detailPath,
    this.description,
    this.year,
    this.imdbRating,
    this.genre,
    this.country,
    this.subtitles,
    this.languages = const [],
    this.cast = const [],
    this.seasons = const [],
    this.trailerUrl,
    this.isAnime = false,
    this.totalSeasons = 0,
    this.totalEpisodes = 0,
    this.duration = 0,
    this.hasResource = false,
  });

  factory ContentDetail.fromJson(Map<String, dynamic> json) {
    return ContentDetail(
      subjectId: json['subjectId']?.toString() ?? '',
      title: json['title'] ?? '',
      typeLabel: json['typeLabel'] ?? '',
      poster: json['poster'],
      backdrop: json['backdrop'],
      detailPath: json['detailPath'],
      description: json['description'],
      year: json['year'] is int ? json['year'] : int.tryParse(json['year']?.toString() ?? '0'),
      imdbRating: json['imdbRating'] is num ? (json['imdbRating'] as num).toDouble() : double.tryParse(json['imdbRating']?.toString() ?? '0'),
      genre: (json['genre'] as List<dynamic>?)?.cast<String>(),
      country: (json['country'] as List<dynamic>?)?.cast<String>(),
      subtitles: (json['subtitles'] as List<dynamic>?)?.cast<String>(),
      languages: (json['languages'] as List<dynamic>?)
          ?.map((e) => ContentLanguage.fromJson(e))
          .toList() ?? [],
      cast: (json['cast'] as List<dynamic>?)
          ?.map((e) => CastMember.fromJson(e))
          .toList() ?? [],
      seasons: (json['seasons'] as List<dynamic>?)
          ?.map((e) => SeasonInfo.fromJson(e))
          .toList() ?? [],
      trailerUrl: json['trailerUrl'],
      isAnime: json['isAnime'] == true,
      totalSeasons: json['totalSeasons'] is int ? json['totalSeasons'] : int.tryParse(json['totalSeasons']?.toString() ?? '0') ?? 0,
      totalEpisodes: json['totalEpisodes'] is int ? json['totalEpisodes'] : int.tryParse(json['totalEpisodes']?.toString() ?? '0') ?? 0,
      duration: json['duration'] is int ? json['duration'] : int.tryParse(json['duration']?.toString() ?? '0') ?? 0,
      hasResource: json['hasResource'] == true,
    );
  }

  String get posterUrl => poster != null ? Uri.parse(poster!).toString() : '';
  String get backdropUrl => backdrop != null ? Uri.parse(backdrop!).toString() : '';
}

/// A spoken/audio language option.
class ContentLanguage {
  final String lang;
  final String name;
  final bool original;
  final String? detailPath;

  ContentLanguage({
    required this.lang,
    required this.name,
    this.original = false,
    this.detailPath,
  });

  factory ContentLanguage.fromJson(Map<String, dynamic> json) {
    return ContentLanguage(
      lang: json['lang'] ?? '',
      name: json['name'] ?? '',
      original: json['original'] == true,
      detailPath: json['detailPath'],
    );
  }
}

/// A cast member.
class CastMember {
  final String staffId;
  final String name;
  final String? avatar;
  final String? detailPath;
  final String? character;
  final String? role;

  CastMember({
    required this.staffId,
    required this.name,
    this.avatar,
    this.detailPath,
    this.character,
    this.role,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      staffId: json['staffId']?.toString() ?? '',
      name: json['name'] ?? '',
      avatar: json['avatar'],
      detailPath: json['detailPath'],
      character: json['character'],
      role: json['role'],
    );
  }

  String get avatarUrl => avatar != null ? Uri.parse(avatar!).toString() : '';
}

/// Season information.
class SeasonInfo {
  final int se;
  final int maxEp;
  final List<ResolutionInfo> resolutions;

  SeasonInfo({
    required this.se,
    required this.maxEp,
    this.resolutions = const [],
  });

  factory SeasonInfo.fromJson(Map<String, dynamic> json) {
    return SeasonInfo(
      se: json['se'] is int ? json['se'] : int.tryParse(json['se']?.toString() ?? '1') ?? 1,
      maxEp: json['maxEp'] is int ? json['maxEp'] : int.tryParse(json['maxEp']?.toString() ?? '0') ?? 0,
      resolutions: (json['resolutions'] as List<dynamic>?)
          ?.map((e) => ResolutionInfo.fromJson(e))
          .toList() ?? [],
    );
  }
}

/// Resolution info for a season/episode.
class ResolutionInfo {
  final int resolution;
  final int epNum;

  ResolutionInfo({required this.resolution, required this.epNum});

  factory ResolutionInfo.fromJson(Map<String, dynamic> json) {
    return ResolutionInfo(
      resolution: json['resolution'] is int ? json['resolution'] : int.tryParse(json['resolution']?.toString() ?? '0') ?? 0,
      epNum: json['epNum'] is int ? json['epNum'] : int.tryParse(json['epNum']?.toString() ?? '0') ?? 0,
    );
  }
}

/// Playback stream information.
class PlayStream {
  final String format;
  final String id;
  final String url;
  final String? proxyUrl;
  final String resolutions;
  final int size;
  final int duration;
  final String codecName;
  final bool vipLocked;
  final String? signCookie;
  final String source;

  PlayStream({
    required this.format,
    required this.id,
    required this.url,
    this.proxyUrl,
    required this.resolutions,
    required this.size,
    required this.duration,
    required this.codecName,
    required this.vipLocked,
    this.signCookie,
    required this.source,
  });

  factory PlayStream.fromJson(Map<String, dynamic> json) {
    return PlayStream(
      format: json['format'] ?? '',
      id: json['id']?.toString() ?? '',
      url: json['url'] ?? '',
      proxyUrl: json['proxyUrl'],
      resolutions: json['resolutions']?.toString() ?? '',
      size: json['size'] is int ? json['size'] : int.tryParse(json['size']?.toString() ?? '0') ?? 0,
      duration: json['duration'] is int ? json['duration'] : int.tryParse(json['duration']?.toString() ?? '0') ?? 0,
      codecName: json['codecName'] ?? '',
      vipLocked: json['vipLocked'] == true,
      signCookie: json['signCookie'],
      source: json['source'] ?? '',
    );
  }
}

/// Playback response from /api/app/play/:id.
class PlayInfo {
  final String subjectId;
  final int se;
  final int ep;
  final String detailPath;
  final bool hasResource;
  final bool directPlay;
  final List<PlayStream> streams;
  final PlayStream? best;
  final Map<String, String>? headers;
  final List<CaptionTrack> captions;
  final int? maxResolution;

  PlayInfo({
    required this.subjectId,
    required this.se,
    required this.ep,
    required this.detailPath,
    required this.hasResource,
    required this.directPlay,
    required this.streams,
    this.best,
    this.headers,
    this.captions = const [],
    this.maxResolution,
  });

  factory PlayInfo.fromJson(Map<String, dynamic> json) {
    return PlayInfo(
      subjectId: json['subjectId']?.toString() ?? '',
      se: json['se'] is int ? json['se'] : int.tryParse(json['se']?.toString() ?? '0') ?? 0,
      ep: json['ep'] is int ? json['ep'] : int.tryParse(json['ep']?.toString() ?? '0') ?? 0,
      detailPath: json['detailPath'] ?? '',
      hasResource: json['hasResource'] == true,
      directPlay: json['directPlay'] == true,
      streams: (json['streams'] as List<dynamic>?)
          ?.map((e) => PlayStream.fromJson(e))
          .toList() ?? [],
      best: json['best'] != null ? PlayStream.fromJson(json['best']) : null,
      headers: json['headers'] != null
          ? Map<String, String>.from(json['headers'] as Map)
          : null,
      captions: (json['captions'] as List<dynamic>?)
          ?.map((e) => CaptionTrack.fromJson(e))
          .toList() ?? [],
      maxResolution: json['playConfig'] != null && json['playConfig'] is Map
          ? int.tryParse(json['playConfig']['maxResolution']?.toString() ?? '0') ?? 0
          : 0,
    );
  }

  /// Pick the best playable stream for web (prefer MP4, then DASH).
  PlayStream get bestWebStream {
    // Prefer non-VIP MP4 first
    for (final s in streams) {
      if (s.format.toUpperCase() == 'MP4' && !s.vipLocked) return s;
    }
    // Then best
    if (best != null) return best!;
    // Fallback to first stream
    if (streams.isNotEmpty) return streams.first;
    throw Exception('No playable stream available');
  }
}

/// A caption/subtitle track.
class CaptionTrack {
  final String id;
  final String lan;
  final String lanName;
  final String url;

  CaptionTrack({
    required this.id,
    required this.lan,
    required this.lanName,
    required this.url,
  });

  factory CaptionTrack.fromJson(Map<String, dynamic> json) {
    return CaptionTrack(
      id: json['id']?.toString() ?? '',
      lan: json['lan'] ?? '',
      lanName: json['lanName'] ?? '',
      url: json['url'] ?? '',
    );
  }
}

/// Homepage section.
class HomeSection {
  final String opId;
  final String title;
  final String type;
  final String? activeTabId;
  final List<ContentItem> subjects;
  final List<HomeTab> tabs;

  HomeSection({
    required this.opId,
    required this.title,
    required this.type,
    this.activeTabId,
    this.subjects = const [],
    this.tabs = const [],
  });

  factory HomeSection.fromJson(Map<String, dynamic> json) {
    return HomeSection(
      opId: json['opId']?.toString() ?? '',
      title: json['title'] ?? '',
      type: json['type'] ?? '',
      activeTabId: json['activeTabId']?.toString(),
      subjects: (json['subjects'] as List<dynamic>?)
          ?.map((e) => ContentItem.fromJson(e))
          .toList() ?? [],
      tabs: (json['tabs'] as List<dynamic>?)
          ?.map((e) => HomeTab.fromJson(e))
          .toList() ?? [],
    );
  }
}

/// A tab within a section.
class HomeTab {
  final String tabId;
  final String title;

  HomeTab({required this.tabId, required this.title});

  factory HomeTab.fromJson(Map<String, dynamic> json) {
    return HomeTab(
      tabId: json['tabId']?.toString() ?? '',
      title: json['title'] ?? '',
    );
  }
}

/// Search result.
class SearchResult {
  final String query;
  final List<ContentItem> results;
  final List<ContentItem> exactResults;
  final List<String> suggestions;
  final int totalCount;
  final bool hasMore;

  SearchResult({
    required this.query,
    required this.results,
    required this.exactResults,
    required this.suggestions,
    required this.totalCount,
    required this.hasMore,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      query: json['query'] ?? '',
      results: (json['results'] as List<dynamic>?)
          ?.map((e) => ContentItem.fromJson(e))
          .toList() ?? [],
      exactResults: (json['exactResults'] as List<dynamic>?)
          ?.map((e) => ContentItem.fromJson(e))
          .toList() ?? [],
      suggestions: (json['suggestions'] as List<dynamic>?)
          ?.map((e) => e['title']?.toString() ?? '')
          .toList() ?? [],
      totalCount: json['totalCount'] is int ? json['totalCount'] : int.tryParse(json['totalCount']?.toString() ?? '0') ?? 0,
      hasMore: json['hasMore'] == true,
    );
  }
}

/// A collection / ranking item.
class CollectionItem {
  final String id;
  final String rankingId;
  final String title;
  final String? poster;
  final String? backdrop;
  final String? detailPath;

  CollectionItem({
    required this.id,
    required this.rankingId,
    required this.title,
    this.poster,
    this.backdrop,
    this.detailPath,
  });

  factory CollectionItem.fromJson(Map<String, dynamic> json) {
    return CollectionItem(
      id: json['id']?.toString() ?? '',
      rankingId: json['rankingId']?.toString() ?? '',
      title: json['title'] ?? '',
      poster: json['poster'],
      backdrop: json['backdrop'],
      detailPath: json['detailPath'],
    );
  }

  String get posterUrl => poster != null ? Uri.parse(poster!).toString() : '';
}
