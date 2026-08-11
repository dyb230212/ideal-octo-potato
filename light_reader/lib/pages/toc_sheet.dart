import 'package:flutter/material.dart';

import '../models/models.dart';

class TocSheet extends StatelessWidget {
  final String title;
  final List<BookChapter> chapters;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const TocSheet({
    super.key,
    required this.title,
    required this.chapters,
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: chapters.length,
                itemBuilder: (context, index) {
                  final active = index == currentIndex;
                  final scheme = Theme.of(context).colorScheme;
                  return ListTile(
                    dense: true,
                    selected: active,
                    selectedTileColor:
                        scheme.primaryContainer.withValues(alpha: 0.4),
                    leading: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        color: active
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    title: Text(
                      chapters[index].title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? scheme.primary : null,
                        fontWeight:
                            active ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    onTap: () => onSelect(index),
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
