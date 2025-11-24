import 'package:flutter/material.dart';

import '../services/github_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key, required this.service});

  final GitHubService service;

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _messages = <_ChatMessage>[
    _ChatMessage(
      text: 'Salut 👋\nDemande-moi des tendances GitHub, un profil ou des idées de dépôts.',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ];
  final _controller = TextEditingController();
  bool _isThinking = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isThinking) return;

    setState(() {
      _controller.clear();
      _messages.add(_ChatMessage(text: text, isUser: true, timestamp: DateTime.now()));
      _isThinking = true;
    });

    try {
      final reply = await _buildResponse(text);
      setState(() {
        _messages.add(_ChatMessage(text: reply, isUser: false, timestamp: DateTime.now()));
      });
    } catch (err) {
      setState(() {
        _messages.add(
          _ChatMessage(
            text: 'Oups, je n’ai pas réussi à contacter GitHub.\nErreur: $err',
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
    } finally {
      setState(() {
        _isThinking = false;
      });
    }
  }

  Future<String> _buildResponse(String input) async {
    final normalized = input.toLowerCase();

    if (normalized.contains('trending') || normalized.contains('tendance')) {
      final language = _extractLanguage(input);
      final repos = await widget.service.fetchTrendingRepositories(language: language, limit: 3);
      final buffer = StringBuffer('Top dépôts $language 🔥\n');
      for (final repo in repos) {
        buffer.writeln('- ${repo.name} (${repo.stars}⭐) par ${repo.owner}');
      }
      return buffer.toString();
    }

    if (normalized.contains('profile') || normalized.contains('profil') || normalized.startsWith('user')) {
      final username = _extractUsername(input);
      final user = await widget.service.fetchUser(username);
      return '${user.displayName.isEmpty ? user.username : user.displayName} '
          '(@${user.username}) possède ${user.publicRepos} dépôts publics, '
          '${user.followers} followers et vit à ${user.location}.';
    }

    final repos = await widget.service.searchRepositories(input, limit: 3);
    if (repos.isEmpty) {
      return 'Je n’ai rien trouvé, essaie une autre requête.';
    }
    final buffer = StringBuffer('Voici ce que j’ai trouvé:\n');
    for (final repo in repos) {
      buffer.writeln('- ${repo.name} (${repo.stars}⭐) • ${repo.description}');
    }
    return buffer.toString();
  }

  String _extractLanguage(String input) {
    final words = input.split(RegExp(r'\s+'));
    if (words.length < 2) return 'flutter';
    return words.last;
  }

  String _extractUsername(String input) {
    final cleaned = input.replaceAll('@', '').split(RegExp(r'\s+')).last;
    if (cleaned.isEmpty) return 'flutter';
    return cleaned;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final message = _messages[index];
              return Align(
                alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                  child: Card(
                    color: message.isUser
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        message.text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: message.isUser
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_isThinking)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: CircularProgressIndicator(),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _handleSend(),
                  decoration: const InputDecoration(
                    hintText: 'Demande-moi des infos GitHub…',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _handleSend,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatMessage {
  _ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  final String text;
  final bool isUser;
  final DateTime timestamp;
}

