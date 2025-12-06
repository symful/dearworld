/// Property editor widget for DWCP Editor
///
/// Provides comprehensive UI for editing all AST node properties
library;

import 'package:flutter/material.dart';
import '../../dwcp/dwcp.dart';
import '../theme/app_colors.dart';
import 'property_editors/common_widgets.dart';
import 'property_editors/variable_editor.dart';
import 'property_editors/input_editor.dart';
import 'property_editors/output_editor.dart';
import 'property_editors/control_flow_editor.dart';
import 'property_editors/function_editor.dart';
import 'property_editors/misc_editor.dart';

class PropertyEditor extends StatefulWidget {
  final Statement? selectedNode;
  final Function(Statement)? onNodeUpdated;

  const PropertyEditor({super.key, this.selectedNode, this.onNodeUpdated});

  @override
  State<PropertyEditor> createState() => _PropertyEditorState();
}

class _PropertyEditorState extends State<PropertyEditor> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController getController(String key, String initialValue) {
    if (!_controllers.containsKey(key)) {
      _controllers[key] = TextEditingController(text: initialValue);
    } else if (_controllers[key]!.text != initialValue) {
      _controllers[key]!.text = initialValue;
    }
    return _controllers[key]!;
  }

  void updateNode() {
    if (widget.selectedNode != null) {
      widget.onNodeUpdated?.call(widget.selectedNode!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Expanded(
            child: widget.selectedNode == null
                ? _buildNoSelection()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildProperties(widget.selectedNode!),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: [
          Icon(Icons.edit, color: AppColors.iconAccent, size: 24),
          const SizedBox(width: 12),
          const Text(
            'Properties',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoSelection() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.touch_app, size: 64, color: AppColors.secondary),
          const SizedBox(height: 16),
          Text(
            'No node selected',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Select a node to edit its properties',
            style: TextStyle(fontSize: 14, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildProperties(Statement node) {
    final properties = <Widget>[];

    // Node type header
    properties.add(CommonWidgets.buildNodeHeader(node));
    properties.add(const SizedBox(height: 20));

    // Specific properties based on node type
    if (node is VariableDeclaration) {
      properties.addAll(
        VariableEditor.buildProperties(node, getController, updateNode),
      );
    } else if (node is InputStatement) {
      properties.addAll(
        InputEditor.buildProperties(context, node, updateNode, setState),
      );
    } else if (node is OutputStatement) {
      properties.addAll(
        OutputEditor.buildProperties(node, updateNode, context, setState),
      );
    } else if (node is IfStatement) {
      properties.addAll(
        ControlFlowEditor.buildIfProperties(node, updateNode, setState),
      );
    } else if (node is WhileStatement) {
      properties.addAll(
        ControlFlowEditor.buildWhileProperties(
          node,
          updateNode,
          setState,
          context,
        ),
      );
    } else if (node is ForStatement) {
      properties.addAll(
        ControlFlowEditor.buildForProperties(
          node,
          updateNode,
          setState,
          context,
        ),
      );
    } else if (node is ForEachStatement) {
      properties.addAll(
        ControlFlowEditor.buildForEachProperties(
          node,
          getController,
          updateNode,
          setState,
          context,
        ),
      );
    } else if (node is FunctionDeclaration) {
      properties.addAll(
        FunctionEditor.buildProperties(node, getController, updateNode),
      );
    } else if (node is TestCaseStatement) {
      properties.addAll(
        MiscEditor.buildTestCaseProperties(
          node,
          getController,
          updateNode,
          setState,
        ),
      );
    } else if (node is CommentStatement) {
      properties.addAll(
        MiscEditor.buildCommentProperties(node, getController, updateNode),
      );
    } else if (node is Block) {
      properties.addAll(MiscEditor.buildBlockProperties(node));
    } else if (node is ExpressionStatement) {
      properties.addAll(
        MiscEditor.buildExpressionStatementProperties(
          node,
          updateNode,
          context,
          setState,
        ),
      );
    } else if (node is ReturnStatement) {
      properties.addAll(
        MiscEditor.buildReturnStatementProperties(
          node,
          updateNode,
          context,
          setState,
        ),
      );
    } else if (node is BreakStatement) {
      properties.addAll(MiscEditor.buildBreakStatementProperties());
    } else if (node is ContinueStatement) {
      properties.addAll(MiscEditor.buildContinueStatementProperties());
    } else if (node is AssertStatement) {
      properties.addAll(
        MiscEditor.buildAssertStatementProperties(
          node,
          getController,
          updateNode,
          setState,
        ),
      );
    } else {
      properties.add(CommonWidgets.buildNoProperties());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: properties,
    );
  }
}
