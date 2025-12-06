/// Common reusable widgets for property editors
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';

class CommonWidgets {
  CommonWidgets._();

  // ============================================================================
  // NODE HEADER
  // ============================================================================

  static Widget buildNodeHeader(Statement node) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: AppRadius.md,
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Row(
        children: [
          Text(
            _getNodeIcon(node),
            style: const TextStyle(fontSize: 24, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getNodeTypeName(node),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  _getNodeDescription(node),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildNoProperties() {
    return const Text(
      'This node type has no editable properties',
      style: TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  // ============================================================================
  // SECTION HEADERS
  // ============================================================================

  static Widget buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  // ============================================================================
  // TEXT FIELD
  // ============================================================================

  static Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required Function(String) onChanged,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? helpText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onChanged: onChanged,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: 'Enter $label',
            border: OutlineInputBorder(
              borderRadius: AppRadius.md,
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.md,
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.md,
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        ),
        if (helpText != null) ...[
          const SizedBox(height: 4),
          Text(
            helpText,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  // ============================================================================
  // TYPE SELECTOR
  // ============================================================================

  static Widget buildTypeSelector({
    required String label,
    required DWType currentType,
    required Function(DWType) onChanged,
    String? helpText,
  }) {
    final types = <DWType>[
      // Primitive types
      DWTypes.int32,
      DWTypes.int64,
      DWTypes.float,
      DWTypes.double_,
      DWTypes.bool_,
      DWTypes.char,
      DWTypes.string,
      // Vectors (most common in CP - replaces arrays)
      VectorType(DWTypes.int32),
      VectorType(DWTypes.int64),
      VectorType(DWTypes.float),
      VectorType(DWTypes.double_),
      VectorType(DWTypes.bool_),
      VectorType(DWTypes.string),
      // Sets
      SetType(DWTypes.int32),
      SetType(DWTypes.int64),
      SetType(DWTypes.string),
      // Maps
      MapType(DWTypes.int32, DWTypes.int32),
      MapType(DWTypes.string, DWTypes.int32),
      MapType(DWTypes.int32, DWTypes.string),
      // Stacks, Queues, Priority Queues
      StackType(DWTypes.int32),
      QueueType(DWTypes.int32),
      PriorityQueueType(DWTypes.int32),
    ];

    // Ensure current type is in the list
    if (!types.any((t) => t.name == currentType.name)) {
      types.insert(0, currentType);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: AppRadius.md,
          ),
          child: DropdownButton<DWType>(
            value: types.contains(currentType) ? currentType : types.first,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: Colors.white,
            style: const TextStyle(fontSize: 14, color: Colors.black),
            items: types.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(
                  type.name,
                  style: const TextStyle(fontSize: 14, color: Colors.black),
                ),
              );
            }).toList(),
            onChanged: (type) {
              if (type != null) {
                onChanged(type);
              }
            },
          ),
        ),
        if (helpText != null) ...[
          const SizedBox(height: 4),
          Text(
            helpText,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  // ============================================================================
  // CHECKBOX
  // ============================================================================

  static Widget buildCheckbox({
    required String label,
    required bool value,
    required Function(bool) onChanged,
    String? helpText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onChanged(!value),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: AppRadius.md,
            ),
            child: Row(
              children: [
                Checkbox(
                  value: value,
                  onChanged: (val) => onChanged(val ?? false),
                  activeColor: AppColors.primary,
                  fillColor: WidgetStateProperty.all(AppColors.surface),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (helpText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              helpText,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textTertiary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ============================================================================
  // INFO BOX
  // ============================================================================

  static Widget buildInfoBox(
    String text, {
    required IconData icon,
    Color? color,
  }) {
    final boxColor = color ?? AppColors.secondary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: boxColor.withOpacity(0.1),
        border: Border.all(color: boxColor.withOpacity(0.3)),
        borderRadius: AppRadius.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: boxColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // HELP TEXT
  // ============================================================================

  static Widget buildHelpText(String text) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.infoSurface,
        borderRadius: AppRadius.md,
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.help_outline, color: AppColors.info, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // DROPDOWN
  // ============================================================================

  static Widget buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    String Function(T)? itemLabel,
    required Function(T) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: AppRadius.md,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              dropdownColor: Colors.white,
              style: const TextStyle(fontSize: 14, color: Colors.black),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    itemLabel != null ? itemLabel(item) : item.toString(),
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                  ),
                );
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  static String describeExpression(Expression expr) {
    if (expr is LiteralExpression) {
      return 'Literal: ${expr.value}';
    } else if (expr is VariableExpression) {
      return 'Variable: ${expr.variableName}';
    } else if (expr is BinaryExpression) {
      return 'Binary: ${expr.operator.symbol}';
    } else if (expr is CallExpression) {
      return 'Call: ${expr.functionName}(...)';
    } else if (expr is IndexExpression) {
      return 'Array/Index access';
    } else if (expr is AssignmentExpression) {
      return 'Assignment: ${expr.operator.symbol}';
    }
    return expr.runtimeType.toString();
  }

  static String _getNodeTypeName(Statement node) {
    if (node is VariableDeclaration) return 'Variable Declaration';
    if (node is InputStatement) return 'Input Statement';
    if (node is OutputStatement) return 'Output Statement';
    if (node is IfStatement) return 'If Statement';
    if (node is WhileStatement) return 'While Loop';
    if (node is ForStatement) return 'For Loop';
    if (node is ForEachStatement) return 'For-Each Loop';
    if (node is FunctionDeclaration) return 'Function Declaration';
    if (node is TestCaseStatement) return 'Test Case';
    if (node is CommentStatement) return 'Comment';
    if (node is Block) return 'Code Block';
    if (node is ExpressionStatement) return 'Expression Statement';
    if (node is ReturnStatement) return 'Return Statement';
    if (node is BreakStatement) return 'Break Statement';
    if (node is ContinueStatement) return 'Continue Statement';
    if (node is AssertStatement) return 'Assert Statement';
    return node.runtimeType.toString();
  }

  static String _getNodeDescription(Statement node) {
    if (node is VariableDeclaration) return 'Declares a variable: ${node.name}';
    if (node is InputStatement) return 'Reads input into: ${node.variableName}';
    if (node is OutputStatement) return 'Outputs expressions';
    if (node is IfStatement) {
      return node.elseBranch != null ? 'If-else statement' : 'If statement';
    }
    if (node is WhileStatement) return 'Loop while condition is true';
    if (node is ForStatement) return 'Classic for loop';
    if (node is ForEachStatement) return 'Iterate over collection';
    if (node is FunctionDeclaration) return 'Function: ${node.name}()';
    if (node is TestCaseStatement) return 'Multiple test cases';
    if (node is CommentStatement) return 'Code comment';
    if (node is Block)
      return 'Scoped block with ${node.statements.length} statement(s)';
    if (node is ExpressionStatement) return 'Expression evaluation';
    if (node is ReturnStatement) return 'Return from function';
    if (node is BreakStatement) return 'Exit loop';
    if (node is ContinueStatement) return 'Skip to next iteration';
    if (node is AssertStatement) return 'Runtime assertion';
    return 'Statement';
  }

  static String _getNodeIcon(Statement node) {
    if (node is VariableDeclaration) return '📦';
    if (node is InputStatement) return '⌨️';
    if (node is OutputStatement) return '📤';
    if (node is IfStatement) return '❓';
    if (node is WhileStatement) return '🔂';
    if (node is ForStatement) return '🔄';
    if (node is ForEachStatement) return '🔁';
    if (node is FunctionDeclaration) return '⚙️';
    if (node is TestCaseStatement) return '🧪';
    if (node is CommentStatement) return '💬';
    if (node is Block) return '📋';
    if (node is ExpressionStatement) return '🔢';
    if (node is ReturnStatement) return '↩️';
    if (node is BreakStatement) return '🛑';
    if (node is ContinueStatement) return '⏭️';
    if (node is AssertStatement) return '✅';
    return '📄';
  }
}
