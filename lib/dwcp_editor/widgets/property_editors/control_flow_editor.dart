/// Property editor for control flow statements (If, While, For, ForEach)
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';
import 'common_widgets.dart';

class ControlFlowEditor {
  ControlFlowEditor._();

  // ==========================================================================
  // IF STATEMENT - WITH CONFIGURABLE EXPRESSIONS AND ELSE-IF SUPPORT
  // ==========================================================================

  static List<Widget> buildIfProperties(
    IfStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Condition'),
      const SizedBox(height: 8),
      CommonWidgets.buildInfoBox(
        'Condition: ${CommonWidgets.describeExpression(node.condition)}',
        icon: Icons.info_outline,
        color: AppColors.info,
      ),
      const SizedBox(height: 20),
      CommonWidgets.buildSectionHeader('Branches'),
      const SizedBox(height: 8),
      CommonWidgets.buildInfoBox(
        'Then Branch: Add statements in the tree view',
        icon: Icons.check_circle,
        color: AppColors.success,
      ),
      const SizedBox(height: 12),
      CommonWidgets.buildCheckbox(
        label: 'Has Else Branch',
        value: node.elseBranch != null,
        onChanged: (value) {
          setState(() {
            if (value && node.elseBranch == null) {
              node.elseBranch = Block([]);
              node.elseBranch!.parent = node;
            } else if (!value) {
              node.elseBranch = null;
            }
            updateNode();
          });
        },
        helpText: 'Add an else branch to execute when condition is false',
      ),
      if (node.elseBranch != null) ...[
        const SizedBox(height: 12),
        CommonWidgets.buildInfoBox(
          'Else branch is active. Add statements in the tree view.',
          icon: Icons.check_circle,
          color: AppColors.success,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              node.elseBranch = null;
              updateNode();
            });
          },
          icon: const Icon(Icons.delete),
          label: const Text('Remove Else Branch'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
        ),
      ],
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Edit the condition expression inline in the tree view. '
        'Add statements to branches by expanding the node.',
      ),
    ];
  }

  // ==========================================================================
  // WHILE STATEMENT - WITH CONFIGURABLE CONDITION
  // ==========================================================================

  static List<Widget> buildWhileProperties(
    WhileStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
    BuildContext context,
  ) {
    return [
      CommonWidgets.buildSectionHeader('While Loop Configuration'),
      const SizedBox(height: 8),
      CommonWidgets.buildInfoBox(
        'Condition: ${CommonWidgets.describeExpression(node.condition)}',
        icon: Icons.info_outline,
        color: AppColors.info,
      ),
      const SizedBox(height: 12),
      CommonWidgets.buildInfoBox(
        'The loop will continue while the condition evaluates to true.',
        icon: Icons.loop,
        color: AppColors.info,
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildSectionHeader('Loop Body'),
      const SizedBox(height: 8),
      CommonWidgets.buildHelpText(
        'Edit condition inline in tree view. Add statements to body by expanding the node. '
        'Make sure to modify variables to avoid infinite loops.',
      ),
    ];
  }

  // ==========================================================================
  // FOR STATEMENT
  // ==========================================================================

  static List<Widget> buildForProperties(
    ForStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
    BuildContext context,
  ) {
    return [
      CommonWidgets.buildSectionHeader('For Loop Configuration'),
      const SizedBox(height: 8),
      CommonWidgets.buildInfoBox(
        'Classic for loop: for (init; condition; increment) { body }',
        icon: Icons.info_outline,
        color: AppColors.info,
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildSectionHeader('Initialization'),
      const SizedBox(height: 8),
      if (node.initializer != null) ...[
        CommonWidgets.buildInfoBox(
          'Current: ${_describeStatement(node.initializer!)}',
          icon: Icons.check_circle,
          color: AppColors.success,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              node.initializer = null;
              updateNode();
            });
          },
          icon: const Icon(Icons.delete),
          label: const Text('Remove Initializer'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
        ),
      ] else ...[
        CommonWidgets.buildInfoBox(
          'Not set (optional) - Add a variable declaration in the tree',
          icon: Icons.cancel,
          color: AppColors.warning,
        ),
        const SizedBox(height: 8),
        CommonWidgets.buildHelpText(
          'Initializer is typically a variable declaration. '
          'Manage it through the tree view or leave empty.',
        ),
      ],
      const SizedBox(height: 16),
      _buildForLoopExpressionPart(
        context: context,
        label: 'Condition',
        expression: node.condition,
        hasValue: node.condition != null,
        onEdit: (newExpr) {
          setState(() {
            node.condition = newExpr;
            node.condition?.parent = node;
            updateNode();
          });
        },
        onRemove: () {
          setState(() {
            node.condition = null;
            updateNode();
          });
        },
        setState: setState,
      ),
      const SizedBox(height: 16),
      _buildForLoopExpressionPart(
        context: context,
        label: 'Increment',
        expression: node.increment,
        hasValue: node.increment != null,
        onEdit: (newExpr) {
          setState(() {
            node.increment = newExpr;
            node.increment?.parent = node;
            updateNode();
          });
        },
        onRemove: () {
          setState(() {
            node.increment = null;
            updateNode();
          });
        },
        setState: setState,
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Configure the three parts of a for loop. Add body statements in the tree view.',
      ),
    ];
  }

  static Widget _buildForLoopExpressionPart({
    required BuildContext context,
    required String label,
    required Expression? expression,
    required bool hasValue,
    required Function(Expression) onEdit,
    required VoidCallback onRemove,
    required void Function(VoidCallback) setState,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonWidgets.buildSectionHeader(label),
        const SizedBox(height: 8),
        if (hasValue) ...[
          CommonWidgets.buildInfoBox(
            'Current: ${CommonWidgets.describeExpression(expression!)}',
            icon: Icons.check_circle,
            color: AppColors.success,
          ),
          const SizedBox(height: 8),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: onRemove,
            tooltip: 'Remove $label',
          ),
        ] else ...[
          CommonWidgets.buildInfoBox(
            'Not set (optional)',
            icon: Icons.cancel,
            color: AppColors.warning,
          ),
          const SizedBox(height: 8),
          CommonWidgets.buildHelpText(
            'Add $label in the tree view by expanding the For loop node.',
          ),
        ],
      ],
    );
  }

  static String _describeStatement(Statement stmt) {
    if (stmt is VariableDeclaration) {
      return 'var ${stmt.name}: ${stmt.type.name}';
    } else if (stmt is ExpressionStatement) {
      return CommonWidgets.describeExpression(stmt.expression);
    }
    return stmt.runtimeType.toString();
  }

  // ==========================================================================
  // FOR-EACH STATEMENT - WITH TYPE INFERENCE
  // ==========================================================================

  static List<Widget> buildForEachProperties(
    ForEachStatement node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
    BuildContext context,
  ) {
    // Try to infer type from iterable
    DWType? inferredType;
    if (node.iterable.type is ArrayType) {
      final arrayType = node.iterable.type as ArrayType;
      inferredType = arrayType.elementType;
    } else if (node.iterable.type is VectorType) {
      final vectorType = node.iterable.type as VectorType;
      inferredType = vectorType.elementType;
    } else if (node.iterable.type is SetType) {
      final setType = node.iterable.type as SetType;
      inferredType = setType.elementType;
    } else if (node.iterable.type is MultisetType) {
      final multisetType = node.iterable.type as MultisetType;
      inferredType = multisetType.elementType;
    } else if (node.iterable.type is DequeType) {
      final dequeType = node.iterable.type as DequeType;
      inferredType = dequeType.elementType;
    } else if (node.iterable.type is MapType) {
      // For maps, iterate over pairs
      final mapType = node.iterable.type as MapType;
      inferredType = PairType(mapType.keyType, mapType.valueType);
    }

    final typesMatch =
        inferredType != null && inferredType.name == node.variableType.name;

    return [
      CommonWidgets.buildSectionHeader('Loop Variable'),
      const SizedBox(height: 8),
      CommonWidgets.buildTextField(
        label: 'Variable Name',
        controller: getController('foreach_var', node.variableName),
        onChanged: (value) {
          node.variableName = value;
          updateNode();
        },
        helpText: 'The variable that holds each element during iteration',
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildSectionHeader('Iterable (Array/Collection)'),
      const SizedBox(height: 8),
      if (node.iterable is VariableExpression) ...[
        CommonWidgets.buildTextField(
          label: 'Iterable Variable Name',
          controller: getController(
            'foreach_iterable',
            (node.iterable as VariableExpression).variableName,
          ),
          onChanged: (value) {
            (node.iterable as VariableExpression).variableName = value;
            updateNode();
          },
          helpText: 'The array/collection variable to iterate over',
        ),
      ] else ...[
        CommonWidgets.buildInfoBox(
          'Iterable: ${CommonWidgets.describeExpression(node.iterable)}',
          icon: Icons.view_list,
          color: AppColors.info,
        ),
        const SizedBox(height: 8),
        CommonWidgets.buildHelpText(
          'Edit iterable expression inline in the tree view',
        ),
      ],
      const SizedBox(height: 16),
      _buildTypeInferenceDisplay(
        node,
        inferredType,
        typesMatch,
        setState,
        updateNode,
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildSectionHeader('Loop Body'),
      const SizedBox(height: 8),
      CommonWidgets.buildHelpText(
        'Type is automatically inferred from array element type. '
        'Edit iterable expression inline in tree view. Add body statements by expanding the node.',
      ),
    ];
  }

  static Widget _buildTypeInferenceDisplay(
    ForEachStatement node,
    DWType? inferredType,
    bool typesMatch,
    void Function(VoidCallback) setState,
    VoidCallback updateNode,
  ) {
    if (inferredType == null) {
      return CommonWidgets.buildInfoBox(
        'Variable type: ${node.variableType.name}\n'
        '⚠ Cannot infer type - iterable is not a collection type',
        icon: Icons.warning,
        color: AppColors.warning,
      );
    }

    if (typesMatch) {
      return CommonWidgets.buildInfoBox(
        'Variable type: ${node.variableType.name}\n'
        '✓ Type automatically inferred from collection',
        icon: Icons.check_circle,
        color: AppColors.success,
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: AppRadius.md,
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tips_and_updates, color: AppColors.warning),
              const SizedBox(width: 8),
              const Text(
                'Type Mismatch Detected',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Collection element type: ${inferredType.name}\n'
            'Variable type: ${node.variableType.name}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                node.variableType = inferredType;
                updateNode();
              });
            },
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Auto-fix Type'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.warning,
              side: const BorderSide(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}
