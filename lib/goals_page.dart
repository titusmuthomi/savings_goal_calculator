import 'package:flutter/material.dart';

import 'saved_goal.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({
    super.key,
    required this.goals,
    required this.onOpen,
    required this.onDelete,
  });

  final List<SavedGoal> goals;
  final void Function(SavedGoal goal) onOpen;
  final void Function(int index) onDelete;

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No saved goals yet', textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: goals.length,
      itemBuilder: (context, i) {
        final g = goals[i];
        return Card(
          key: Key('goal-$i'),
          child: InkWell(
            onTap: () => onOpen(g),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(g.subtitle),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: g.progressFraction),
                        const SizedBox(height: 4),
                        Text(g.savedLabel,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('delete-$i'),
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => onDelete(i),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
