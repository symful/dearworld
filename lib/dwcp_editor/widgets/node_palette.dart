/// Node palette widget for DWCP Editor
///
/// Shows available node types that can be added to the program
library;

import 'package:flutter/material.dart';
import '../models/node_types.dart';
import '../theme/app_colors.dart';

class NodePalette extends StatefulWidget {
  final Function(NodeType) onNodeSelected;

  const NodePalette({super.key, required this.onNodeSelected});

  @override
  State<NodePalette> createState() => _NodePaletteState();
}

class _NodePaletteState extends State<NodePalette> {
  NodeCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
              boxShadow: AppShadows.sm,
            ),
            child: Row(
              children: [
                Icon(Icons.widgets, color: AppColors.iconAccent, size: 24),
                const SizedBox(width: 12),
                const Text(
                  'Node Palette',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Category filter
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<NodeCategory?>(
              initialValue: _selectedCategory,
              style: const TextStyle(color: Colors.black, fontSize: 14),
              dropdownColor: Colors.white,
              decoration: InputDecoration(
                labelText: 'Filter by Category',
                labelStyle: TextStyle(color: AppColors.primary),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.md,
                  borderSide: BorderSide(color: AppColors.border, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.md,
                  borderSide: BorderSide(color: AppColors.border, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.md,
                  borderSide: BorderSide(
                    color: AppColors.borderFocus,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              items: [
                const DropdownMenuItem<NodeCategory?>(
                  value: null,
                  child: Text(
                    'All Categories',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                ...NodeFactory.getAllCategories().map((category) {
                  return DropdownMenuItem<NodeCategory?>(
                    value: category,
                    child: Text(
                      category.displayName,
                      style: const TextStyle(color: Colors.black),
                    ),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
          ),

          // Node list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: _buildNodeItems(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildNodeItems() {
    final allNodes = NodeFactory.getStatementTypes();
    final filteredNodes = _selectedCategory == null
        ? allNodes
        : allNodes.where((node) => node.category == _selectedCategory).toList();

    if (filteredNodes.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No nodes in this category',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ];
    }

    // Group by category
    final groupedNodes = <NodeCategory, List<NodeType>>{};
    for (final node in filteredNodes) {
      groupedNodes.putIfAbsent(node.category, () => []).add(node);
    }

    final widgets = <Widget>[];
    for (final entry in groupedNodes.entries) {
      // Category header (only if not filtering)
      if (_selectedCategory == null) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
            child: Text(
              entry.key.displayName,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ),
        );
      }

      // Node items
      for (final nodeType in entry.value) {
        widgets.add(_buildNodeItem(nodeType));
      }
    }

    return widgets;
  }

  Widget _buildNodeItem(NodeType nodeType) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.md,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: () => widget.onNodeSelected(nodeType),
        borderRadius: AppRadius.md,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.surface, AppColors.surfaceHover],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: AppRadius.md,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // Icon
                Text(
                  nodeType.icon,
                  style: const TextStyle(
                    fontSize: 20,
                    color: AppColors.iconPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                // Name
                Expanded(
                  child: Text(
                    nodeType.displayName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                // Add icon
                Icon(Icons.add_circle, size: 20, color: AppColors.success),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick action buttons for common operations
class QuickActions extends StatelessWidget {
  final VoidCallback? onNewWorkspace;
  final VoidCallback? onSave;
  final VoidCallback? onGenerateCode;

  const QuickActions({
    super.key,
    this.onNewWorkspace,
    this.onSave,
    this.onGenerateCode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.iconPrimary,
            ),
          ),
          const SizedBox(height: 8),
          _buildActionButton(
            icon: Icons.add,
            label: 'New',
            color: AppColors.success,
            onPressed: onNewWorkspace,
          ),
          const SizedBox(height: 6),
          _buildActionButton(
            icon: Icons.save,
            label: 'Save',
            color: AppColors.secondary,
            onPressed: onSave,
          ),
          const SizedBox(height: 6),
          _buildActionButton(
            icon: Icons.code,
            label: 'Generate Code',
            color: AppColors.warning,
            onPressed: onGenerateCode,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.textOnPrimary,
        padding: const EdgeInsets.symmetric(vertical: 10),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.sm),
      ),
    );
  }
}
