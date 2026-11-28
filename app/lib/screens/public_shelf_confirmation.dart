import 'package:flutter/material.dart';

/// Asks before a shelf becomes Public, so nobody shares with strangers by
/// accident. Returns true only when the reader explicitly confirms.
Future<bool> confirmPublicShelf(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Make this shelf public?'),
      content: const Text(
        'Anyone who uses Readuo will be able to see this shelf and its books, '
        'including people who are not your friends. You can change this '
        'back at any time.',
      ),
      actions: [
        TextButton(
          key: const Key('keep-shelf-not-public-button'),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton(
          key: const Key('confirm-public-shelf-button'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Make public'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
