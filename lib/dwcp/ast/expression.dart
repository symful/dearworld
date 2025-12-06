/// Expression node types for DWCP
///
/// This module contains all expression types used in the AST.
/// Each expression is completely detachable and modifiable.
library;

import 'package:dearworld/dwcp/ast/builtin_types.dart';

import 'base.dart';
import 'types.dart';

/// Literal value expression (constants)
class LiteralExpression extends Expression {
  dynamic value;

  LiteralExpression({
    required this.value,
    required super.type,
    super.id,
    super.metadata,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  LiteralExpression clone() {
    return LiteralExpression(
      value: value,
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isConstant => true;

  @override
  String toString() => 'Literal($value: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'LiteralExpression',
      'id': id,
      'metadata': metadata,
      'value': value,
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate that value matches type
    if (type is PrimitiveType) {
      final typeName = type.name;
      if (typeName.contains('int') && value is! int) {
        errors.add(
          ValidationError(
            message:
                'Literal value type mismatch: expected integer, got ${value.runtimeType}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      } else if (typeName.contains('float') || typeName.contains('double')) {
        if (value is! num) {
          errors.add(
            ValidationError(
              message:
                  'Literal value type mismatch: expected number, got ${value.runtimeType}',
              nodeId: nodeId,
              severity: ValidationSeverity.error,
            ),
          );
        }
      } else if (typeName == 'bool' && value is! bool) {
        errors.add(
          ValidationError(
            message:
                'Literal value type mismatch: expected boolean, got ${value.runtimeType}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      } else if (typeName == 'string' && value is! String) {
        errors.add(
          ValidationError(
            message:
                'Literal value type mismatch: expected string, got ${value.runtimeType}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    }

    return errors;
  }
}

/// Variable reference expression
class VariableExpression extends Expression {
  String variableName;

  VariableExpression({
    required this.variableName,
    required super.type,
    super.id,
    super.metadata,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  VariableExpression clone() {
    return VariableExpression(
      variableName: variableName,
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() => 'Variable($variableName: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'VariableExpression',
      'id': id,
      'metadata': metadata,
      'variableName': variableName,
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check if variable name is empty
    if (variableName.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Variable name cannot be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Check if variable name is valid identifier
    if (!RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(variableName)) {
      errors.add(
        ValidationError(
          message: 'Variable name "$variableName" is not a valid identifier',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    return errors;
  }
}

/// Binary operation expression (e.g., a + b, a * b)
class BinaryExpression extends Expression {
  Expression left;
  BinaryOperator operator;
  Expression right;

  BinaryExpression({
    required this.left,
    required this.operator,
    required this.right,
    required super.type,
    super.id,
    super.metadata,
  }) {
    left.parent = this;
    right.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  BinaryExpression clone() {
    return BinaryExpression(
      left: left.clone(),
      operator: operator,
      right: right.clone(),
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isConstant => left.isConstant && right.isConstant;

  @override
  bool get hasSideEffects => left.hasSideEffects || right.hasSideEffects;

  @override
  String toString() => 'Binary($left ${operator.symbol} $right: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'BinaryExpression',
      'id': id,
      'metadata': metadata,
      'left': left.toJson(),
      'operator': operator.name,
      'right': right.toJson(),
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate operands
    errors.addAll(left.validate());
    errors.addAll(right.validate());

    // Type checking based on operator
    if (_isArithmeticOperator(operator)) {
      // Arithmetic operators require numeric types
      if (!_isNumericType(left.type)) {
        errors.add(
          ValidationError(
            message:
                'Left operand of ${operator.symbol} must be numeric, got ${left.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
      if (!_isNumericType(right.type)) {
        errors.add(
          ValidationError(
            message:
                'Right operand of ${operator.symbol} must be numeric, got ${right.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    } else if (_isComparisonOperator(operator)) {
      // Comparison operators require compatible types
      if (!left.type.isCompatibleWith(right.type) &&
          !right.type.isCompatibleWith(left.type)) {
        errors.add(
          ValidationError(
            message: 'Cannot compare ${left.type.name} with ${right.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    } else if (_isLogicalOperator(operator)) {
      // Logical operators require boolean types
      if (left.type.name != 'bool') {
        errors.add(
          ValidationError(
            message:
                'Left operand of ${operator.symbol} must be boolean, got ${left.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
      if (right.type.name != 'bool') {
        errors.add(
          ValidationError(
            message:
                'Right operand of ${operator.symbol} must be boolean, got ${right.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    }

    return errors;
  }

  bool _isArithmeticOperator(BinaryOperator op) {
    return op == BinaryOperator.add ||
        op == BinaryOperator.subtract ||
        op == BinaryOperator.multiply ||
        op == BinaryOperator.divide ||
        op == BinaryOperator.modulo;
  }

  bool _isComparisonOperator(BinaryOperator op) {
    return op == BinaryOperator.equal ||
        op == BinaryOperator.notEqual ||
        op == BinaryOperator.lessThan ||
        op == BinaryOperator.lessThanOrEqual ||
        op == BinaryOperator.greaterThan ||
        op == BinaryOperator.greaterThanOrEqual;
  }

  bool _isLogicalOperator(BinaryOperator op) {
    return op == BinaryOperator.logicalAnd || op == BinaryOperator.logicalOr;
  }

  bool _isNumericType(DWType type) {
    if (type is PrimitiveType) {
      return type.name.contains('int') ||
          type.name.contains('long') ||
          type.name.contains('float') ||
          type.name.contains('double');
    }
    return false;
  }
}

/// Unary operation expression (e.g., -x, !x, ++x)
class UnaryExpression extends Expression {
  UnaryOperator operator;
  Expression operand;
  bool isPrefix; // true for ++x, false for x++

  UnaryExpression({
    required this.operator,
    required this.operand,
    required super.type,
    this.isPrefix = true,
    super.id,
    super.metadata,
  }) {
    operand.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  UnaryExpression clone() {
    return UnaryExpression(
      operator: operator,
      operand: operand.clone(),
      type: type,
      isPrefix: isPrefix,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isConstant => operand.isConstant && !operator.hasSideEffects;

  @override
  bool get hasSideEffects => operator.hasSideEffects || operand.hasSideEffects;

  @override
  String toString() => isPrefix
      ? 'Unary(${operator.symbol}$operand: ${type.name})'
      : 'Unary($operand${operator.symbol}: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'UnaryExpression',
      'id': id,
      'metadata': metadata,
      'operator': operator.name,
      'operand': operand.toJson(),
      'isPrefix': isPrefix,
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate operand
    errors.addAll(operand.validate());

    // Type checking based on operator
    if (operator == UnaryOperator.negate || operator == UnaryOperator.plus) {
      // Negate requires numeric type
      if (!_isNumericType(operand.type)) {
        errors.add(
          ValidationError(
            message:
                'Unary ${operator.symbol} requires numeric type, got ${operand.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    } else if (operator == UnaryOperator.logicalNot) {
      // Logical NOT requires boolean type
      if (operand.type.name != 'bool') {
        errors.add(
          ValidationError(
            message:
                'Logical NOT requires boolean type, got ${operand.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    } else if (operator == UnaryOperator.increment ||
        operator == UnaryOperator.decrement) {
      // Increment/decrement requires numeric type
      if (!_isNumericType(operand.type)) {
        errors.add(
          ValidationError(
            message:
                '${operator.symbol} requires numeric type, got ${operand.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    }

    return errors;
  }

  bool _isNumericType(DWType type) {
    if (type is PrimitiveType) {
      return type.name.contains('int') ||
          type.name.contains('long') ||
          type.name.contains('float') ||
          type.name.contains('double');
    }
    return false;
  }
}

/// Function call expression
class CallExpression extends Expression {
  String functionName;
  List<Expression> arguments;

  CallExpression({
    required this.functionName,
    required this.arguments,
    required super.type,
    super.id,
    super.metadata,
  }) {
    for (var arg in arguments) {
      arg.parent = this;
    }
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  CallExpression clone() {
    return CallExpression(
      functionName: functionName,
      arguments: arguments.map((a) => a.clone()).toList(),
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get hasSideEffects => true; // Function calls typically have side effects

  @override
  String toString() =>
      'Call($functionName(${arguments.join(', ')}): ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'CallExpression',
      'id': id,
      'metadata': metadata,
      'functionName': functionName,
      'arguments': arguments.map((a) => a.toJson()).toList(),
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check function name
    if (functionName.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Function name cannot be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Validate all arguments
    for (final arg in arguments) {
      errors.addAll(arg.validate());
    }

    return errors;
  }
}

/// Array/Index access expression (e.g., arr[i])
class IndexExpression extends Expression {
  Expression array;
  Expression index;

  IndexExpression({
    required this.array,
    required this.index,
    required super.type,
    super.id,
    super.metadata,
  }) {
    array.parent = this;
    index.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  IndexExpression clone() {
    return IndexExpression(
      array: array.clone(),
      index: index.clone(),
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get hasSideEffects => array.hasSideEffects || index.hasSideEffects;

  @override
  String toString() => 'Index($array[$index]: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'IndexExpression',
      'id': id,
      'metadata': metadata,
      'array': array.toJson(),
      'index': index.toJson(),
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate array and index
    errors.addAll(array.validate());
    errors.addAll(index.validate());

    // Check if array is actually a vector or array type
    if (array.type is! VectorType && array.type is! ArrayType) {
      errors.add(
        ValidationError(
          message:
              'Index operation requires vector/array type, got ${array.type.name}',
          nodeId: nodeId,
        ),
      );
    }

    // Check if index is integer type
    if (!index.type.name.contains('int')) {
      errors.add(
        ValidationError(
          message: 'Array index must be integer type, got ${index.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    return errors;
  }
}

/// Member access expression (e.g., obj.field)
class MemberExpression extends Expression {
  Expression object;
  String memberName;

  MemberExpression({
    required this.object,
    required this.memberName,
    required super.type,
    super.id,
    super.metadata,
  }) {
    object.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  MemberExpression clone() {
    return MemberExpression(
      object: object.clone(),
      memberName: memberName,
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get hasSideEffects => object.hasSideEffects;

  @override
  String toString() => 'Member($object.$memberName: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'MemberExpression',
      'id': id,
      'metadata': metadata,
      'object': object.toJson(),
      'memberName': memberName,
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate object
    errors.addAll(object.validate());

    // Check member name
    if (memberName.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Member name cannot be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    return errors;
  }
}

/// Assignment expression (e.g., x = 5)
class AssignmentExpression extends Expression {
  Expression target;
  Expression value;
  AssignmentOperator operator;

  AssignmentExpression({
    required this.target,
    required this.value,
    this.operator = AssignmentOperator.assign,
    required super.type,
    super.id,
    super.metadata,
  }) {
    target.parent = this;
    value.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  AssignmentExpression clone() {
    return AssignmentExpression(
      target: target.clone(),
      value: value.clone(),
      operator: operator,
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get hasSideEffects => true;

  @override
  String toString() =>
      'Assign($target ${operator.symbol} $value: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'AssignmentExpression',
      'id': id,
      'metadata': metadata,
      'target': target.toJson(),
      'value': value.toJson(),
      'operator': operator.name,
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate target and value
    errors.addAll(target.validate());
    errors.addAll(value.validate());

    // Check if types are compatible
    if (!value.type.isCompatibleWith(target.type)) {
      errors.add(
        ValidationError(
          message: 'Cannot assign ${value.type.name} to ${target.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    return errors;
  }
}

/// Array literal expression (e.g., [1, 2, 3])
class ArrayLiteralExpression extends Expression {
  List<Expression> elements;

  ArrayLiteralExpression({
    required this.elements,
    required super.type,
    super.id,
    super.metadata,
  }) {
    for (var elem in elements) {
      elem.parent = this;
    }
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  ArrayLiteralExpression clone() {
    return ArrayLiteralExpression(
      elements: elements.map((e) => e.clone()).toList(),
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isConstant => elements.every((e) => e.isConstant);

  @override
  bool get hasSideEffects => elements.any((e) => e.hasSideEffects);

  @override
  String toString() => 'Array([${elements.join(', ')}]: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'ArrayLiteralExpression',
      'id': id,
      'metadata': metadata,
      'elements': elements.map((e) => e.toJson()).toList(),
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate all elements
    for (final elem in elements) {
      errors.addAll(elem.validate());
    }

    // Check if all elements have compatible types (if vector/array type is specified)
    if ((type is VectorType || type is ArrayType) && elements.isNotEmpty) {
      final elementType = type is VectorType
          ? (type as VectorType).elementType
          : (type as ArrayType).elementType;

      for (var i = 0; i < elements.length; i++) {
        if (!elements[i].type.isCompatibleWith(elementType)) {
          errors.add(
            ValidationError(
              message:
                  'Element $i has type ${elements[i].type.name}, expected ${elementType.name}',
              nodeId: nodeId,
            ),
          );
        }
      }
    }

    return errors;
  }
}

/// Ternary/Conditional expression (e.g., condition ? trueExpr : falseExpr)
class ConditionalExpression extends Expression {
  Expression condition;
  Expression trueExpression;
  Expression falseExpression;

  ConditionalExpression({
    required this.condition,
    required this.trueExpression,
    required this.falseExpression,
    required super.type,
    super.id,
    super.metadata,
  }) {
    condition.parent = this;
    trueExpression.parent = this;
    falseExpression.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  ConditionalExpression clone() {
    return ConditionalExpression(
      condition: condition.clone(),
      trueExpression: trueExpression.clone(),
      falseExpression: falseExpression.clone(),
      type: type,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isConstant =>
      condition.isConstant &&
      trueExpression.isConstant &&
      falseExpression.isConstant;

  @override
  bool get hasSideEffects =>
      condition.hasSideEffects ||
      trueExpression.hasSideEffects ||
      falseExpression.hasSideEffects;

  @override
  String toString() =>
      'Conditional($condition ? $trueExpression : $falseExpression: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'ConditionalExpression',
      'id': id,
      'metadata': metadata,
      'condition': condition.toJson(),
      'trueExpression': trueExpression.toJson(),
      'falseExpression': falseExpression.toJson(),
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate all sub-expressions
    errors.addAll(condition.validate());
    errors.addAll(trueExpression.validate());
    errors.addAll(falseExpression.validate());

    // Check if condition is boolean
    if (condition.type.name != 'bool') {
      errors.add(
        ValidationError(
          message:
              'Conditional condition must be boolean, got ${condition.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Check if both branches have compatible types
    if (!trueExpression.type.isCompatibleWith(falseExpression.type) &&
        !falseExpression.type.isCompatibleWith(trueExpression.type)) {
      errors.add(
        ValidationError(
          message:
              'Conditional branches have incompatible types: ${trueExpression.type.name} and ${falseExpression.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.warning,
        ),
      );
    }

    return errors;
  }
}

/// Cast expression for type conversion
class CastExpression extends Expression {
  Expression expression;
  DWType targetType;

  CastExpression({
    required this.expression,
    required this.targetType,
    super.id,
    super.metadata,
  }) : super(type: targetType) {
    expression.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpression(this);

  @override
  CastExpression clone() {
    return CastExpression(
      expression: expression.clone(),
      targetType: targetType,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isConstant => expression.isConstant;

  @override
  bool get hasSideEffects => expression.hasSideEffects;

  @override
  String toString() => 'Cast($expression as ${targetType.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'CastExpression',
      'id': id,
      'metadata': metadata,
      'expression': expression.toJson(),
      'targetType': targetType.toJson(),
      'exprType': type.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate expression
    errors.addAll(expression.validate());

    // Warn if casting between incompatible types
    if (!expression.type.canImplicitlyConvertTo(targetType)) {
      errors.add(
        ValidationError(
          message:
              'Explicit cast from ${expression.type.name} to ${targetType.name} may lose information',
          nodeId: nodeId,
          severity: ValidationSeverity.warning,
        ),
      );
    }

    return errors;
  }
}

/// Operators for binary expressions
enum BinaryOperator {
  // Arithmetic
  add('+'),
  subtract('-'),
  multiply('*'),
  divide('/'),
  modulo('%'),

  // Comparison
  equal('=='),
  notEqual('!='),
  lessThan('<'),
  lessThanOrEqual('<='),
  greaterThan('>'),
  greaterThanOrEqual('>='),

  // Logical
  logicalAnd('&&'),
  logicalOr('||'),

  // Bitwise
  bitwiseAnd('&'),
  bitwiseOr('|'),
  bitwiseXor('^'),
  leftShift('<<'),
  rightShift('>>'),

  // Special CP operations
  min('min'),
  max('max'),
  gcd('gcd'),
  lcm('lcm');

  final String symbol;
  const BinaryOperator(this.symbol);
}

/// Operators for unary expressions
enum UnaryOperator {
  // Arithmetic
  negate('-', hasSideEffects: false),
  plus('+', hasSideEffects: false),

  // Logical
  logicalNot('!', hasSideEffects: false),

  // Bitwise
  bitwiseNot('~', hasSideEffects: false),

  // Increment/Decrement
  increment('++', hasSideEffects: true),
  decrement('--', hasSideEffects: true);

  final String symbol;
  final bool hasSideEffects;

  const UnaryOperator(this.symbol, {required this.hasSideEffects});
}

/// Assignment operators
enum AssignmentOperator {
  assign('='),
  addAssign('+='),
  subtractAssign('-='),
  multiplyAssign('*='),
  divideAssign('/='),
  moduloAssign('%='),
  andAssign('&='),
  orAssign('|='),
  xorAssign('^='),
  leftShiftAssign('<<='),
  rightShiftAssign('>>=');

  final String symbol;
  const AssignmentOperator(this.symbol);
}
