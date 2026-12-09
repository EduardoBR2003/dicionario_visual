import 'package:flutter/material.dart';

import '../../models/meaning.dart';

/// Exibe um significado (classe gramatical + definições numeradas).
class MeaningTile extends StatelessWidget {
  final Meaning meaning;

  const MeaningTile({super.key, required this.meaning});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Chip(
            label: Text(meaning.partOfSpeech),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < meaning.definitions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text('${i + 1}.', style: theme.textTheme.bodyMedium),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meaning.definitions[i].definition,
                          style: theme.textTheme.bodyMedium,
                        ),
                        if (meaning.definitions[i].example != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '"${meaning.definitions[i].example}"',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
