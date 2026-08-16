import 'package:flutter/material.dart';

import '../providers/study_tree_provider.dart';

class StudyTreeNodeTile extends StatelessWidget {
  const StudyTreeNodeTile({
    required this.node,
    required this.depth,
    super.key,
  });

  final StudyTreeNode node;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final indentation = 12.0 + (depth * 16.0);
    final hasChildren = node.children.isNotEmpty;

    final titleTextStyle = node.item.isCompleted
        ? const TextStyle(decoration: TextDecoration.lineThrough)
        : null;

    final title = Text(
      node.item.title,
      key: ValueKey('study-tree-title-${node.item.id}'),
      style: titleTextStyle,
    );

    final completionIndicator = Checkbox(
      key: ValueKey('study-tree-checkbox-${node.item.id}'),
      value: node.item.isCompleted,
      onChanged: null,
    );

    if (!hasChildren) {
      return ListTile(
        key: ValueKey('study-tree-leaf-${node.item.id}'),
        contentPadding: EdgeInsets.only(left: indentation, right: 12),
        dense: true,
        leading: completionIndicator,
        title: title,
      );
    }

    return ExpansionTile(
      key: ValueKey('study-tree-expander-${node.item.id}'),
      tilePadding: EdgeInsets.only(left: indentation, right: 12),
      leading: completionIndicator,
      title: title,
      children: [
        for (final child in node.children)
          StudyTreeNodeTile(
            key: ValueKey('study-tree-node-${child.item.id}'),
            node: child,
            depth: depth + 1,
          ),
      ],
    );
  }
}
