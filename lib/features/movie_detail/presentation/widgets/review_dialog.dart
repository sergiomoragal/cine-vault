import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../bloc/movie_detail_bloc.dart';

/// Muestra el diálogo para escribir una reseña.
Future<void> showReviewDialog(
  BuildContext context, {
  required int movieId,
  required MovieDetailBloc bloc,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: _ReviewSheet(movieId: movieId, bloc: bloc),
    ),
  );
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.movieId, required this.bloc});

  final int movieId;
  final MovieDetailBloc bloc;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.fillReviewFields),
        ),
      );
      return;
    }
    widget.bloc.add(
      ReviewSubmitted(content: _contentController.text.trim()),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.writeReview,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              autofocus: true,
              maxLines: 5,
              maxLength: 600,
              decoration: InputDecoration(
                labelText: l10n.reviewContent,
                alignLabelWithHint: true,
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: Text(l10n.postReview),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
