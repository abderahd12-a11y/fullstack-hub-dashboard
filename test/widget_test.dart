// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:github_chat_app/main.dart';
import 'package:github_chat_app/services/github_service.dart';
import 'package:github_chat_app/services/weather_service.dart';

void main() {
  testWidgets('Drawer navigation switches sections', (tester) async {
    await tester.pumpWidget(
      GithubChatApp(
        gitHubService: _FakeGitHubService(),
        weatherService: _FakeWeatherService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();
    expect(find.text('Contacts'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ChatBot'));
    await tester.pumpAndSettle();
    expect(find.text('ChatBot'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Météo'));
    await tester.pumpAndSettle();
    expect(find.text('Météo'), findsOneWidget);
  });
}

class _FakeGitHubService extends GitHubService {
  _FakeGitHubService();

  @override
  Future<List<GitHubRepo>> fetchTrendingRepositories({String language = 'flutter', int limit = 10}) async {
    return [
      GitHubRepo(
        name: 'awesome_repo',
        description: 'Repo de test',
        stars: 42,
        language: language,
        htmlUrl: 'https://github.com/example/awesome_repo',
        owner: 'example',
      ),
    ];
  }

  @override
  Future<List<GitHubRepo>> searchRepositories(String query, {int limit = 5}) {
    return fetchTrendingRepositories(language: query, limit: limit);
  }

  @override
  Future<GitHubUser> fetchUser(String username) async {
    return GitHubUser(
      username: username,
      displayName: 'Tester',
      bio: 'Bio',
      avatarUrl: '',
      followers: 1,
      following: 2,
      publicRepos: 3,
      location: 'Here',
      htmlUrl: '',
    );
  }
}

class _FakeWeatherService extends WeatherService {
  _FakeWeatherService() : super();

  @override
  Future<WeatherForecast> fetchForecast(String city) async {
    return WeatherForecast(
      city: city,
      temperature: 20,
      feelsLike: 19,
      humidity: 50,
      minTemp: 15,
      maxTemp: 25,
      updatedAt: DateTime.now(),
    );
  }
}
