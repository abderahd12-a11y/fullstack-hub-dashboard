import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/github_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.service});

  final GitHubService service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _ownerUsername = 'Abderrahmane456u';
  static const _ownerName = 'HOUDOUD Abderrahmane';
  static const _ownerTitle = 'Développeur Full Stack (MERN & Flutter)';
  static const _ownerBio =
      'Jeune diplômé curieux avec ~10 mois d’expérience en développement web/mobile sécurisé (JWT, APIs).';
  static const _ownerGitHub = 'https://github.com/Abderrahmane456u';
  static const _focusAreas = ['Flutter', 'MERN', 'DevOps', 'API sécurisée', 'Cloud', 'Mobile'];

  final _topicController = TextEditingController(text: 'flutter');
  late Future<List<GitHubRepo>> _reposFuture;
  late Future<GitHubUser> _ownerFuture;

  @override
  void initState() {
    super.initState();
    _reposFuture = widget.service.fetchTrendingRepositories();
    _ownerFuture = widget.service.fetchUser(_ownerUsername);
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _reposFuture = widget.service.fetchTrendingRepositories(
        language: _topicController.text.trim().isEmpty ? 'flutter' : _topicController.text.trim(),
      );
    });
    await _reposFuture;
  }

  Future<void> _copyOwnerProfile() async {
    await Clipboard.setData(const ClipboardData(text: _ownerGitHub));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lien GitHub copié dans le presse-papiers.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          FutureBuilder<GitHubUser>(
            future: _ownerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const _HeroPlaceholder();
              }
              if (snapshot.hasError || snapshot.data == null) {
                return _OwnerHero(
                  displayName: _ownerName,
                  username: _ownerUsername,
                  title: _ownerTitle,
                  bio: _ownerBio,
                  repoCount: 0,
                  followers: 0,
                  following: 0,
                  avatarUrl: '',
                  onCopyProfile: _copyOwnerProfile,
                );
              }
              final user = snapshot.data!;
              return _OwnerHero(
                displayName: user.displayName.isEmpty ? _ownerName : user.displayName,
                username: user.username,
                title: _ownerTitle,
                bio: user.bio.isEmpty ? _ownerBio : user.bio,
                repoCount: user.publicRepos,
                followers: user.followers,
                following: user.following,
                avatarUrl: user.avatarUrl,
                onCopyProfile: _copyOwnerProfile,
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Domaines clés',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _focusAreas
                .map(
                  (tag) => FilterChip(
                    label: Text(tag),
                    selected: _topicController.text.toLowerCase() == tag.toLowerCase(),
                    onSelected: (_) {
                      _topicController.text = tag.toLowerCase();
                      _refresh();
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          Text('Explorer GitHub', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _topicController,
                  decoration: const InputDecoration(
                    labelText: 'Langage ou sujet',
                    hintText: 'Ex: flutter, dart, python',
                  ),
                  onSubmitted: (_) => _refresh(),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Mettre à jour'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FutureBuilder<List<GitHubRepo>>(
            future: _reposFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _ErrorState(
                  message: 'Erreur: ${snapshot.error}',
                  onRetry: _refresh,
                );
              }

              final repos = snapshot.data ?? [];
              if (repos.isEmpty) {
                return _ErrorState(
                  message: 'Aucun dépôt trouvé pour ce sujet.',
                  onRetry: _refresh,
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final repo in repos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RepoCard(repo: repo),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 80),
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: onRetry,
          child: const Text('Réessayer'),
        ),
      ],
    );
  }
}

class _OwnerHero extends StatelessWidget {
  const _OwnerHero({
    required this.displayName,
    required this.username,
    required this.title,
    required this.bio,
    required this.repoCount,
    required this.followers,
    required this.following,
    required this.avatarUrl,
    required this.onCopyProfile,
  });

  final String displayName;
  final String username;
  final String title;
  final String bio;
  final int repoCount;
  final int followers;
  final int following;
  final String avatarUrl;
  final VoidCallback onCopyProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.secondaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 38,
                backgroundImage: avatarUrl.startsWith('http') ? NetworkImage(avatarUrl) : null,
                child: avatarUrl.startsWith('http')
                    ? null
                    : Text(
                        displayName.isNotEmpty ? displayName[0] : '?',
                        style: theme.textTheme.headlineMedium,
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: theme.textTheme.titleLarge),
                    Text('@$username', style: theme.textTheme.bodyMedium),
                    Text(title, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: onCopyProfile,
                icon: const Icon(Icons.copy),
                tooltip: 'Copier le lien GitHub',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(bio, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StatPill(label: 'Followers', value: followers),
              _StatPill(label: 'Following', value: following),
              _StatPill(label: 'Repos', value: repoCount),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(28),
      ),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value.toString(),
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _RepoCard extends StatelessWidget {
  const _RepoCard({required this.repo});

  final GitHubRepo repo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    repo.owner.isNotEmpty ? repo.owner[0].toUpperCase() : '?',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(repo.name, style: theme.textTheme.titleMedium),
                      Text(repo.owner, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 18),
                    const SizedBox(width: 4),
                    Text(repo.stars.toString()),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              repo.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.code, size: 18),
                  label: Text(repo.language),
                ),
                Chip(
                  avatar: const Icon(Icons.trending_up, size: 18),
                  label: Text('${repo.stars} stars'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

