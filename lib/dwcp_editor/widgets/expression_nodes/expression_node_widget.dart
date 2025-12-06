/// Expression node widget - displays expressions as stackable, draggable nodes
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';
import 'expression_slot_widget.dart';

/// Widget that displays an expression as a draggable node that can be stacked
class ExpressionNodeWidget extends StatelessWidget {
  final Expression expression;
  final Function(Expression) onChanged;
  final List<String> availableVariables;
  final List<String> availableFunctions;
  final VoidCallback? onRemove;
  final bool showRemoveButton;

  const ExpressionNodeWidget({
    super.key,
    required this.expression,
    required this.onChanged,
    this.availableVariables = const [],
    this.availableFunctions = const [],
    this.onRemove,
    this.showRemoveButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Draggable<Expression>(
      data: expression,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(maxWidth: 300),
          decoration: BoxDecoration(
            color: _getExpressionColor().withOpacity(0.95),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_getExpressionIcon(), style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                _getExpressionTypeName(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _buildNodeCard()),
      child: _buildNodeCard(),
    );
  }

  Widget _buildNodeCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getExpressionColor(),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getExpressionColor().withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: _buildExpressionContent(),
    );
  }

  Widget _buildExpressionContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(_getExpressionIcon(), style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Expanded(child: _buildExpressionEditor()),
            if (showRemoveButton && onRemove != null) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onRemove,
                color: Colors.white.withOpacity(0.8),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildExpressionEditor() {
    if (expression is LiteralExpression) {
      return _buildLiteralEditor(expression as LiteralExpression);
    } else if (expression is VariableExpression) {
      return _buildVariableEditor(expression as VariableExpression);
    } else if (expression is BinaryExpression) {
      return _buildBinaryEditor(expression as BinaryExpression);
    } else if (expression is UnaryExpression) {
      return _buildUnaryEditor(expression as UnaryExpression);
    } else if (expression is CallExpression) {
      return _buildCallEditor(expression as CallExpression);
    } else if (expression is IndexExpression) {
      return _buildIndexEditor(expression as IndexExpression);
    } else if (expression is MemberExpression) {
      return _buildMemberEditor(expression as MemberExpression);
    } else if (expression is AssignmentExpression) {
      return _buildAssignmentEditor(expression as AssignmentExpression);
    } else if (expression is ConditionalExpression) {
      return _buildConditionalEditor(expression as ConditionalExpression);
    } else if (expression is ArrayLiteralExpression) {
      return _buildArrayLiteralEditor(expression as ArrayLiteralExpression);
    } else if (expression is CastExpression) {
      return _buildCastEditor(expression as CastExpression);
    }
    return Text(
      expression.runtimeType.toString(),
      style: const TextStyle(fontSize: 12, color: Colors.white),
    );
  }

  Widget _buildLiteralEditor(LiteralExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Literal',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: TextEditingController(text: expr.value.toString())
            ..selection = TextSelection.collapsed(
              offset: expr.value.toString().length,
            ),
          style: const TextStyle(fontSize: 14, color: Colors.white),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            filled: true,
            fillColor: Colors.black.withOpacity(0.2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) {
            if (expr.type.name.contains('int')) {
              expr.value = int.tryParse(value) ?? 0;
            } else if (expr.type.name.contains('float') ||
                expr.type.name.contains('double')) {
              expr.value = double.tryParse(value) ?? 0.0;
            } else if (expr.type.name == 'bool') {
              expr.value = value.toLowerCase() == 'true';
            } else {
              expr.value = value;
            }
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Widget _buildVariableEditor(VariableExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Variable',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 4),
        if (availableVariables.isEmpty)
          TextField(
            controller: TextEditingController(text: expr.variableName)
              ..selection = TextSelection.collapsed(
                offset: expr.variableName.length,
              ),
            style: const TextStyle(fontSize: 14, color: Colors.white),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              filled: true,
              fillColor: Colors.black.withOpacity(0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              expr.variableName = value;
              onChanged(expr);
            },
          )
        else
          DropdownButtonFormField<String>(
            value: availableVariables.contains(expr.variableName)
                ? expr.variableName
                : null,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              filled: true,
              fillColor: Colors.black.withOpacity(0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
            ),
            dropdownColor: _getExpressionColor().withOpacity(0.95),
            style: const TextStyle(fontSize: 14, color: Colors.white),
            items: availableVariables.map((varName) {
              return DropdownMenuItem(value: varName, child: Text(varName));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                expr.variableName = value;
                onChanged(expr);
              }
            },
            hint: const Text(
              'Select variable',
              style: TextStyle(color: Colors.white70),
            ),
          ),
      ],
    );
  }

  Widget _buildBinaryEditor(BinaryExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Binary Op',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            DropdownButton<BinaryOperator>(
              value: expr.operator,
              isDense: true,
              underline: const SizedBox(),
              dropdownColor: _getExpressionColor().withOpacity(0.95),
              style: const TextStyle(fontSize: 14, color: Colors.white),
              items: BinaryOperator.values.map((op) {
                return DropdownMenuItem(value: op, child: Text(op.symbol));
              }).toList(),
              onChanged: (op) {
                if (op != null) {
                  expr.operator = op;
                  onChanged(expr);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExpressionSlotWidget(
          label: 'Left',
          expression: expr.left,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.left = newExpr;
            onChanged(expr);
          },
        ),
        const SizedBox(height: 4),
        ExpressionSlotWidget(
          label: 'Right',
          expression: expr.right,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.right = newExpr;
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Widget _buildUnaryEditor(UnaryExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Unary Op',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            Text(
              expr.operator.symbol,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExpressionSlotWidget(
          label: 'Operand',
          expression: expr.operand,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.operand = newExpr;
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Widget _buildCallEditor(CallExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Function Call',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 4),
        if (availableFunctions.isEmpty)
          TextField(
            controller: TextEditingController(text: expr.functionName)
              ..selection = TextSelection.collapsed(
                offset: expr.functionName.length,
              ),
            style: const TextStyle(fontSize: 14, color: Colors.white),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              filled: true,
              fillColor: Colors.black.withOpacity(0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              expr.functionName = value;
              onChanged(expr);
            },
          )
        else
          DropdownButtonFormField<String>(
            value: availableFunctions.contains(expr.functionName)
                ? expr.functionName
                : null,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              filled: true,
              fillColor: Colors.black.withOpacity(0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
            ),
            dropdownColor: _getExpressionColor().withOpacity(0.95),
            style: const TextStyle(fontSize: 14, color: Colors.white),
            items: availableFunctions.map((funcName) {
              return DropdownMenuItem(value: funcName, child: Text(funcName));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                expr.functionName = value;
                onChanged(expr);
              }
            },
            hint: const Text(
              'Select function',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              'Arguments (${expr.arguments.length})',
              style: const TextStyle(fontSize: 10, color: Colors.white70),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                expr.arguments.add(
                  LiteralExpression(value: 0, type: expr.type),
                );
                onChanged(expr);
              },
              color: Colors.white70,
            ),
          ],
        ),
        ...expr.arguments.asMap().entries.map((entry) {
          final idx = entry.key;
          final arg = entry.value;
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: ExpressionSlotWidget(
              label: 'arg$idx',
              expression: arg,
              availableVariables: availableVariables,
              availableFunctions: availableFunctions,
              allowEmpty: true,
              onExpressionChanged: (newExpr) {
                expr.arguments[idx] = newExpr;
                onChanged(expr);
              },
              onExpressionRemoved: () {
                expr.arguments.removeAt(idx);
                onChanged(expr);
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildIndexEditor(IndexExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Array Access',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 8),
        ExpressionSlotWidget(
          label: 'Array',
          expression: expr.array,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.array = newExpr;
            onChanged(expr);
          },
        ),
        const SizedBox(height: 4),
        ExpressionSlotWidget(
          label: 'Index',
          expression: expr.index,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.index = newExpr;
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Widget _buildMemberEditor(MemberExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Member Access',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 8),
        ExpressionSlotWidget(
          label: 'Object',
          expression: expr.object,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.object = newExpr;
            onChanged(expr);
          },
        ),
        const SizedBox(height: 4),
        TextField(
          controller: TextEditingController(text: expr.memberName)
            ..selection = TextSelection.collapsed(
              offset: expr.memberName.length,
            ),
          style: const TextStyle(fontSize: 14, color: Colors.white),
          decoration: InputDecoration(
            isDense: true,
            labelText: 'Member',
            labelStyle: const TextStyle(fontSize: 10, color: Colors.white70),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            filled: true,
            fillColor: Colors.black.withOpacity(0.2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) {
            expr.memberName = value;
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Widget _buildAssignmentEditor(AssignmentExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Assignment',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            Text(
              expr.operator.symbol,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExpressionSlotWidget(
          label: 'Target',
          expression: expr.target,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.target = newExpr;
            onChanged(expr);
          },
        ),
        const SizedBox(height: 4),
        ExpressionSlotWidget(
          label: 'Value',
          expression: expr.value,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.value = newExpr;
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Widget _buildConditionalEditor(ConditionalExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ternary (? :)',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 8),
        ExpressionSlotWidget(
          label: 'Condition',
          expression: expr.condition,
          expectedType: DWTypes.bool_,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.condition = newExpr;
            onChanged(expr);
          },
        ),
        const SizedBox(height: 4),
        ExpressionSlotWidget(
          label: 'If True',
          expression: expr.trueExpression,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.trueExpression = newExpr;
            onChanged(expr);
          },
        ),
        const SizedBox(height: 4),
        ExpressionSlotWidget(
          label: 'If False',
          expression: expr.falseExpression,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.falseExpression = newExpr;
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Widget _buildArrayLiteralEditor(ArrayLiteralExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Array Literal',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add, size: 16),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                // Extract element type from the array/vector type
                final elementType = expr.type is VectorType
                    ? (expr.type as VectorType).elementType
                    : expr.type is ArrayType
                    ? (expr.type as ArrayType).elementType
                    : DWTypes.int32;
                expr.elements.add(
                  LiteralExpression(value: 0, type: elementType),
                );
                onChanged(expr);
              },
              color: Colors.white70,
            ),
          ],
        ),
        if (expr.elements.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Empty array - click + to add elements',
              style: TextStyle(fontSize: 10, color: Colors.white60),
            ),
          )
        else
          ...expr.elements.asMap().entries.map((entry) {
            final idx = entry.key;
            final elem = entry.value;
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: ExpressionSlotWidget(
                label: '[$idx]',
                expression: elem,
                availableVariables: availableVariables,
                availableFunctions: availableFunctions,
                allowEmpty: true,
                onExpressionChanged: (newExpr) {
                  expr.elements[idx] = newExpr;
                  onChanged(expr);
                },
                onExpressionRemoved: () {
                  expr.elements.removeAt(idx);
                  onChanged(expr);
                },
              ),
            );
          }),
      ],
    );
  }

  Widget _buildCastEditor(CastExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Cast',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            Text(
              '(${expr.targetType.name})',
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExpressionSlotWidget(
          label: 'Expression',
          expression: expr.expression,
          availableVariables: availableVariables,
          availableFunctions: availableFunctions,
          onExpressionChanged: (newExpr) {
            expr.expression = newExpr;
            onChanged(expr);
          },
        ),
      ],
    );
  }

  Color _getExpressionColor() {
    if (expression is LiteralExpression) {
      return const Color(0xFF8B5CF6); // Purple
    } else if (expression is VariableExpression) {
      return const Color(0xFF3B82F6); // Blue
    } else if (expression is BinaryExpression) {
      return const Color(0xFFEC4899); // Pink
    } else if (expression is UnaryExpression) {
      return const Color(0xFFF59E0B); // Amber
    } else if (expression is CallExpression) {
      return const Color(0xFF10B981); // Green
    } else if (expression is IndexExpression) {
      return const Color(0xFF06B6D4); // Cyan
    } else if (expression is MemberExpression) {
      return const Color(0xFF6366F1); // Indigo
    } else if (expression is AssignmentExpression) {
      return const Color(0xFFEF4444); // Red
    } else if (expression is ConditionalExpression) {
      return const Color(0xFFF97316); // Orange
    } else if (expression is ArrayLiteralExpression) {
      return const Color(0xFF14B8A6); // Teal
    } else if (expression is CastExpression) {
      return const Color(0xFFA855F7); // Purple-500
    }
    return AppColors.primary;
  }

  String _getExpressionIcon() {
    if (expression is LiteralExpression) return '📊';
    if (expression is VariableExpression) return '📌';
    if (expression is BinaryExpression) return '➕';
    if (expression is UnaryExpression) return '✴️';
    if (expression is CallExpression) return '📞';
    if (expression is IndexExpression) return '🔢';
    if (expression is MemberExpression) return '🔗';
    if (expression is AssignmentExpression) return '📝';
    if (expression is ConditionalExpression) return '❓';
    if (expression is ArrayLiteralExpression) return '📚';
    if (expression is CastExpression) return '🔄';
    return '•';
  }

  String _getExpressionTypeName() {
    if (expression is LiteralExpression) return 'Literal';
    if (expression is VariableExpression) return 'Variable';
    if (expression is BinaryExpression) return 'Binary';
    if (expression is UnaryExpression) return 'Unary';
    if (expression is CallExpression) return 'Call';
    if (expression is IndexExpression) return 'Index';
    if (expression is MemberExpression) return 'Member';
    if (expression is AssignmentExpression) return 'Assignment';
    if (expression is ConditionalExpression) return 'Ternary';
    if (expression is ArrayLiteralExpression) return 'Array';
    if (expression is CastExpression) return 'Cast';
    return 'Expression';
  }
}
