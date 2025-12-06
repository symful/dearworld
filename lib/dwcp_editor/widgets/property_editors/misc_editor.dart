/// Property editor for miscellaneous statement types
/// (TestCase, Comment, Block, ExpressionStatement, Return, Break, Continue, Assert)
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';

import 'common_widgets.dart';

class MiscEditor {
  MiscEditor._();

  // ==========================================================================
  // TEST CASE STATEMENT - WITH FULL SUPPORT
  // ==========================================================================

  static List<Widget> buildTestCaseProperties(
    TestCaseStatement node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Test Case Configuration'),
      if (node.testCaseCount != null) ...[
        CommonWidgets.buildInfoBox(
          'Test case count: ${CommonWidgets.describeExpression(node.testCaseCount!)}',
          icon: Icons.numbers,
          color: AppColors.info,
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              node.testCaseCount = null;
              updateNode();
            });
          },
          icon: const Icon(Icons.clear),
          label: const Text('Clear Count Expression'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.warning,
            foregroundColor: Colors.white,
          ),
        ),
      ] else ...[
        CommonWidgets.buildInfoBox(
          'No count expression - will loop infinitely or use variable',
          icon: Icons.info_outline,
          color: AppColors.warning,
        ),
      ],
      const SizedBox(height: 16),
      CommonWidgets.buildTextField(
        label: 'Test Case Variable (optional)',
        controller: getController('testcase_var', node.testCaseVariable ?? ''),
        onChanged: (value) {
          node.testCaseVariable = value.isEmpty ? null : value;
          updateNode();
        },
        helpText: 'Variable name to read test count from',
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildInfoBox(
        'The body will be executed once for each test case.',
        icon: Icons.info_outline,
        color: AppColors.info,
      ),
      const SizedBox(height: 12),
      CommonWidgets.buildHelpText(
        'Test case body is edited in the tree view. The loop will run for the specified number of times. '
        'Use either a count expression or a variable to determine how many test cases to run.',
      ),
    ];
  }

  // ==========================================================================
  // COMMENT STATEMENT
  // ==========================================================================

  static List<Widget> buildCommentProperties(
    CommentStatement node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Comment Text'),
      CommonWidgets.buildTextField(
        label: 'Comment',
        controller: getController('comment_text', node.text),
        maxLines: 3,
        onChanged: (value) {
          node.text = value;
          updateNode();
        },
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildCheckbox(
        label: 'Multiline Comment',
        value: node.isMultiline,
        onChanged: (value) {
          node.isMultiline = value;
          updateNode();
        },
        helpText: 'Use /* */ style instead of //',
      ),
    ];
  }

  // ==========================================================================
  // BLOCK STATEMENT
  // ==========================================================================

  static List<Widget> buildBlockProperties(Block node) {
    return [
      CommonWidgets.buildSectionHeader('Block Scope'),
      CommonWidgets.buildInfoBox(
        'Statement count: ${node.statements.length}',
        icon: Icons.list,
        color: AppColors.info,
      ),
      const SizedBox(height: 12),
      CommonWidgets.buildInfoBox(
        'A block creates a new scope for variables.',
        icon: Icons.info_outline,
        color: AppColors.info,
      ),
      const SizedBox(height: 12),
      if (node.statements.isEmpty)
        CommonWidgets.buildInfoBox(
          'Empty block',
          icon: Icons.warning,
          color: AppColors.warning,
        )
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Statements:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...node.statements.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.sm,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _describeStatement(entry.value),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: AppRadius.md,
          border: Border.all(color: AppColors.primaryBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Block Scope',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Variables declared in this block are only accessible within it and any nested blocks.',
              style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    ];
  }

  // ==========================================================================
  // EXPRESSION STATEMENT - WITH CONFIGURABLE EXPRESSION
  // ==========================================================================

  static List<Widget> buildExpressionStatementProperties(
    ExpressionStatement node,
    VoidCallback updateNode,
    BuildContext context,
    void Function(VoidCallback) setState,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Expression'),
      const SizedBox(height: 8),
      CommonWidgets.buildInfoBox(
        'Expression: ${CommonWidgets.describeExpression(node.expression)}',
        icon: Icons.functions,
        color: AppColors.info,
      ),
      const SizedBox(height: 12),
      CommonWidgets.buildInfoBox(
        'Type: ${node.expression.type.name}',
        icon: Icons.category,
        color: AppColors.info,
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'An expression statement evaluates an expression for its side effects '
        '(like assignments, function calls, or increment/decrement operations). '
        'Edit the expression inline in the tree view.',
      ),
    ];
  }

  // ==========================================================================
  // RETURN STATEMENT - WITH CONFIGURABLE EXPRESSION
  // ==========================================================================

  static List<Widget> buildReturnStatementProperties(
    ReturnStatement node,
    VoidCallback updateNode,
    BuildContext context,
    void Function(VoidCallback) setState,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Return Value'),
      const SizedBox(height: 8),
      if (node.value != null) ...[
        CommonWidgets.buildInfoBox(
          'Returns: ${CommonWidgets.describeExpression(node.value!)}',
          icon: Icons.keyboard_return,
          color: AppColors.success,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              node.value = null;
              updateNode();
            });
          },
          icon: const Icon(Icons.clear),
          label: const Text('Remove Return Value'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
        ),
      ] else ...[
        CommonWidgets.buildInfoBox(
          'Returns void (no value)',
          icon: Icons.keyboard_return,
          color: AppColors.warning,
        ),
        const SizedBox(height: 12),
        CommonWidgets.buildHelpText(
          'Add a return value by editing the node inline in the tree view.',
        ),
      ],
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Returns control to the caller. Edit the return value inline in the tree view.',
      ),
    ];
  }

  // ==========================================================================
  // BREAK STATEMENT
  // ==========================================================================

  static List<Widget> buildBreakStatementProperties() {
    return [
      CommonWidgets.buildSectionHeader('Break Statement'),
      CommonWidgets.buildInfoBox(
        'Exits the nearest enclosing loop or switch statement.',
        icon: Icons.exit_to_app,
        color: AppColors.warning,
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Break statements immediately exit the current loop (for, while, foreach).',
      ),
    ];
  }

  // ==========================================================================
  // CONTINUE STATEMENT
  // ==========================================================================

  static List<Widget> buildContinueStatementProperties() {
    return [
      CommonWidgets.buildSectionHeader('Continue Statement'),
      CommonWidgets.buildInfoBox(
        'Skips the rest of the current loop iteration and continues with the next.',
        icon: Icons.skip_next,
        color: AppColors.info,
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Continue statements skip the rest of the loop body and proceed to the next iteration.',
      ),
    ];
  }

  // ==========================================================================
  // ASSERT STATEMENT
  // ==========================================================================

  static List<Widget> buildAssertStatementProperties(
    AssertStatement node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Assertion'),
      CommonWidgets.buildInfoBox(
        'Condition: ${CommonWidgets.describeExpression(node.condition)}',
        icon: Icons.verified,
        color: AppColors.info,
      ),
      const SizedBox(height: 16),
      if (node.message != null) ...[
        CommonWidgets.buildTextField(
          label: 'Assertion Message',
          controller: getController('assert_msg', node.message!),
          onChanged: (value) {
            node.message = value.isEmpty ? null : value;
            updateNode();
          },
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              node.message = null;
              updateNode();
            });
          },
          icon: const Icon(Icons.clear),
          label: const Text('Remove Message'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
          ),
        ),
      ] else ...[
        CommonWidgets.buildInfoBox(
          'No message specified',
          icon: Icons.info_outline,
          color: AppColors.warning,
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              node.message = 'Assertion failed';
              updateNode();
            });
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Message'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
      ],
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Asserts verify that a condition is true. If false, the program may terminate or show the message.',
      ),
    ];
  }

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  static String _describeStatement(Statement stmt) {
    if (stmt is Block) {
      return 'Block (${stmt.statements.length} statements)';
    } else if (stmt is VariableDeclaration) {
      return 'var ${stmt.name}: ${stmt.type.name}';
    } else if (stmt is ExpressionStatement) {
      return CommonWidgets.describeExpression(stmt.expression);
    } else if (stmt is IfStatement) {
      return 'If statement';
    } else if (stmt is WhileStatement) {
      return 'While loop';
    } else if (stmt is ForStatement) {
      return 'For loop';
    } else if (stmt is ForEachStatement) {
      return 'For-each loop';
    }
    return stmt.runtimeType.toString();
  }
}
