import 'package:flutter/material.dart';

import 'screens/chatbot_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/home_screen.dart';
import 'screens/weather_screen.dart';
import 'services/github_service.dart';
import 'services/weather_service.dart';

void main() {
  runApp(GithubChatApp());
}

class GithubChatApp extends StatelessWidget {
  GithubChatApp({
    super.key,
    GitHubService? gitHubService,
    WeatherService? weatherService,
  })  : _gitHubService = gitHubService ?? GitHubService(),
        _weatherService = weatherService ?? WeatherService();

  final GitHubService _gitHubService;
  final WeatherService _weatherService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GitHub Companion',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: RootNavigation(
        gitHubService: _gitHubService,
        weatherService: _weatherService,
      ),
    );
  }
}

class RootNavigation extends StatefulWidget {
  const RootNavigation({
    super.key,
    required this.gitHubService,
    required this.weatherService,
  });

  final GitHubService gitHubService;
  final WeatherService weatherService;

  @override
  State<RootNavigation> createState() => _RootNavigationState();
}

class _RootNavigationState extends State<RootNavigation> {
  int _index = 0;
  late final List<_SectionConfig> _sections;

  @override
  void initState() {
    super.initState();
    _sections = [
      _SectionConfig(
        title: 'Home',
        icon: Icons.home_outlined,
        child: HomeScreen(service: widget.gitHubService),
      ),
      _SectionConfig(
        title: 'Contacts',
        icon: Icons.people_outline,
        child: ContactsScreen(service: widget.gitHubService),
      ),
      _SectionConfig(
        title: 'ChatBot',
        icon: Icons.smart_toy_outlined,
        child: ChatbotScreen(service: widget.gitHubService),
      ),
      _SectionConfig(
        title: 'Météo',
        icon: Icons.cloud_outlined,
        child: WeatherScreen(service: widget.weatherService),
      ),
    ];
  }

  void _selectSection(int newIndex) {
    setState(() {
      _index = newIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentSection = _sections[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text(currentSection.title),
      ),
      drawer: _SideDrawer(
        sections: _sections,
        currentIndex: _index,
        onSelected: (value) {
          Navigator.of(context).pop();
          _selectSection(value);
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: IndexedStack(
                index: _index,
                children: _sections.map((section) => section.child).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SideDrawer extends StatelessWidget {
  const _SideDrawer({
    required this.sections,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<_SectionConfig> sections;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  'HD',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'HOUDOUD Abderrahmane',
                style: theme.textTheme.titleMedium,
              ),
            ),
            Center(
              child: Text(
                'github.com/Abderrahmane456u',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: sections.length,
                itemBuilder: (context, index) {
                  final section = sections[index];
                  final selected = index == currentIndex;
                  return ListTile(
                    leading: Icon(section.icon, color: selected ? theme.colorScheme.primary : null),
                    title: Text(section.title),
                    selected: selected,
                    onTap: () => onSelected(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionConfig {
  const _SectionConfig({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;
}
