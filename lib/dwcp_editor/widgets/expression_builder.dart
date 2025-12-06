/// Expression Builder Widget for DWCP Editor
///
/// Provides a comprehensive UI for creating and editing expressions visually
library;

import 'package:flutter/material.dart';
import '../../dwcp/dwcp.dart';
import '../theme/app_colors.dart';

/// Main expression builder dialog
class ExpressionBuilder extends StatefulWidget {
  final Expression? initialExpression;
  final String title;
  final List<String> availableVariables;
  final List<FunctionDeclaration> availableFunctions;

  const ExpressionBuilder({
    super.key,
    this.initialExpression,
    this.title = 'Build Expression',
    this.availableVariables = const [],
    this.availableFunctions = const [],
  });

  @override
  State<ExpressionBuilder> createState() => _ExpressionBuilderState();

  /// Show expression builder dialog
  static Future<Expression?> show(
    BuildContext context, {
    Expression? initialExpression,
    String title = 'Build Expression',
    List<String> availableVariables = const [],
    List<FunctionDeclaration> availableFunctions = const [],
  }) {
    return showDialog<Expression>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 700),
          child: ExpressionBuilder(
            initialExpression: initialExpression,
            title: title,
            availableVariables: availableVariables,
            availableFunctions: availableFunctions,
          ),
        ),
      ),
    );
  }
}

class _ExpressionBuilderState extends State<ExpressionBuilder> {
  late Expression _currentExpression;
  final _literalController = TextEditingController();
  final _variableController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentExpression =
        widget.initialExpression ??
        LiteralExpression(value: 0, type: DWTypes.int32);
  }

  @override
  void dispose() {
    _literalController.dispose();
    _variableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Row(
            children: [
              // Expression type palette
              SizedBox(width: 250, child: _buildTypePalette()),
              const VerticalDivider(width: 1),
              // Expression editor
              Expanded(child: _buildEditor()),
            ],
          ),
        ),
        _buildFooter(),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.construction, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          _buildExpressionTypeChip(),
        ],
      ),
    );
  }

  Widget _buildExpressionTypeChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Text(
        _currentExpression.type.name,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildTypePalette() {
    return Container(
      color: AppColors.background,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          _buildPaletteSection('Basic', [
            _PaletteItem('Literal', Icons.filter_1, () {
              setState(() {
                _currentExpression = LiteralExpression(
                  value: 0,
                  type: DWTypes.int32,
                );
              });
            }),
            _PaletteItem('Variable', Icons.abc, () {
              setState(() {
                _currentExpression = VariableExpression(
                  variableName: 'variable',
                  type: DWTypes.int32,
                );
              });
            }),
          ]),
          const SizedBox(height: 12),
          _buildPaletteSection('Operations', [
            _PaletteItem('Binary Operation', Icons.calculate, () {
              setState(() {
                _currentExpression = BinaryExpression(
                  left: LiteralExpression(value: 0, type: DWTypes.int32),
                  operator: BinaryOperator.add,
                  right: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                );
              });
            }),
            _PaletteItem('Unary Operation', Icons.remove, () {
              setState(() {
                _currentExpression = UnaryExpression(
                  operator: UnaryOperator.negate,
                  operand: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                );
              });
            }),
          ]),
          const SizedBox(height: 12),
          _buildPaletteSection('Advanced', [
            _PaletteItem('Function Call', Icons.functions, () {
              setState(() {
                _currentExpression = CallExpression(
                  functionName: 'function',
                  arguments: [],
                  type: DWTypes.int32,
                );
              });
            }),
            _PaletteItem('Array Access', Icons.list, () {
              setState(() {
                _currentExpression = IndexExpression(
                  array: VariableExpression(
                    variableName: 'array',
                    type: DWTypes.arrayOf(DWTypes.int32),
                  ),
                  index: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                );
              });
            }),
            _PaletteItem('Assignment', Icons.arrow_forward, () {
              setState(() {
                _currentExpression = AssignmentExpression(
                  target: VariableExpression(
                    variableName: 'variable',
                    type: DWTypes.int32,
                  ),
                  value: LiteralExpression(value: 0, type: DWTypes.int32),
                  type: DWTypes.int32,
                );
              });
            }),
            _PaletteItem('Array Literal', Icons.data_array, () {
              setState(() {
                _currentExpression = ArrayLiteralExpression(
                  elements: [],
                  type: VectorType(DWTypes.int32),
                );
              });
            }),
            _PaletteItem('Conditional', Icons.question_mark, () {
              setState(() {
                _currentExpression = ConditionalExpression(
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
                );
              });
            }),
          ]),
        ],
      ),
    );
  }

  Widget _buildPaletteSection(String title, List<_PaletteItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        ...items.map((item) => _buildPaletteButton(item)),
      ],
    );
  }

  Widget _buildPaletteButton(_PaletteItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              children: [
                Icon(item.icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditor() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildExpressionPreview(),
            const SizedBox(height: 24),
            _buildExpressionEditor(),
          ],
        ),
      ),
    );
  }

  Widget _buildExpressionPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Expression Preview',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currentExpression.toString(),
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'monospace',
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpressionEditor() {
    if (_currentExpression is LiteralExpression) {
      return _buildLiteralEditor(_currentExpression as LiteralExpression);
    } else if (_currentExpression is VariableExpression) {
      return _buildVariableEditor(_currentExpression as VariableExpression);
    } else if (_currentExpression is BinaryExpression) {
      return _buildBinaryEditor(_currentExpression as BinaryExpression);
    } else if (_currentExpression is UnaryExpression) {
      return _buildUnaryEditor(_currentExpression as UnaryExpression);
    } else if (_currentExpression is CallExpression) {
      return _buildCallEditor(_currentExpression as CallExpression);
    } else if (_currentExpression is IndexExpression) {
      return _buildIndexEditor(_currentExpression as IndexExpression);
    } else if (_currentExpression is AssignmentExpression) {
      return _buildAssignmentEditor(_currentExpression as AssignmentExpression);
    } else if (_currentExpression is ArrayLiteralExpression) {
      return _buildArrayLiteralEditor(
        _currentExpression as ArrayLiteralExpression,
      );
    } else if (_currentExpression is ConditionalExpression) {
      return _buildConditionalEditor(
        _currentExpression as ConditionalExpression,
      );
    }
    return const Text('Unknown expression type');
  }

  Widget _buildLiteralEditor(LiteralExpression expr) {
    _literalController.text = expr.value.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Literal Value'),
        TextField(
          controller: _literalController,
          decoration: _inputDecoration('Enter value'),
          onChanged: (value) {
            setState(() {
              if (expr.type == DWTypes.int32 || expr.type == DWTypes.int64) {
                expr.value = int.tryParse(value) ?? 0;
              } else if (expr.type == DWTypes.float ||
                  expr.type == DWTypes.double_) {
                expr.value = double.tryParse(value) ?? 0.0;
              } else if (expr.type == DWTypes.bool_) {
                expr.value = value.toLowerCase() == 'true';
              } else if (expr.type == DWTypes.string) {
                expr.value = value;
              }
            });
          },
        ),
        const SizedBox(height: 16),
        _buildLabel('Type'),
        _buildTypeDropdown(expr.type, (newType) {
          setState(() {
            expr.type = newType;
            // Convert value to match type
            if (newType == DWTypes.int32 || newType == DWTypes.int64) {
              expr.value = 0;
            } else if (newType == DWTypes.float || newType == DWTypes.double_) {
              expr.value = 0.0;
            } else if (newType == DWTypes.bool_) {
              expr.value = false;
            } else if (newType == DWTypes.string) {
              expr.value = '';
            }
          });
        }),
      ],
    );
  }

  Widget _buildVariableEditor(VariableExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Variable Name'),
        if (widget.availableVariables.isNotEmpty)
          DropdownButtonFormField<String>(
            value: widget.availableVariables.contains(expr.variableName)
                ? expr.variableName
                : null,
            decoration: _inputDecoration('Select variable'),
            items: widget.availableVariables.map((name) {
              return DropdownMenuItem(value: name, child: Text(name));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  expr.variableName = value;
                });
              }
            },
          )
        else
          TextField(
            controller: TextEditingController(text: expr.variableName),
            decoration: _inputDecoration('Enter variable name'),
            onChanged: (value) {
              setState(() {
                expr.variableName = value;
              });
            },
          ),
        const SizedBox(height: 16),
        _buildLabel('Type'),
        _buildTypeDropdown(expr.type, (newType) {
          setState(() {
            expr.type = newType;
          });
        }),
      ],
    );
  }

  Widget _buildBinaryEditor(BinaryExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Operator'),
        DropdownButtonFormField<BinaryOperator>(
          value: expr.operator,
          decoration: _inputDecoration('Select operator'),
          items: BinaryOperator.values.map((op) {
            return DropdownMenuItem(
              value: op,
              child: Text('${op.symbol} (${op.name})'),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                expr.operator = value;
              });
            }
          },
        ),
        const SizedBox(height: 16),
        _buildLabel('Left Operand'),
        _buildNestedExpressionButton(expr.left, (newExpr) {
          setState(() {
            expr.left = newExpr;
          });
        }),
        const SizedBox(height: 16),
        _buildLabel('Right Operand'),
        _buildNestedExpressionButton(expr.right, (newExpr) {
          setState(() {
            expr.right = newExpr;
          });
        }),
        const SizedBox(height: 16),
        _buildLabel('Result Type'),
        _buildTypeDropdown(expr.type, (newType) {
          setState(() {
            expr.type = newType;
          });
        }),
      ],
    );
  }

  Widget _buildUnaryEditor(UnaryExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Operator'),
        DropdownButtonFormField<UnaryOperator>(
          value: expr.operator,
          decoration: _inputDecoration('Select operator'),
          items: UnaryOperator.values.map((op) {
            return DropdownMenuItem(
              value: op,
              child: Text('${op.symbol} (${op.name})'),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                expr.operator = value;
              });
            }
          },
        ),
        const SizedBox(height: 16),
        _buildLabel('Operand'),
        _buildNestedExpressionButton(expr.operand, (newExpr) {
          setState(() {
            expr.operand = newExpr;
          });
        }),
        const SizedBox(height: 16),
        _buildLabel('Result Type'),
        _buildTypeDropdown(expr.type, (newType) {
          setState(() {
            expr.type = newType;
          });
        }),
      ],
    );
  }

  Widget _buildCallEditor(CallExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Function Name'),
        TextField(
          controller: TextEditingController(text: expr.functionName),
          decoration: _inputDecoration('Enter function name'),
          onChanged: (value) {
            setState(() {
              expr.functionName = value;
            });
          },
        ),
        const SizedBox(height: 8),
        _buildBuiltinMethodHints(expr),
        const SizedBox(height: 16),
        _buildLabel('Arguments (${expr.arguments.length})'),
        ...List.generate(expr.arguments.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: _buildNestedExpressionButton(expr.arguments[index], (
                    newExpr,
                  ) {
                    setState(() {
                      expr.arguments[index] = newExpr;
                    });
                  }),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  onPressed: () {
                    setState(() {
                      expr.arguments.removeAt(index);
                    });
                  },
                ),
              ],
            ),
          );
        }),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              expr.arguments.add(
                LiteralExpression(value: 0, type: DWTypes.int32),
              );
            });
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Argument'),
        ),
      ],
    );
  }

  Widget _buildBuiltinMethodHints(CallExpression expr) {
    // Common builtin methods for competitive programming
    final commonMethods = [
      {'name': 'push_back', 'desc': 'Add element to vector'},
      {'name': 'pop_back', 'desc': 'Remove last element'},
      {'name': 'size', 'desc': 'Get size of container'},
      {'name': 'empty', 'desc': 'Check if empty'},
      {'name': 'clear', 'desc': 'Remove all elements'},
      {'name': 'front', 'desc': 'Get first element'},
      {'name': 'back', 'desc': 'Get last element'},
      {'name': 'insert', 'desc': 'Insert element'},
      {'name': 'erase', 'desc': 'Remove element'},
      {'name': 'find', 'desc': 'Find element'},
      {'name': 'sort', 'desc': 'Sort container'},
      {'name': 'reverse', 'desc': 'Reverse container'},
      {'name': 'max', 'desc': 'Get maximum value'},
      {'name': 'min', 'desc': 'Get minimum value'},
      {'name': 'abs', 'desc': 'Absolute value'},
      {'name': 'sqrt', 'desc': 'Square root'},
      {'name': 'pow', 'desc': 'Power function'},
      {'name': 'gcd', 'desc': 'Greatest common divisor'},
      {'name': 'lcm', 'desc': 'Least common multiple'},
    ];

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.backgroundDark,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Common Methods:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: commonMethods.take(8).map((method) {
              return InkWell(
                onTap: () {
                  setState(() {
                    expr.functionName = method['name'] as String;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: expr.functionName == method['name']
                        ? AppColors.primary
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: expr.functionName == method['name']
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    method['name'] as String,
                    style: TextStyle(
                      fontSize: 10,
                      color: expr.functionName == method['name']
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildIndexEditor(IndexExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Array'),
        _buildNestedExpressionButton(expr.array, (newExpr) {
          setState(() {
            expr.array = newExpr;
          });
        }),
        const SizedBox(height: 16),
        _buildLabel('Index'),
        _buildNestedExpressionButton(expr.index, (newExpr) {
          setState(() {
            expr.index = newExpr;
          });
        }),
      ],
    );
  }

  Widget _buildAssignmentEditor(AssignmentExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Target'),
        _buildNestedExpressionButton(expr.target, (newExpr) {
          setState(() {
            expr.target = newExpr;
          });
        }),
        const SizedBox(height: 16),
        _buildLabel('Value'),
        _buildNestedExpressionButton(expr.value, (newExpr) {
          setState(() {
            expr.value = newExpr;
          });
        }),
      ],
    );
  }

  Widget _buildArrayLiteralEditor(ArrayLiteralExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Elements (${expr.elements.length})'),
        ...List.generate(expr.elements.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: _buildNestedExpressionButton(expr.elements[index], (
                    newExpr,
                  ) {
                    setState(() {
                      expr.elements[index] = newExpr;
                    });
                  }),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  onPressed: () {
                    setState(() {
                      expr.elements.removeAt(index);
                    });
                  },
                ),
              ],
            ),
          );
        }),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              // Extract element type from the array/vector type
              final elementType = expr.type is VectorType
                  ? (expr.type as VectorType).elementType
                  : expr.type is ArrayType
                  ? (expr.type as ArrayType).elementType
                  : DWTypes.int32;
              expr.elements.add(LiteralExpression(value: 0, type: elementType));
            });
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Element'),
        ),
      ],
    );
  }

  Widget _buildConditionalEditor(ConditionalExpression expr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Condition'),
        _buildNestedExpressionButton(expr.condition, (newExpr) {
          setState(() {
            expr.condition = newExpr;
          });
        }),
        const SizedBox(height: 16),
        _buildLabel('True Value'),
        _buildNestedExpressionButton(expr.trueExpression, (newExpr) {
          setState(() {
            expr.trueExpression = newExpr;
          });
        }),
        const SizedBox(height: 16),
        _buildLabel('False Value'),
        _buildNestedExpressionButton(expr.falseExpression, (newExpr) {
          setState(() {
            expr.falseExpression = newExpr;
          });
        }),
      ],
    );
  }

  Widget _buildNestedExpressionButton(
    Expression expr,
    Function(Expression) onChanged,
  ) {
    return OutlinedButton(
      onPressed: () async {
        final result = await ExpressionBuilder.show(
          context,
          initialExpression: expr,
          availableVariables: widget.availableVariables,
          availableFunctions: widget.availableFunctions,
        );
        if (result != null) {
          onChanged(result);
        }
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.all(12),
        alignment: Alignment.centerLeft,
      ),
      child: Row(
        children: [
          const Icon(Icons.edit, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              expr.toString(),
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      border: const OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Widget _buildTypeDropdown(DWType currentType, Function(DWType) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _getTypeCategory(currentType),
          decoration: _inputDecoration('Type Category'),
          items: const [
            DropdownMenuItem(
              value: 'primitive',
              child: Text('Primitive Types'),
            ),
            DropdownMenuItem(value: 'array', child: Text('Arrays')),
            DropdownMenuItem(
              value: 'collection',
              child: Text('Collections (vector, set, map)'),
            ),
          ],
          onChanged: (value) {
            // Category changed, show types in that category
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<DWType>(
          value: currentType,
          decoration: _inputDecoration('Select type'),
          items: _getTypesForDisplay(currentType).map((type) {
            return DropdownMenuItem<DWType>(
              value: type,
              child: Text(type.name),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ],
    );
  }

  String _getTypeCategory(DWType type) {
    if (type is VectorType ||
        type is SetType ||
        type is MapType ||
        type is PriorityQueueType ||
        type is StackType ||
        type is QueueType) {
      return 'collection';
    } else if (type is ArrayType) {
      return 'array';
    } else {
      return 'primitive';
    }
  }

  List<DWType> _getTypesForDisplay(DWType currentType) {
    final types = <DWType>[
      // Primitive types
      DWTypes.int32,
      DWTypes.int64,
      DWTypes.float,
      DWTypes.double_,
      DWTypes.bool_,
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
      // Stacks and Queues
      StackType(DWTypes.int32),
      QueueType(DWTypes.int32),
      PriorityQueueType(DWTypes.int32),
    ];

    // Always include current type if it's not in the list
    if (!types.any((t) => t.name == currentType.name)) {
      types.add(currentType);
    }

    return types;
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop(_currentExpression);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}

class _PaletteItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  _PaletteItem(this.label, this.icon, this.onTap);
}
