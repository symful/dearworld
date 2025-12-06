/// Draggable AST tree view with proper block containers
///
/// Displays the program structure as an interactive, draggable tree
/// Blocks are actual containers where you can drag and drop statements
library;

import 'package:flutter/material.dart';
import '../../dwcp/dwcp.dart';
import '../models/node_types.dart';
import '../theme/app_colors.dart';
import 'expression_nodes/expression_slot_widget.dart';

class ASTTreeView extends StatefulWidget {
  final List<Statement> statements;
  final Statement? selectedNode;
  final Function(Statement) onNodeSelected;
  final Function(Statement, int) onNodeMoved;
  final Function(int) onNodeDeleted;

  const ASTTreeView({
    super.key,
    required this.statements,
    this.selectedNode,
    required this.onNodeSelected,
    required this.onNodeMoved,
    required this.onNodeDeleted,
  });

  @override
  State<ASTTreeView> createState() => _ASTTreeViewState();
}

class _ASTTreeViewState extends State<ASTTreeView> {
  final Set<String> _expandedNodes = {};

  List<String> _getAvailableVariables([Statement? context]) {
    final vars = <String>[];

    // Collect variables from all statements up to (but not including) the context
    for (var node in widget.statements) {
      if (context != null && node == context) break;

      if (node is VariableDeclaration) {
        vars.add(node.name);
      } else if (node is FunctionDeclaration) {
        for (var param in node.parameters) {
          vars.add(param.name);
        }
      }
    }

    // If we have a context, walk up the tree to collect variables from parent scopes
    if (context != null) {
      _collectScopeVariables(context, vars);
    }

    return vars;
  }

  /// Recursively collect variables from parent scopes
  void _collectScopeVariables(Statement node, List<String> vars) {
    final parent = node.parent;

    if (parent == null) return;

    // For loop initializer variable
    if (parent is ForStatement && parent.initializer is VariableDeclaration) {
      final initVar = parent.initializer as VariableDeclaration;
      if (!vars.contains(initVar.name)) {
        vars.add(initVar.name);
      }
    }

    // ForEach loop iteration variable
    if (parent is ForEachStatement) {
      if (!vars.contains(parent.variableName)) {
        vars.add(parent.variableName);
      }
    }

    // Variables declared in parent Block (before current statement)
    if (parent is Block) {
      for (var sibling in parent.statements) {
        if (sibling == node) break; // Stop at current statement
        if (sibling is VariableDeclaration) {
          if (!vars.contains(sibling.name)) {
            vars.add(sibling.name);
          }
        }
      }
    }

    // Function parameters
    if (parent is FunctionDeclaration) {
      for (var param in parent.parameters) {
        if (!vars.contains(param.name)) {
          vars.add(param.name);
        }
      }
    }

    // Continue walking up the tree if parent is a Statement
    if (parent is Statement) {
      _collectScopeVariables(parent, vars);
    }
  }

  List<String> _getAvailableFunctions() {
    final funcs = <String>[];
    for (var node in widget.statements) {
      if (node is FunctionDeclaration) {
        funcs.add(node.name);
      }
    }
    return funcs;
  }

  DWType? _getExpectedReturnType(Statement node) {
    // Walk up the tree to find the parent function
    ASTNode? current = node.parent;
    while (current != null) {
      if (current is FunctionDeclaration) {
        return current.returnType;
      }
      current = current.parent;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: widget.statements.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: widget.statements.length,
                    itemBuilder: (context, index) {
                      return _buildDraggableNode(
                        key: ValueKey(widget.statements[index].hashCode),
                        node: widget.statements[index],
                        index: index,
                        depth: 0,
                      );
                    },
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
          Icon(Icons.account_tree, color: AppColors.iconAccent, size: 24),
          const SizedBox(width: 12),
          const Text(
            'Program Structure',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            '${widget.statements.length} nodes',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            'No statements yet',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add nodes from the palette',
            style: TextStyle(fontSize: 14, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildDraggableNode({
    required Key key,
    required Statement node,
    required int index,
    required int depth,
    Statement? parentNode,
  }) {
    final isSelected = widget.selectedNode == node;
    final isExpanded = _expandedNodes.contains(node.hashCode.toString());

    return Container(
      key: key,
      margin: EdgeInsets.only(left: depth * 20.0, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The node itself
          DragTarget<_NodeDragData>(
            onWillAcceptWithDetails: (data) {
              // Can't drop into itself or its descendants
              return data.data.node != node &&
                  !_isDescendant(node, data.data.node);
            },
            onAcceptWithDetails: (data) {
              _handleNodeDrop(
                data.data.node,
                data.data.originalIndex,
                node,
                index,
              );
            },
            builder: (context, candidateData, rejectedData) {
              final isHovered = candidateData.isNotEmpty;

              return LongPressDraggable<_NodeDragData>(
                data: _NodeDragData(node: node, originalIndex: index),
                feedback: Material(
                  elevation: 8,
                  borderRadius: AppRadius.md,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: _getNodeColor(node).withOpacity(0.9),
                      borderRadius: AppRadius.md,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      NodeDescriptor.describe(node),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: _buildNodeCard(node, isSelected, false, depth),
                ),
                child: _buildNodeCard(node, isSelected, isHovered, depth),
              );
            },
          ),

          // Show children for block nodes
          if (node is Block && isExpanded) _buildBlockChildren(node, depth + 1),

          // Show then/else branches for If statements
          if (node is IfStatement && isExpanded)
            _buildIfBranches(node, depth + 1),

          // Show body for loops
          // Show loop body
          if ((node is WhileStatement ||
                  node is ForStatement ||
                  node is ForEachStatement) &&
              isExpanded)
            _buildLoopBody(node, depth + 1),

          // Show switch cases
          if (node is SwitchStatement && isExpanded)
            _buildSwitchCases(node, depth + 1),

          // Show function body
          if (node is FunctionDeclaration && isExpanded)
            _buildFunctionBody(node, depth + 1),

          // Show test case body
          if (node is TestCaseStatement && isExpanded)
            _buildTestCaseBody(node, depth + 1),
        ],
      ),
    );
  }

  Widget _buildNodeCard(
    Statement node,
    bool isSelected,
    bool isHovered,
    int depth,
  ) {
    final canExpand = _canExpand(node);
    final isExpanded = _expandedNodes.contains(node.hashCode.toString());

    return InkWell(
      onTap: () => widget.onNodeSelected(node),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isHovered
              ? _getNodeColor(node).withOpacity(0.3)
              : isSelected
              ? _getNodeColor(node).withOpacity(0.15)
              : AppColors.surface,
          borderRadius: AppRadius.md,
          border: Border.all(
            color: isSelected
                ? _getNodeColor(node)
                : isHovered
                ? _getNodeColor(node).withOpacity(0.5)
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? AppShadows.md : AppShadows.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Expand/collapse icon
                if (canExpand)
                  InkWell(
                    onTap: () {
                      setState(() {
                        final key = node.hashCode.toString();
                        if (isExpanded) {
                          _expandedNodes.remove(key);
                        } else {
                          _expandedNodes.add(key);
                        }
                      });
                    },
                    child: Icon(
                      isExpanded ? Icons.expand_more : Icons.chevron_right,
                      size: 20,
                      color: AppColors.iconPrimary,
                    ),
                  )
                else
                  const SizedBox(width: 20),
                const SizedBox(width: 8),

                // Node icon
                Text(
                  NodeDescriptor.getIcon(node),
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 12),

                // Node description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        NodeDescriptor.describe(node),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (_getNodeSubtitle(node) != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          _getNodeSubtitle(node)!,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Delete button for statements (but not function declarations at top level)
                if (depth > 0 || node is! FunctionDeclaration)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 16),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    tooltip: 'Delete statement',
                    onPressed: () {
                      _deleteStatement(node, depth);
                    },
                  ),

                // Drag handle
                Icon(
                  Icons.drag_indicator,
                  size: 16,
                  color: AppColors.iconSecondary,
                ),
              ],
            ),

            // INLINE EXPRESSION SLOTS - NO DIALOGS!
            if (node is VariableDeclaration) ...[
              const SizedBox(height: 8),
              _buildInlineTextField(
                label: 'Name',
                value: node.name,
                onChanged: (value) {
                  setState(() {
                    node.name = value;
                  });
                },
              ),
              const SizedBox(height: 4),
              ExpressionSlotWidget(
                label: 'Initial Value',
                expression: node.initializer,
                expectedType: node.type,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                allowEmpty: true,
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.initializer = newExpr;
                  });
                },
                onExpressionRemoved: () {
                  setState(() {
                    node.initializer = null;
                  });
                },
              ),
            ],

            if (node is OutputStatement) ...[
              const SizedBox(height: 8),
              ExpressionSlotWidget(
                label: 'Output Value',
                expression: node.value,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.value = newExpr;
                  });
                },
              ),
            ],

            if (node is WhileStatement) ...[
              const SizedBox(height: 8),
              ExpressionSlotWidget(
                label: 'Loop Condition',
                expression: node.condition,
                expectedType: DWTypes.bool_,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.condition = newExpr;
                  });
                },
              ),
            ],

            if (node is IfStatement) ...[
              const SizedBox(height: 8),
              ExpressionSlotWidget(
                label: 'If Condition',
                expression: node.condition,
                expectedType: DWTypes.bool_,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.condition = newExpr;
                  });
                },
              ),
            ],

            if (node is ReturnStatement) ...[
              const SizedBox(height: 8),
              ExpressionSlotWidget(
                label: 'Return Value',
                expression: node.value,
                expectedType: _getExpectedReturnType(node),
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                allowEmpty: true,
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.value = newExpr;
                  });
                },
                onExpressionRemoved: () {
                  setState(() {
                    node.value = null;
                  });
                },
              ),
            ],

            if (node is ExpressionStatement) ...[
              const SizedBox(height: 8),
              ExpressionSlotWidget(
                label: 'Expression',
                expression: node.expression,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.expression = newExpr;
                  });
                },
              ),
            ],

            if (node is ForEachStatement) ...[
              const SizedBox(height: 8),
              _buildInlineTextField(
                label: 'Variable',
                value: node.variableName,
                onChanged: (value) {
                  setState(() {
                    node.variableName = value;
                  });
                },
              ),
              const SizedBox(height: 4),
              ExpressionSlotWidget(
                label: 'Iterable Collection',
                expression: node.iterable,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.iterable = newExpr;
                  });
                },
              ),
            ],

            if (node is ForStatement) ...[
              const SizedBox(height: 8),
              ExpressionSlotWidget(
                label: 'Loop Condition',
                expression: node.condition,
                expectedType: DWTypes.bool_,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                allowEmpty: true,
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.condition = newExpr;
                  });
                },
                onExpressionRemoved: () {
                  setState(() {
                    node.condition = null;
                  });
                },
              ),
              const SizedBox(height: 4),
              ExpressionSlotWidget(
                label: 'Increment',
                expression: node.increment,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                allowEmpty: true,
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.increment = newExpr;
                  });
                },
                onExpressionRemoved: () {
                  setState(() {
                    node.increment = null;
                  });
                },
              ),
            ],

            if (node is SwitchStatement) ...[
              const SizedBox(height: 8),
              ExpressionSlotWidget(
                label: 'Switch Expression',
                expression: node.expression,
                availableVariables: _getAvailableVariables(node),
                availableFunctions: _getAvailableFunctions(),
                onExpressionChanged: (newExpr) {
                  setState(() {
                    node.expression = newExpr;
                  });
                },
              ),
            ],

            // Show validation errors for break/continue
            if (node is BreakStatement || node is ContinueStatement) ...[
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  final errors = node.validate();
                  if (errors.isNotEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.errorSurface,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 16,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errors.first.message,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInlineTextField({
    required String label,
    required String value,
    required Function(String) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: value)
                ..selection = TextSelection.collapsed(offset: value.length),
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 2,
                ),
                border: InputBorder.none,
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to check if statement can be expanded

  Widget _buildBlockChildren(Block block, int depth) {
    if (block.statements.isEmpty) {
      return Column(
        children: [
          _buildDropZone(
            depth: depth,
            label: 'Drop statements here',
            onDrop: (data) {
              _handleDropIntoBlock(data.node, data.originalIndex, block, 0);
            },
          ),
          Container(
            margin: EdgeInsets.only(left: depth * 20.0, top: 4),
            child: Builder(
              builder: (buttonContext) => OutlinedButton.icon(
                onPressed: () => _showAddStatementMenu(buttonContext, block, 0),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Statement'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        ...List.generate(block.statements.length, (index) {
          return _buildDraggableNode(
            key: ValueKey(block.statements[index].hashCode),
            node: block.statements[index],
            index: index,
            depth: depth,
            parentNode: block,
          );
        }),
        // Drop zone at the end
        _buildDropZone(
          depth: depth,
          label: '+ Add statement',
          onDrop: (data) {
            _handleDropIntoBlock(
              data.node,
              data.originalIndex,
              block,
              block.statements.length,
            );
          },
        ),
        // Add button at the end
        Container(
          margin: EdgeInsets.only(left: depth * 20.0, top: 4),
          child: Builder(
            builder: (buttonContext) => OutlinedButton.icon(
              onPressed: () => _showAddStatementMenu(
                buttonContext,
                block,
                block.statements.length,
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Statement'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIfBranches(IfStatement ifStmt, int depth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Then branch label
        Padding(
          padding: EdgeInsets.only(left: depth * 20.0, top: 8),
          child: Text(
            'THEN:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),
        ),
        _buildStatementContainer(ifStmt.thenBranch, depth, (node, index) {
          // Handle drop into then branch
        }),

        // Else branch if exists
        if (ifStmt.elseBranch != null) ...[
          Padding(
            padding: EdgeInsets.only(left: depth * 20.0, top: 8),
            child: Text(
              'ELSE:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),
          ),
          _buildStatementContainer(ifStmt.elseBranch!, depth, (node, index) {
            // Handle drop into else branch
          }),
        ],
      ],
    );
  }

  Widget _buildLoopBody(Statement loop, int depth) {
    Statement body;
    if (loop is WhileStatement) {
      body = loop.body;
    } else if (loop is ForStatement) {
      body = loop.body;
    } else if (loop is ForEachStatement) {
      body = loop.body;
    } else {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: depth * 20.0, top: 8),
          child: Text(
            'BODY:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        _buildStatementContainer(body, depth, (node, index) {
          // Handle drop into body
        }),
      ],
    );
  }

  Widget _buildSwitchCases(SwitchStatement switchStmt, int depth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: depth * 20.0, top: 8),
          child: Row(
            children: [
              Text(
                'CASES:',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add, size: 16),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Add case',
                onPressed: () {
                  setState(() {
                    switchStmt.cases.add(
                      SwitchCase(
                        value: LiteralExpression(value: 0, type: DWTypes.int32),
                        body: Block([]),
                      ),
                    );
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings, size: 16),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Add default case',
                onPressed: () {
                  setState(() {
                    switchStmt.cases.add(
                      SwitchCase(
                        value: null, // default case
                        body: Block([]),
                      ),
                    );
                  });
                },
              ),
            ],
          ),
        ),
        ...switchStmt.cases.asMap().entries.map((entry) {
          final idx = entry.key;
          final switchCase = entry.value;
          return Padding(
            padding: EdgeInsets.only(left: depth * 20.0, top: 8),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          switchCase.isDefault ? '⚙️ default:' : '🔹 case:',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!switchCase.isDefault)
                          Expanded(
                            child: ExpressionSlotWidget(
                              label: '',
                              expression: switchCase.value,
                              availableVariables: _getAvailableVariables(
                                switchStmt,
                              ),
                              availableFunctions: _getAvailableFunctions(),
                              onExpressionChanged: (newExpr) {
                                setState(() {
                                  switchCase.value = newExpr;
                                });
                              },
                            ),
                          ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Remove case',
                          onPressed: () {
                            setState(() {
                              switchStmt.cases.removeAt(idx);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  _buildStatementContainer(switchCase.body, depth + 1, (
                    node,
                    index,
                  ) {
                    // Handle drop into case body
                  }),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFunctionBody(FunctionDeclaration func, int depth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: depth * 20.0, top: 8),
          child: Text(
            'BODY:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.nodeFunction,
            ),
          ),
        ),
        _buildStatementContainer(func.body, depth, (node, index) {
          // Handle drop into function body
        }),
      ],
    );
  }

  Widget _buildTestCaseBody(TestCaseStatement test, int depth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: depth * 20.0, top: 8),
          child: Text(
            'TEST BODY:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.nodeTest,
            ),
          ),
        ),
        _buildStatementContainer(test.body, depth, (node, index) {
          // Handle drop into test body
        }),
      ],
    );
  }

  Widget _buildStatementContainer(
    Statement statement,
    int depth,
    Function(Statement, int) onDrop,
  ) {
    if (statement is Block) {
      return _buildBlockChildren(statement, depth);
    } else {
      return _buildDraggableNode(
        key: ValueKey(statement.hashCode),
        node: statement,
        index: 0,
        depth: depth,
      );
    }
  }

  Widget _buildDropZone({
    required int depth,
    required String label,
    required Function(_NodeDragData) onDrop,
  }) {
    return Container(
      margin: EdgeInsets.only(left: depth * 20.0, top: 4, bottom: 4),
      child: DragTarget<_NodeDragData>(
        onAcceptWithDetails: (details) {
          onDrop(details.data);
        },
        builder: (context, candidateData, rejectedData) {
          final isHovered = candidateData.isNotEmpty;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isHovered
                  ? AppColors.primarySurface
                  : AppColors.backgroundDark,
              borderRadius: AppRadius.md,
              border: Border.all(
                color: isHovered ? AppColors.primary : AppColors.border,
                width: isHovered ? 2 : 1,
                style: BorderStyle.solid,
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isHovered ? AppColors.primary : AppColors.textTertiary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddStatementMenu(BuildContext context, Block block, int index) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    showMenu(
      context: context,
      position: position,
      items: [
        const PopupMenuItem(
          value: NodeType.variableDeclaration,
          child: Text('📦 Variable'),
        ),
        const PopupMenuItem(value: NodeType.input, child: Text('⬇️ Input')),
        const PopupMenuItem(value: NodeType.output, child: Text('⬆️ Output')),
        const PopupMenuItem(
          value: NodeType.ifStatement,
          child: Text('🔀 If-Else'),
        ),
        const PopupMenuItem(
          value: NodeType.whileLoop,
          child: Text('🔄 While Loop'),
        ),
        const PopupMenuItem(
          value: NodeType.forLoop,
          child: Text('🔁 For Loop'),
        ),
        const PopupMenuItem(
          value: NodeType.forEachLoop,
          child: Text('➰ For-Each Loop'),
        ),
        const PopupMenuItem(
          value: NodeType.switchStatement,
          child: Text('🔀 Switch'),
        ),
        const PopupMenuItem(
          value: NodeType.expressionStatement,
          child: Text('📝 Expression'),
        ),
        const PopupMenuItem(
          value: NodeType.block,
          child: Text('📋 Code Block'),
        ),
        const PopupMenuItem(
          value: NodeType.returnStatement,
          child: Text('↩️ Return'),
        ),
        const PopupMenuItem(
          value: NodeType.breakStatement,
          child: Text('🛑 Break'),
        ),
        const PopupMenuItem(
          value: NodeType.continueStatement,
          child: Text('⏭️ Continue'),
        ),
        const PopupMenuItem(value: NodeType.comment, child: Text('💬 Comment')),
      ],
    ).then((value) {
      if (value != null) {
        setState(() {
          final newStatement = NodeFactory.createStatement(value);
          block.statements.insert(index, newStatement);
          newStatement.parent = block;
        });
      }
    });
  }

  void _handleNodeDrop(
    Statement node,
    int originalIndex,
    Statement targetNode,
    int targetIndex,
  ) {
    // Implementation will be handled by parent
    widget.onNodeMoved(node, targetIndex);
  }

  void _deleteStatement(Statement node, int depth) {
    setState(() {
      if (depth == 0) {
        // Top-level statement
        widget.statements.remove(node);
      } else {
        // Nested statement - find parent and remove from it
        final parent = node.parent;
        if (parent is Block) {
          parent.statements.remove(node);
        } else if (parent is IfStatement) {
          if (parent.thenBranch == node) {
            // Can't delete the then branch, replace with empty block
            parent.thenBranch = Block([]);
          } else if (parent.elseBranch == node) {
            parent.elseBranch = null;
          }
        } else if (parent is WhileStatement && parent.body == node) {
          // Replace with empty block
          parent.body = Block([]);
        } else if (parent is ForStatement && parent.body == node) {
          // Replace with empty block
          parent.body = Block([]);
        } else if (parent is ForEachStatement && parent.body == node) {
          // Replace with empty block
          parent.body = Block([]);
        } else if (parent is FunctionDeclaration && parent.body == node) {
          // Replace with empty block
          parent.body = Block([]);
        } else if (parent is TestCaseStatement && parent.body == node) {
          // Replace with empty block
          parent.body = Block([]);
        } else if (parent is SwitchCase && parent.body == node) {
          // Replace with empty block
          parent.body = Block([]);
        }
      }
    });
  }

  void _handleDropIntoBlock(
    Statement node,
    int originalIndex,
    Block block,
    int position,
  ) {
    setState(() {
      // Remove from original position
      widget.statements.removeAt(originalIndex);
      // Add to block
      block.statements.insert(position, node);
      node.parent = block;
    });
  }

  bool _canExpand(Statement node) {
    return node is Block ||
        node is IfStatement ||
        node is WhileStatement ||
        node is ForStatement ||
        node is ForEachStatement ||
        node is FunctionDeclaration ||
        node is TestCaseStatement ||
        node is SwitchStatement;
  }

  bool _isDescendant(Statement ancestor, Statement? node) {
    if (node == null) return false;
    var current = node.parent;
    while (current != null) {
      if (current == ancestor) return true;
      current = current.parent;
    }
    return false;
  }

  Color _getNodeColor(Statement node) {
    if (node is VariableDeclaration) return AppColors.nodeVariable;
    if (node is InputStatement || node is OutputStatement) {
      return AppColors.nodeIO;
    }
    if (node is IfStatement ||
        node is WhileStatement ||
        node is ForStatement ||
        node is ForEachStatement) {
      return AppColors.nodeControl;
    }
    if (node is FunctionDeclaration) return AppColors.nodeFunction;
    if (node is CommentStatement) return AppColors.nodeComment;
    if (node is TestCaseStatement) return AppColors.nodeTest;
    return AppColors.primary;
  }

  String? _getNodeSubtitle(Statement node) {
    if (node is VariableDeclaration) {
      return node.type.name;
    }
    if (node is Block) {
      return '${node.statements.length} statements';
    }
    if (node is IfStatement) {
      return node.elseBranch != null ? 'with else' : 'no else';
    }
    if (node is FunctionDeclaration) {
      return '${node.parameters.length} params → ${node.returnType.name}';
    }
    return null;
  }
}

class _NodeDragData {
  final Statement node;
  final int originalIndex;

  _NodeDragData({required this.node, required this.originalIndex});
}
