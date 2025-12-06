/// Expression slot widget - accepts dropped expression nodes
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';
import 'expression_node_widget.dart';

/// Widget that represents a slot where an expression can be dropped
class ExpressionSlotWidget extends StatefulWidget {
  final Expression? expression;
  final Function(Expression) onExpressionChanged;
  final Function()? onExpressionRemoved;
  final String label;
  final List<String> availableVariables;
  final List<String> availableFunctions;
  final DWType? expectedType;
  final bool allowEmpty;

  const ExpressionSlotWidget({
    super.key,
    this.expression,
    required this.onExpressionChanged,
    this.onExpressionRemoved,
    required this.label,
    this.availableVariables = const [],
    this.availableFunctions = const [],
    this.expectedType,
    this.allowEmpty = false,
  });

  @override
  State<ExpressionSlotWidget> createState() => _ExpressionSlotWidgetState();
}

class _ExpressionSlotWidgetState extends State<ExpressionSlotWidget> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            if (widget.expectedType != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Text(
                  widget.expectedType!.name,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            if (widget.expression != null) ...[
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.swap_horiz,
                  size: 16,
                  color: AppColors.primary,
                ),
                tooltip: 'Change expression type',
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'literal',
                    child: Text('📊 Literal'),
                  ),
                  const PopupMenuItem(
                    value: 'variable',
                    child: Text('📌 Variable'),
                  ),
                  const PopupMenuItem(
                    value: 'binary',
                    child: Text('➕ Binary Op'),
                  ),
                  const PopupMenuItem(
                    value: 'unary',
                    child: Text('✴️ Unary Op'),
                  ),
                  const PopupMenuItem(
                    value: 'call',
                    child: Text('📞 Function Call'),
                  ),
                  const PopupMenuItem(
                    value: 'index',
                    child: Text('🔢 Index Access'),
                  ),
                  const PopupMenuItem(
                    value: 'member',
                    child: Text('🔗 Member Access'),
                  ),
                  const PopupMenuItem(
                    value: 'assignment',
                    child: Text('📝 Assignment'),
                  ),
                  const PopupMenuItem(value: 'array', child: Text('📚 Array')),
                  const PopupMenuItem(
                    value: 'conditional',
                    child: Text('❓ Ternary'),
                  ),
                  const PopupMenuItem(value: 'cast', child: Text('🔄 Cast')),
                ],
                onSelected: (value) {
                  Expression newExpr = _createExpressionOfType(
                    value,
                    widget.expectedType ?? widget.expression!.type,
                  );
                  widget.onExpressionChanged(newExpr);
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        DragTarget<Expression>(
          onWillAcceptWithDetails: (details) {
            setState(() => _isHovering = true);
            // Check type compatibility if expectedType is set
            if (widget.expectedType != null) {
              return _isTypeCompatible(details.data.type, widget.expectedType!);
            }
            return true;
          },
          onLeave: (_) {
            setState(() => _isHovering = false);
          },
          onAcceptWithDetails: (details) {
            setState(() => _isHovering = false);
            widget.onExpressionChanged(details.data);
          },
          builder: (context, candidateData, rejectedData) {
            if (widget.expression != null) {
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.2),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ExpressionNodeWidget(
                  expression: widget.expression!,
                  onChanged: widget.onExpressionChanged,
                  availableVariables: widget.availableVariables,
                  availableFunctions: widget.availableFunctions,
                  onRemove: widget.onExpressionRemoved,
                  showRemoveButton:
                      widget.allowEmpty && widget.onExpressionRemoved != null,
                ),
              );
            }

            // Empty slot - show drop zone
            return _buildEmptySlot(candidateData.isNotEmpty);
          },
        ),
        if (widget.expression == null) ...[
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: () => _showNewExpressionMenu(context),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('New Expression'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ],
      ],
    );
  }

  void _showNewExpressionMenu(BuildContext context) {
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
        const PopupMenuItem(value: 'literal', child: Text('📊 Literal')),
        const PopupMenuItem(value: 'variable', child: Text('📌 Variable')),
        const PopupMenuItem(value: 'binary', child: Text('➕ Binary Op')),
        const PopupMenuItem(value: 'unary', child: Text('✴️ Unary Op')),
        const PopupMenuItem(value: 'call', child: Text('📞 Function Call')),
        const PopupMenuItem(value: 'index', child: Text('🔢 Index Access')),
        const PopupMenuItem(value: 'member', child: Text('🔗 Member Access')),
        const PopupMenuItem(value: 'assignment', child: Text('📝 Assignment')),
        const PopupMenuItem(value: 'array', child: Text('📚 Array')),
        const PopupMenuItem(value: 'conditional', child: Text('❓ Ternary')),
        const PopupMenuItem(value: 'cast', child: Text('🔄 Cast')),
      ],
    ).then((value) {
      if (value != null) {
        final type = widget.expectedType ?? DWTypes.int32;
        Expression newExpr = _createExpressionOfType(value, type);
        widget.onExpressionChanged(newExpr);
      }
    });
  }

  Expression _createExpressionOfType(String type, DWType dwType) {
    switch (type) {
      case 'literal':
        return LiteralExpression(value: 0, type: dwType);
      case 'variable':
        return VariableExpression(
          variableName: widget.availableVariables.isNotEmpty
              ? widget.availableVariables.first
              : 'var',
          type: dwType,
        );
      case 'binary':
        return BinaryExpression(
          left: LiteralExpression(value: 0, type: dwType),
          operator: BinaryOperator.add,
          right: LiteralExpression(value: 0, type: dwType),
          type: dwType,
        );
      case 'unary':
        return UnaryExpression(
          operator: UnaryOperator.negate,
          operand: LiteralExpression(value: 0, type: dwType),
          type: dwType,
        );
      case 'call':
        return CallExpression(
          functionName: widget.availableFunctions.isNotEmpty
              ? widget.availableFunctions.first
              : 'func',
          arguments: [],
          type: dwType,
        );
      case 'index':
        final indexResultType = (dwType as VectorType).elementType;
        final arrayType = dwType;
        return IndexExpression(
          array: VariableExpression(variableName: 'arr', type: arrayType),
          index: LiteralExpression(value: 0, type: DWTypes.int32),
          type: indexResultType,
        );
      case 'member':
        return MemberExpression(
          object: VariableExpression(variableName: 'obj', type: dwType),
          memberName: 'member',
          type: dwType,
        );
      case 'assignment':
        return AssignmentExpression(
          target: VariableExpression(variableName: 'var', type: dwType),
          value: LiteralExpression(value: 0, type: dwType),
          type: dwType,
        );
      case 'array':
        // dwType is already the target array/vector type, don't wrap it again
        print('Creating ArrayLiteralExpression with type: ${dwType.name}');
        final arrayExpr = ArrayLiteralExpression(elements: [], type: dwType);
        print('Created ArrayLiteralExpression, checking its type:');
        print('  arrayExpr.type: ${arrayExpr.type.name}');
        print('  arrayExpr.type runtimeType: ${arrayExpr.type.runtimeType}');
        if (arrayExpr.type is VectorType) {
          print(
            '  elementType: ${(arrayExpr.type as VectorType).elementType.name}',
          );
          print(
            '  elementType runtimeType: ${(arrayExpr.type as VectorType).elementType.runtimeType}',
          );
          if ((arrayExpr.type as VectorType).elementType is VectorType) {
            print('  ERROR: elementType is ALSO a VectorType!');
            print(
              '    nested elementType: ${((arrayExpr.type as VectorType).elementType as VectorType).elementType.name}',
            );
          }
        }
        print('===============================');
        return arrayExpr;
      case 'conditional':
        return ConditionalExpression(
          condition: LiteralExpression(value: true, type: DWTypes.bool_),
          trueExpression: LiteralExpression(value: 1, type: dwType),
          falseExpression: LiteralExpression(value: 0, type: dwType),
          type: dwType,
        );
      case 'cast':
        return CastExpression(
          expression: LiteralExpression(value: 0, type: dwType),
          targetType: dwType,
        );
      default:
        return LiteralExpression(value: 0, type: dwType);
    }
  }

  Widget _buildEmptySlot(bool isHovering) {
    final showHover = isHovering || _isHovering;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: showHover
            ? AppColors.primary.withOpacity(0.1)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: showHover ? AppColors.primary : AppColors.border,
          width: showHover ? 2 : 1,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            showHover ? Icons.add_circle : Icons.add_circle_outline,
            size: 20,
            color: showHover ? AppColors.primary : AppColors.textTertiary,
          ),
          const SizedBox(width: 8),
          Text(
            showHover ? 'Drop expression here' : 'Empty - drag expression',
            style: TextStyle(
              fontSize: 12,
              color: showHover ? AppColors.primary : AppColors.textTertiary,
              fontWeight: showHover ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  bool _isTypeCompatible(DWType actualType, DWType expectedType) {
    // Exact match
    if (actualType.name == expectedType.name) return true;

    // Numeric type conversions (implicit)
    final numericTypes = [
      'int32',
      'int64',
      'uint32',
      'uint64',
      'float',
      'double',
    ];
    if (numericTypes.contains(actualType.name) &&
        numericTypes.contains(expectedType.name)) {
      return true;
    }

    // Any type accepts any expression
    if (expectedType.name == 'any' || actualType.name == 'any') return true;

    // Void type accepts anything (for statements)
    if (expectedType.name == 'void') return true;

    return false;
  }
}

/// Widget that shows a palette of expression types that can be created
class ExpressionPaletteWidget extends StatelessWidget {
  final Function(Expression) onExpressionCreated;
  final List<String> availableVariables;
  final List<String> availableFunctions;

  const ExpressionPaletteWidget({
    super.key,
    required this.onExpressionCreated,
    this.availableVariables = const [],
    this.availableFunctions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Expression Palette',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildPaletteButton(
                '📊 Literal',
                () => LiteralExpression(value: 0, type: DWTypes.int32),
              ),
              _buildPaletteButton(
                '📌 Variable',
                () => VariableExpression(
                  variableName: availableVariables.isNotEmpty
                      ? availableVariables.first
                      : 'var',
                  type: DWTypes.int32,
                ),
              ),
              _buildPaletteButton(
                '➕ Binary',
                () => BinaryExpression(
                  left: LiteralExpression(value: 0, type: DWTypes.int32),
                  operator: BinaryOperator.add,
                  right: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                ),
              ),
              _buildPaletteButton(
                '✴️ Unary',
                () => UnaryExpression(
                  operator: UnaryOperator.negate,
                  operand: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                ),
              ),
              _buildPaletteButton(
                '📞 Call',
                () => CallExpression(
                  functionName: availableFunctions.isNotEmpty
                      ? availableFunctions.first
                      : 'func',
                  arguments: [],
                  type: DWTypes.void_,
                ),
              ),
              _buildPaletteButton(
                '🔢 Index',
                () => IndexExpression(
                  array: VariableExpression(
                    variableName: 'arr',
                    type: VectorType(DWTypes.int32),
                  ),
                  index: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                ),
              ),
              _buildPaletteButton(
                '🔗 Member',
                () => MemberExpression(
                  object: VariableExpression(
                    variableName: 'obj',
                    type: DWTypes.int32,
                  ),
                  memberName: 'size',
                  type: DWTypes.int32,
                ),
              ),
              _buildPaletteButton(
                '📝 Assign',
                () => AssignmentExpression(
                  target: VariableExpression(
                    variableName: 'var',
                    type: DWTypes.int32,
                  ),
                  value: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                ),
              ),
              _buildPaletteButton(
                '❓ Ternary',
                () => ConditionalExpression(
                  condition: LiteralExpression(
                    value: true,
                    type: DWTypes.bool_,
                  ),
                  trueExpression: LiteralExpression(
                    value: 1,
                    type: DWTypes.int32,
                  ),
                  falseExpression: LiteralExpression(
                    value: 0,
                    type: DWTypes.int32,
                  ),
                  type: DWTypes.int32,
                ),
              ),
              _buildPaletteButton(
                '📚 Array',
                () => ArrayLiteralExpression(
                  elements: [],
                  type: VectorType(DWTypes.int32),
                ),
              ),
              _buildPaletteButton(
                '🔄 Cast',
                () => CastExpression(
                  expression: LiteralExpression(value: 0, type: DWTypes.int32),
                  targetType: DWTypes.float,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaletteButton(String label, Expression Function() createExpr) {
    return Draggable<Expression>(
      data: createExpr(),
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: _buildButton(label)),
      child: _buildButton(label),
      onDragCompleted: () {
        onExpressionCreated(createExpr());
      },
    );
  }

  Widget _buildButton(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
