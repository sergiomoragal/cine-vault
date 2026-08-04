import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';

/// Vista de error con botón de reintentar.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    this.message,
    this.detail,
    this.onRetry,
    this.compact = false,
  });

  final String? message;
  final String? detail;
  final VoidCallback? onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = Column(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.cloud_off_rounded,
          size: compact ? 36 : 64,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 12),
        Text(
          message ?? l10n.genericError,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        if (detail != null && detail!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            detail!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.retry),
          ),
        ],
      ],
    );

    return compact
        ? content
        : SizedBox(
            width: double.infinity,
            child: content,
          );
  }
}
