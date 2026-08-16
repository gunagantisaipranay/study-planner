import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/study_tree_provider.dart';
import '../widgets/study_tree_node_tile.dart';

class StudyTreeScreen extends ConsumerWidget {
  const StudyTreeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treeAsync = ref.watch(studyTreeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Study Planner')),
      body: treeAsync.when(
        data: (roots) {
          if (roots.isEmpty) {
            return const Center(
              child: Text(
                'No study items yet.',
                key: ValueKey('study-tree-empty-state'),
              ),
            );
          }

          return ListView.builder(
            key: const ValueKey('study-tree-list'),
            itemCount: roots.length,
            itemBuilder: (context, index) {
              final root = roots[index];
              return StudyTreeNodeTile(
                key: ValueKey('study-tree-node-${root.item.id}'),
                node: root,
                depth: 0,
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            key: ValueKey('study-tree-loading-state'),
          ),
        ),
        error: (error, stackTrace) => const Center(
          child: Text(
            'Unable to load study items.',
            key: ValueKey('study-tree-error-state'),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
