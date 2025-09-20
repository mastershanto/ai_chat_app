import 'package:flutter/material.dart';

class EmptyChatState extends StatelessWidget {
  const EmptyChatState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_outlined,
              size: 100,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome to AI Chat',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Start a conversation by typing a message below or create a new chat from the menu.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                _SuggestionChip(
                  icon: Icons.lightbulb_outline,
                  text: 'Get Ideas',
                  onTap: () => _sendSuggestedMessage(context,
                      'Give me some creative ideas for a weekend project'),
                ),
                _SuggestionChip(
                  icon: Icons.help_outline,
                  text: 'Ask Question',
                  onTap: () => _sendSuggestedMessage(
                      context, 'How can you help me today?'),
                ),
                _SuggestionChip(
                  icon: Icons.code,
                  text: 'Code Help',
                  onTap: () => _sendSuggestedMessage(
                      context, 'Can you help me with a coding problem?'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _sendSuggestedMessage(BuildContext context, String message) {
    // This would typically be handled by the parent widget
    // For now, we'll just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Suggested: $message'),
        action: SnackBarAction(
          label: 'Send',
          onPressed: () {
            // TODO: Implement sending suggested message
          },
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
