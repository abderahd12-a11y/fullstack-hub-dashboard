import 'package:flutter/material.dart';

import '../services/github_service.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key, required this.service});

  final GitHubService service;

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _usernameController = TextEditingController(text: 'Abderrahmane456u');
  GitHubUser? _user;
  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      setState(() {
        _user = null;
        _error = 'Choisis un nom d’utilisateur GitHub.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await widget.service.fetchUser(username);
      setState(() {
        _user = user;
      });
    } catch (_) {
      setState(() {
        _error = 'Impossible de trouver $username';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _usernameController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _fetchProfile(),
                decoration: const InputDecoration(
                  labelText: 'Nom d’utilisateur',
                  helperText: 'Tape le pseudo GitHub que tu veux explorer',
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: _isLoading ? null : _fetchProfile,
              icon: const Icon(Icons.search),
              label: const Text('Chercher'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_isLoading)
          const Center(child: CircularProgressIndicator())
        else if (_error != null)
          Center(
            child: Text(
              _error!,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.error,
              ),
              textAlign: TextAlign.center,
            ),
          )
        else if (_user != null)
          _ContactDetails(user: _user!)
        else
          const Center(child: Text('Aucun profil à afficher.')),
      ],
    );
  }
}

class _ContactDetails extends StatelessWidget {
  const _ContactDetails({required this.user});

  final GitHubUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasRemoteAvatar = user.avatarUrl.startsWith('http');
    final initialsSource = user.displayName.trim().isNotEmpty ? user.displayName.trim() : user.username.trim();
    final fallbackInitial = initialsSource.isNotEmpty ? initialsSource[0].toUpperCase() : '?';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundImage: hasRemoteAvatar ? NetworkImage(user.avatarUrl) : null,
              child: hasRemoteAvatar
                  ? null
                  : Text(
                      fallbackInitial,
                      style: theme.textTheme.headlineMedium,
                    ),
            ),
            const SizedBox(height: 12),
            Text(
              user.displayName.isEmpty ? user.username : user.displayName,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text('@${user.username}', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              user.bio,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _StatChip(icon: Icons.people, label: 'Followers', value: user.followers),
                _StatChip(icon: Icons.person_add, label: 'Following', value: user.following),
                _StatChip(icon: Icons.book, label: 'Repos', value: user.publicRepos),
              ],
            ),
            const Divider(height: 32),
            ListTile(
              leading: const Icon(Icons.place),
              title: Text(user.location),
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: Text(user.htmlUrl.isEmpty ? 'Lien indisponible' : user.htmlUrl),
              subtitle: const Text('Copie/colle le lien dans un navigateur'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text('$value $label'),
    );
  }
}

