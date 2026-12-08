import 'package:flutter/material.dart';

import '../l10n/kolo_localizations.dart';
import '../tokens.dart';
import 'mark.dart';

/// Nothing to show yet: say what will appear here and, with [action], how.
class KoloEmptyState extends StatelessWidget {
  const KoloEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) =>
      _State(KoloMark(icon), title, message, action);
}

class KoloErrorState extends StatelessWidget {
  const KoloErrorState({super.key, required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = KoloLocalizations.of(context);
    return _State(
      KoloMark(
        Icons.error_outline_rounded,
        color: cs.onErrorContainer,
        background: cs.errorContainer,
      ),
      t.errorTitle,
      message,
      FilledButton.tonal(
        onPressed: onRetry,
        child: Text(t.retry, textAlign: TextAlign.center),
      ),
    );
  }
}

class _State extends StatelessWidget {
  const _State(this.mark, this.title, this.message, this.action);

  final Widget mark;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(KoloSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: mark),
            const SizedBox(height: KoloSpace.lg),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: KoloSpace.sm),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: KoloSpace.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
