/// Main editor screen for DWCP Editor
///
/// Assembles all components into a complete visual editor
library;

import 'package:flutter/material.dart';
import 'package:multi_split_view/multi_split_view.dart';
import '../../dwcp/dwcp.dart';
import '../models/workspace.dart';
import '../models/node_types.dart';
import '../services/workspace_service.dart';
import '../theme/app_colors.dart';
import '../widgets/node_palette.dart';
import '../widgets/ast_tree_view.dart';
import '../widgets/property_editor.dart';
import '../widgets/code_preview.dart';
import '../widgets/error_panel.dart';
import '../widgets/styled_alert_dialog.dart';

class EditorScreen extends StatefulWidget {
  final Workspace workspace;

  const EditorScreen({super.key, required this.workspace});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final WorkspaceService _workspaceService = WorkspaceService();
  final MultiSplitViewController _splitViewController =
      MultiSplitViewController(
        areas: [
          Area(flex: 1), // Node Palette
          Area(flex: 4), // AST Tree View
          Area(flex: 1.5), // Property Editor / Code Preview
        ],
      );
  Statement? _selectedNode;
  bool _showCodePreview = false;
  bool _showErrors = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _autoSave();
  }

  @override
  void dispose() {
    _splitViewController.dispose();
    super.dispose();
  }

  // Auto-save every 30 seconds
  void _autoSave() {
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        _saveWorkspace(showMessage: false);
        _autoSave();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: MultiSplitViewTheme(
              data: MultiSplitViewThemeData(
                dividerThickness: 8,
                dividerPainter: DividerPainters.grooved1(
                  color: AppColors.border,
                  highlightedColor: AppColors.primary,
                  thickness: 8,
                  size: 40,
                ),
              ),
              child: MultiSplitView(
                controller: _splitViewController,
                builder: (context, area) {
                  switch (area.index) {
                    case 0:
                      // Left: Node Palette
                      return NodePalette(onNodeSelected: _handleNodeSelected);
                    case 1:
                      // Center: AST Tree View (Draggable)
                      return ASTTreeView(
                        statements: widget.workspace.statements,
                        selectedNode: _selectedNode,
                        onNodeSelected: _handleNodeTapped,
                        onNodeMoved: _handleNodeMoved,
                        onNodeDeleted: _handleDeleteNode,
                      );
                    case 2:
                      // Right: Property Editor or Code Preview
                      return _showCodePreview
                          ? CodePreview(statements: widget.workspace.statements)
                          : PropertyEditor(
                              selectedNode: _selectedNode,
                              onNodeUpdated: _handleNodeUpdated,
                            );
                    default:
                      return const SizedBox.shrink();
                  }
                },
              ),
            ),
          ),

          // Bottom: Error Panel
          if (_showErrors)
            SizedBox(
              height: 200,
              child: ErrorPanel(
                statements: widget.workspace.statements,
                onErrorTap: _handleNodeTapped,
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.border,
            boxShadow: AppShadows.sm,
          ),
          height: 1,
        ),
      ),
      title: Row(
        children: [
          Icon(Icons.terminal, size: 24, color: AppColors.iconAccent),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.workspace.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${widget.workspace.statementCount} nodes',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.normal,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // Error indicator
        ErrorIndicator(
          statements: widget.workspace.statements,
          onTap: () {
            setState(() {
              _showErrors = !_showErrors;
            });
          },
        ),
        const SizedBox(width: 8),

        // Toggle errors
        IconButton(
          icon: Icon(
            _showErrors ? Icons.error : Icons.error_outline,
            color: _showErrors ? AppColors.error : AppColors.iconPrimary,
            size: 24,
          ),
          tooltip: _showErrors ? 'Hide Errors' : 'Show Errors',
          onPressed: () {
            setState(() {
              _showErrors = !_showErrors;
            });
          },
        ),

        // Toggle code preview
        IconButton(
          icon: Icon(
            _showCodePreview ? Icons.edit : Icons.code,
            color: _showCodePreview ? AppColors.iconPrimary : AppColors.success,
            size: 24,
          ),
          tooltip: _showCodePreview ? 'Show Properties' : 'Show Code',
          onPressed: () {
            setState(() {
              _showCodePreview = !_showCodePreview;
            });
          },
        ),

        // Save button
        IconButton(
          icon: _isSaving
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2,
                  ),
                )
              : Icon(Icons.save, color: AppColors.secondary, size: 24),
          tooltip: 'Save Workspace',
          onPressed: _isSaving ? null : () => _saveWorkspace(),
        ),

        // Settings
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: _handleMenuAction,
          color: AppColors.background,
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'rename',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 22, color: AppColors.secondary),
                  const SizedBox(width: 12),
                  const Text(
                    'Rename Workspace',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.clear_all, size: 22, color: AppColors.warning),
                  const SizedBox(width: 12),
                  const Text(
                    'Clear All Nodes',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'export',
              child: Row(
                children: [
                  Icon(Icons.file_download, size: 22, color: AppColors.success),
                  const SizedBox(width: 12),
                  const Text(
                    'Export Code',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'help',
              child: Row(
                children: [
                  Icon(
                    Icons.help_outline,
                    size: 22,
                    color: AppColors.iconPrimary,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Help',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(width: 8),
      ],
    );
  }

  void _handleNodeSelected(NodeType nodeType) {
    final statement = NodeFactory.createStatement(nodeType);
    setState(() {
      widget.workspace.addStatement(statement);
      _selectedNode = statement;
    });
    _saveWorkspace(showMessage: false);
  }

  void _handleNodeTapped(Statement node) {
    setState(() {
      _selectedNode = node;
    });
  }

  void _handleNodeUpdated(Statement node) {
    setState(() {
      // Force rebuild
    });
    _saveWorkspace(showMessage: false);
  }

  void _handleDeleteNode(int index) {
    final node = widget.workspace.statements[index];
    showDialog(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'Delete Node',
        content: Text(
          'Are you sure you want to delete this ${NodeDescriptor.describe(node)}?',
        ),
        actions: [
          StyledAlertDialog.cancelButton(
            onPressed: () => Navigator.pop(context),
          ),
          StyledAlertDialog.deleteButton(
            onPressed: () {
              setState(() {
                widget.workspace.removeStatementAt(index);
                if (_selectedNode == node) {
                  _selectedNode = null;
                }
              });
              Navigator.pop(context);
              _saveWorkspace(showMessage: false);
            },
          ),
        ],
      ),
    );
  }

  void _handleNodeMoved(Statement node, int newIndex) {
    setState(() {
      final oldIndex = widget.workspace.statements.indexOf(node);
      if (oldIndex != -1) {
        widget.workspace.moveStatement(oldIndex, newIndex);
      }
    });
    _saveWorkspace(showMessage: false);
  }

  Future<void> _saveWorkspace({bool showMessage = true}) async {
    setState(() {
      _isSaving = true;
    });

    try {
      await _workspaceService.saveWorkspace(widget.workspace);

      if (showMessage && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.textOnPrimary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                const Text('Workspace saved successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: AppColors.textOnPrimary, size: 20),
                const SizedBox(width: 12),
                Text('Error saving: $e'),
              ],
            ),
            backgroundColor: AppColors.error,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'rename':
        _showRenameDialog();
        break;
      case 'clear':
        _showClearDialog();
        break;
      case 'export':
        _exportCode();
        break;
      case 'help':
        _showHelp();
        break;
    }
  }

  void _showRenameDialog() {
    final controller = TextEditingController(text: widget.workspace.name);
    showDialog(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'Rename Workspace',
        content: StyledDialogTextField(
          controller: controller,
          labelText: 'Workspace Name',
          autofocus: true,
        ),
        actions: [
          StyledAlertDialog.cancelButton(
            onPressed: () => Navigator.pop(context),
          ),
          StyledAlertDialog.confirmButton(
            text: 'Rename',
            onPressed: () {
              setState(() {
                widget.workspace.name = controller.text;
              });
              Navigator.pop(context);
              _saveWorkspace();
            },
          ),
        ],
      ),
    );
  }

  void _showClearDialog() {
    showDialog(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'Clear All Nodes',
        content: const Text(
          'Are you sure you want to remove all nodes? This cannot be undone.',
        ),
        actions: [
          StyledAlertDialog.cancelButton(
            onPressed: () => Navigator.pop(context),
          ),
          StyledAlertDialog.deleteButton(
            text: 'Clear All',
            onPressed: () {
              setState(() {
                widget.workspace.statements.clear();
                _selectedNode = null;
              });
              Navigator.pop(context);
              _saveWorkspace(showMessage: false);
            },
          ),
        ],
      ),
    );
  }

  void _exportCode() {
    final code = widget.workspace.generateCppCode();
    showDialog(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'Generated C++ Code',
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              code,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Colors.black,
              ),
            ),
          ),
        ),
        actions: [
          StyledAlertDialog.cancelButton(
            text: 'Close',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => StyledAlertDialog(
        title: 'DWCP Editor Help',
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Welcome to DWCP Editor!',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 16),
              Text(
                '• Add nodes from the palette on the left',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                '• Click on nodes in the tree to select them',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                '• Edit properties in the right panel',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                '• Toggle between properties and code preview',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                '• Your workspace auto-saves every 30 seconds',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text(
                'Only text input needed:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              SizedBox(height: 8),
              Text('• Variable names', style: TextStyle(fontSize: 14)),
              SizedBox(height: 4),
              Text('• Function names', style: TextStyle(fontSize: 14)),
              SizedBox(height: 4),
              Text('• Comment text', style: TextStyle(fontSize: 14)),
            ],
          ),
        ),
        actions: [
          StyledAlertDialog.confirmButton(
            text: 'Got it!',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
