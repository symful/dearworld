/// Workspace selector screen for DWCP Editor
///
/// Allows creating, loading, and managing workspaces
library;

import 'package:flutter/material.dart';
import '../services/workspace_service.dart';
import '../theme/app_colors.dart';
import '../widgets/styled_alert_dialog.dart';
import 'editor_screen.dart';

class WorkspaceSelectorScreen extends StatefulWidget {
  const WorkspaceSelectorScreen({super.key});

  @override
  State<WorkspaceSelectorScreen> createState() =>
      _WorkspaceSelectorScreenState();
}

class _WorkspaceSelectorScreenState extends State<WorkspaceSelectorScreen> {
  final WorkspaceService _workspaceService = WorkspaceService();
  List<WorkspaceMetadata> _workspaces = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWorkspaces();
  }

  Future<void> _loadWorkspaces() async {
    setState(() {
      _loading = true;
    });

    try {
      final workspaces = await _workspaceService.getAllWorkspaces();
      setState(() {
        _workspaces = workspaces;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading workspaces: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
        title: Row(
          children: [
            Icon(Icons.workspaces, size: 28, color: AppColors.iconAccent),
            const SizedBox(width: 12),
            const Text(
              'DWCP Workspaces',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      backgroundColor: AppColors.background,
      body: _loading ? _buildLoading() : _buildContent(),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.lg,
        ),
        child: FloatingActionButton.extended(
          onPressed: _createNewWorkspace,
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.textOnPrimary,
          elevation: 0,
          icon: const Icon(Icons.add, size: 24),
          label: const Text(
            'New Workspace',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading workspaces...'),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_workspaces.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        // Header with stats
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: AppShadows.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.folder,
                  label: 'Workspaces',
                  value: _workspaces.length.toString(),
                  color: AppColors.info,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.access_time,
                  label: 'Last Modified',
                  value: _workspaces.isEmpty
                      ? 'Never'
                      : _formatDate(_workspaces.first.modifiedAt),
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),

        // Workspace list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _workspaces.length,
            itemBuilder: (context, index) {
              return _buildWorkspaceCard(_workspaces[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.workspaces_outline,
            size: 120,
            color: AppColors.iconTertiary,
          ),
          const SizedBox(height: 24),
          Text(
            'No workspaces yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Create your first workspace to get started',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _createNewWorkspace,
            icon: const Icon(Icons.add),
            label: const Text('Create Workspace'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lg,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.md,
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspaceCard(WorkspaceMetadata workspace) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lg,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: () => _openWorkspace(workspace),
        borderRadius: AppRadius.lg,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.surface, AppColors.surfaceHover],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: AppRadius.lg,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: AppRadius.md,
                    boxShadow: AppShadows.sm,
                  ),
                  child: Icon(
                    Icons.terminal,
                    size: 32,
                    color: AppColors.textOnPrimary,
                  ),
                ),

                const SizedBox(width: 16),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workspace.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (workspace.description.isNotEmpty)
                        Text(
                          workspace.description,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.account_tree,
                            size: 16,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${workspace.statementCount} nodes',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: AppColors.iconSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(workspace.modifiedAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Actions
                PopupMenuButton<String>(
                  onSelected: (action) =>
                      _handleWorkspaceAction(action, workspace),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'open',
                      child: Row(
                        children: [
                          Icon(
                            Icons.open_in_new,
                            size: 22,
                            color: AppColors.iconPrimary,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Open',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'duplicate',
                      child: Row(
                        children: [
                          Icon(
                            Icons.content_copy,
                            size: 22,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Duplicate',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'rename',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit,
                            size: 22,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Rename',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 22, color: AppColors.error),
                          const SizedBox(width: 12),
                          Text(
                            'Delete',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _createNewWorkspace() async {
    final controller = TextEditingController(
      text: 'Workspace ${DateTime.now().toString().substring(0, 10)}',
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'New Workspace',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StyledDialogTextField(
              controller: controller,
              labelText: 'Workspace Name',
              autofocus: true,
            ),
          ],
        ),
        actions: [
          StyledAlertDialog.cancelButton(
            onPressed: () => Navigator.pop(context, false),
          ),
          StyledAlertDialog.confirmButton(
            text: 'Create',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        final workspace = await _workspaceService.createNewWorkspace(
          name: controller.text,
        );
        _loadWorkspaces();

        // Open the new workspace
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditorScreen(workspace: workspace),
            ),
          ).then((_) => _loadWorkspaces());
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error creating workspace: $e'),
              backgroundColor: Colors.red[700],
            ),
          );
        }
      }
    }
  }

  Future<void> _openWorkspace(WorkspaceMetadata metadata) async {
    try {
      final workspace = await _workspaceService.loadWorkspace(metadata.id);
      if (workspace == null) {
        throw Exception('Workspace not found');
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditorScreen(workspace: workspace),
          ),
        ).then((_) => _loadWorkspaces());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening workspace: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    }
  }

  void _handleWorkspaceAction(String action, WorkspaceMetadata workspace) {
    switch (action) {
      case 'open':
        _openWorkspace(workspace);
        break;
      case 'duplicate':
        _duplicateWorkspace(workspace);
        break;
      case 'rename':
        _renameWorkspace(workspace);
        break;
      case 'delete':
        _deleteWorkspace(workspace);
        break;
    }
  }

  Future<void> _duplicateWorkspace(WorkspaceMetadata metadata) async {
    try {
      final original = await _workspaceService.loadWorkspace(metadata.id);
      if (original == null) return;

      await _workspaceService.duplicateWorkspace(original);
      _loadWorkspaces();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Workspace duplicated successfully'),
            backgroundColor: Colors.green[700],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error duplicating workspace: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    }
  }

  Future<void> _renameWorkspace(WorkspaceMetadata metadata) async {
    final controller = TextEditingController(text: metadata.name);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'Rename Workspace',
        content: StyledDialogTextField(
          controller: controller,
          labelText: 'New Name',
          autofocus: true,
        ),
        actions: [
          StyledAlertDialog.cancelButton(
            onPressed: () => Navigator.pop(context, false),
          ),
          StyledAlertDialog.confirmButton(
            text: 'Rename',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        final workspace = await _workspaceService.loadWorkspace(metadata.id);
        if (workspace != null) {
          workspace.name = controller.text;
          await _workspaceService.saveWorkspace(workspace);
          _loadWorkspaces();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Workspace renamed successfully'),
                backgroundColor: Colors.green[700],
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error renaming workspace: $e'),
              backgroundColor: Colors.red[700],
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteWorkspace(WorkspaceMetadata metadata) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'Delete Workspace',
        content: Text(
          'Are you sure you want to delete "${metadata.name}"? This cannot be undone.',
        ),
        actions: [
          StyledAlertDialog.cancelButton(
            onPressed: () => Navigator.pop(context, false),
          ),
          StyledAlertDialog.deleteButton(
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        await _workspaceService.deleteWorkspace(metadata.id);
        _loadWorkspaces();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Workspace deleted successfully'),
              backgroundColor: Colors.green[700],
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting workspace: $e'),
              backgroundColor: Colors.red[700],
            ),
          );
        }
      }
    }
  }
}
