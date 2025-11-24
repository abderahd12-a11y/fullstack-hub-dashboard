import 'dart:convert';

import 'package:http/http.dart' as http;

/// Simple wrapper around a few GitHub REST endpoints.
class GitHubService {
  GitHubService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://api.github.com';
  final http.Client _client;

  Future<List<GitHubRepo>> fetchTrendingRepositories({
    String language = 'flutter',
    int limit = 10,
  }) async {
    final encodedLanguage = Uri.encodeComponent(language);
    final uri = Uri.parse(
      '$_baseUrl/search/repositories?q=language:$encodedLanguage&sort=stars&order=desc&per_page=$limit',
    );
    final response = await _client.get(uri);
    _ensureSuccess(response);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = body['items'] as List<dynamic>? ?? [];
    return items.map((raw) => GitHubRepo.fromJson(raw)).toList();
  }

  Future<List<GitHubRepo>> searchRepositories(String query, {int limit = 5}) async {
    final encodedQuery = Uri.encodeComponent(query);
    final uri = Uri.parse(
      '$_baseUrl/search/repositories?q=$encodedQuery&sort=stars&order=desc&per_page=$limit',
    );
    final response = await _client.get(uri);
    _ensureSuccess(response);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = body['items'] as List<dynamic>? ?? [];
    return items.map((raw) => GitHubRepo.fromJson(raw)).toList();
  }

  Future<GitHubUser> fetchUser(String username) async {
    final encodedUsername = Uri.encodeComponent(username);
    final uri = Uri.parse('$_baseUrl/users/$encodedUsername');
    final response = await _client.get(uri);
    _ensureSuccess(response);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return GitHubUser.fromJson(body);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    final message = response.body.isEmpty ? 'GitHub error' : response.body;
    throw GitHubException('GitHub request failed (${response.statusCode}): $message');
  }
}

class GitHubRepo {
  GitHubRepo({
    required this.name,
    required this.description,
    required this.stars,
    required this.language,
    required this.htmlUrl,
    required this.owner,
  });

  final String name;
  final String description;
  final int stars;
  final String language;
  final String htmlUrl;
  final String owner;

  factory GitHubRepo.fromJson(Map<String, dynamic> json) {
    return GitHubRepo(
      name: json['name'] as String? ?? 'Unknown',
      description: json['description'] as String? ?? 'No description provided.',
      stars: json['stargazers_count'] as int? ?? 0,
      language: json['language'] as String? ?? 'N/A',
      htmlUrl: json['html_url'] as String? ?? '',
      owner: (json['owner'] as Map<String, dynamic>?)?['login'] as String? ?? 'unknown',
    );
  }
}

class GitHubUser {
  GitHubUser({
    required this.username,
    required this.displayName,
    required this.bio,
    required this.avatarUrl,
    required this.followers,
    required this.following,
    required this.publicRepos,
    required this.location,
    required this.htmlUrl,
  });

  final String username;
  final String displayName;
  final String bio;
  final String avatarUrl;
  final int followers;
  final int following;
  final int publicRepos;
  final String location;
  final String htmlUrl;

  factory GitHubUser.fromJson(Map<String, dynamic> json) {
    return GitHubUser(
      username: json['login'] as String? ?? 'unknown',
      displayName: json['name'] as String? ?? '',
      bio: json['bio'] as String? ?? 'No bio yet.',
      avatarUrl: json['avatar_url'] as String? ??
          'https://avatars.githubusercontent.com/u/9919?s=200&v=4',
      followers: json['followers'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      publicRepos: json['public_repos'] as int? ?? 0,
      location: json['location'] as String? ?? 'Somewhere on Earth',
      htmlUrl: json['html_url'] as String? ?? '',
    );
  }
}

class GitHubException implements Exception {
  GitHubException(this.message);
  final String message;

  @override
  String toString() => 'GitHubException: $message';
}

