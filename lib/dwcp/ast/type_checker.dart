/// Type checker for validating expression types
library;

import 'base.dart';
import 'types.dart';
import 'builtin_types.dart';
import 'builtin_methods.dart';
import 'expression.dart';

/// Result of type checking an expression
class TypeCheckResult {
  final DWType actualType;
  final List<TypeValidationError> errors;
  final List<TypeValidationWarning> warnings;

  const TypeCheckResult({
    required this.actualType,
    this.errors = const [],
    this.warnings = const [],
  });

  bool get isValid => errors.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
}

/// Type validation error
class TypeValidationError {
  final String message;
  final Expression expression;
  final DWType expectedType;
  final DWType actualType;

  const TypeValidationError({
    required this.message,
    required this.expression,
    required this.expectedType,
    required this.actualType,
  });

  @override
  String toString() =>
      'Type Error: $message\n  Expected: ${expectedType.name}\n  Got: ${actualType.name}';
}

/// Type validation warning
class TypeValidationWarning {
  final String message;
  final Expression expression;

  const TypeValidationWarning({
    required this.message,
    required this.expression,
  });

  @override
  String toString() => 'Type Warning: $message';
}

/// Type checker for expressions
class ExpressionTypeChecker {
  /// Initialize builtin methods registry if not already done
  static bool _initialized = false;

  static void _ensureInitialized() {
    if (!_initialized) {
      BuiltinMethodRegistry.initialize();
      _initialized = true;
    }
  }

  /// Check if expression type matches expected type
  static TypeCheckResult checkExpression(
    Expression expression,
    DWType? expectedType, {
    Map<String, DWType>? variableTypes,
    Map<String, FunctionSignature>? functionSignatures,
  }) {
    _ensureInitialized();

    final errors = <TypeValidationError>[];
    final warnings = <TypeValidationWarning>[];

    final actualType = _inferExpressionType(
      expression,
      variableTypes ?? {},
      functionSignatures ?? {},
      errors,
      warnings,
    );

    // Check compatibility if expectedType is provided
    if (expectedType != null && !_isTypeCompatible(actualType, expectedType)) {
      errors.add(
        TypeValidationError(
          message:
              'Expression type mismatch in ${expression.runtimeType.toString().replaceAll('Expression', '')}',
          expression: expression,
          expectedType: expectedType,
          actualType: actualType,
        ),
      );
    }

    return TypeCheckResult(
      actualType: actualType,
      errors: errors,
      warnings: warnings,
    );
  }

  /// Infer the type of an expression
  static DWType _inferExpressionType(
    Expression expression,
    Map<String, DWType> variableTypes,
    Map<String, FunctionSignature> functionSignatures,
    List<TypeValidationError> errors,
    List<TypeValidationWarning> warnings,
  ) {
    if (expression is LiteralExpression) {
      return expression.type;
    } else if (expression is VariableExpression) {
      final varType = variableTypes[expression.variableName];
      if (varType == null) {
        warnings.add(
          TypeValidationWarning(
            message: 'Variable "${expression.variableName}" not found in scope',
            expression: expression,
          ),
        );
        return expression.type; // Use declared type as fallback
      }
      // Check if variable type matches expression type
      if (!_isTypeCompatible(varType, expression.type)) {
        errors.add(
          TypeValidationError(
            message: 'Variable "${expression.variableName}" type mismatch',
            expression: expression,
            expectedType: expression.type,
            actualType: varType,
          ),
        );
      }
      return varType;
    } else if (expression is BinaryExpression) {
      final leftType = _inferExpressionType(
        expression.left,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );
      final rightType = _inferExpressionType(
        expression.right,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      // Check operand compatibility
      if (!_isTypeCompatible(leftType, rightType)) {
        warnings.add(
          TypeValidationWarning(
            message:
                'Binary operation with incompatible types: ${leftType.name} ${expression.operator.symbol} ${rightType.name}',
            expression: expression,
          ),
        );
      }

      // Return type based on operator
      if (_isComparisonOperator(expression.operator)) {
        return DWTypes.bool_;
      } else if (_isLogicalOperator(expression.operator)) {
        return DWTypes.bool_;
      } else {
        // Arithmetic operators - return the "wider" type
        return _getWiderType(leftType, rightType);
      }
    } else if (expression is UnaryExpression) {
      final operandType = _inferExpressionType(
        expression.operand,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      // Logical NOT returns bool
      if (expression.operator == UnaryOperator.logicalNot) {
        return DWTypes.bool_;
      }

      return operandType;
    } else if (expression is CallExpression) {
      // Check if this is a method call (CallExpression on a MemberExpression is handled below)
      // This handles regular function calls
      final signature = functionSignatures[expression.functionName];

      // Also check builtin functions (needs argument types, so we'll skip for now or infer them)
      // For now, we'll just check if it's a known builtin by name
      final argTypes = expression.arguments
          .map(
            (arg) => _inferExpressionType(
              arg,
              variableTypes,
              functionSignatures,
              errors,
              warnings,
            ),
          )
          .toList();

      final builtinFunc = BuiltinFunctions.findFunction(
        expression.functionName,
        argTypes,
      );

      if (signature == null && builtinFunc == null) {
        warnings.add(
          TypeValidationWarning(
            message: 'Function "${expression.functionName}" not found',
            expression: expression,
          ),
        );
        return expression.type;
      }

      final effectiveSignature =
          signature ??
          FunctionSignature(
            name: builtinFunc!.name,
            returnType: builtinFunc.returnType,
            parameterTypes: builtinFunc.parameters.map((p) => p.type).toList(),
          );

      // Check argument count
      if (expression.arguments.length !=
          effectiveSignature.parameterTypes.length) {
        errors.add(
          TypeValidationError(
            message:
                'Function "${expression.functionName}" expects ${effectiveSignature.parameterTypes.length} arguments, got ${expression.arguments.length}',
            expression: expression,
            expectedType: effectiveSignature.returnType,
            actualType: expression.type,
          ),
        );
      }

      // Check argument types
      for (
        var i = 0;
        i < expression.arguments.length &&
            i < effectiveSignature.parameterTypes.length;
        i++
      ) {
        final argType = _inferExpressionType(
          expression.arguments[i],
          variableTypes,
          functionSignatures,
          errors,
          warnings,
        );
        final expectedParamType = effectiveSignature.parameterTypes[i];

        if (!_isTypeCompatible(argType, expectedParamType)) {
          errors.add(
            TypeValidationError(
              message:
                  'Argument $i type mismatch in call to "${expression.functionName}"',
              expression: expression.arguments[i],
              expectedType: expectedParamType,
              actualType: argType,
            ),
          );
        }
      }

      return effectiveSignature.returnType;
    } else if (expression is MemberExpression) {
      // Infer the object type
      final objectType = _inferExpressionType(
        expression.object,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      // Check if this is a builtin method access
      final methods = BuiltinMethodRegistry.getMethodsForType(objectType);
      final method = methods
          .where((m) => m.name == expression.memberName)
          .firstOrNull;

      if (method != null) {
        // This is a known builtin method
        return method.returnType;
      }

      // Check if it's a field access (e.g., pair.first, pair.second)
      if (objectType is PairType) {
        if (expression.memberName == 'first') {
          return objectType.firstType;
        } else if (expression.memberName == 'second') {
          return objectType.secondType;
        }
      }

      // Otherwise, fall back to the declared type
      // (could be struct/class member, which we don't fully support yet)
      return expression.type;
    } else if (expression is IndexExpression) {
      final arrayType = _inferExpressionType(
        expression.array,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );
      final indexType = _inferExpressionType(
        expression.index,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      // Index must be integer
      if (!_isIntegerType(indexType)) {
        errors.add(
          TypeValidationError(
            message: 'Array index must be integer type',
            expression: expression.index,
            expectedType: DWTypes.int32,
            actualType: indexType,
          ),
        );
      }

      // Extract element type from array
      if (arrayType is VectorType) {
        return arrayType.elementType;
      } else if (arrayType is ArrayType) {
        return arrayType.elementType;
      }

      return expression.type;
    } else if (expression is MemberExpression) {
      // Member access type checking would require struct/class definitions
      return expression.type;
    } else if (expression is AssignmentExpression) {
      final targetType = _inferExpressionType(
        expression.target,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );
      final valueType = _inferExpressionType(
        expression.value,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      if (!_isTypeCompatible(valueType, targetType)) {
        errors.add(
          TypeValidationError(
            message: 'Assignment type mismatch',
            expression: expression,
            expectedType: targetType,
            actualType: valueType,
          ),
        );
      }

      return targetType;
    } else if (expression is ConditionalExpression) {
      final condType = _inferExpressionType(
        expression.condition,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );
      final trueType = _inferExpressionType(
        expression.trueExpression,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );
      final falseType = _inferExpressionType(
        expression.falseExpression,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      // Condition must be boolean
      if (condType.name != 'bool') {
        errors.add(
          TypeValidationError(
            message: 'Ternary condition must be boolean',
            expression: expression.condition,
            expectedType: DWTypes.bool_,
            actualType: condType,
          ),
        );
      }

      // True and false branches should have compatible types
      if (!_isTypeCompatible(trueType, falseType)) {
        warnings.add(
          TypeValidationWarning(
            message:
                'Ternary branches have incompatible types: ${trueType.name} vs ${falseType.name}',
            expression: expression,
          ),
        );
      }

      return _getWiderType(trueType, falseType);
    } else if (expression is ArrayLiteralExpression) {
      if (expression.elements.isEmpty) {
        return expression.type;
      }

      // Check all elements have compatible types
      final firstType = _inferExpressionType(
        expression.elements[0],
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      for (var i = 1; i < expression.elements.length; i++) {
        final elemType = _inferExpressionType(
          expression.elements[i],
          variableTypes,
          functionSignatures,
          errors,
          warnings,
        );

        if (!_isTypeCompatible(elemType, firstType)) {
          warnings.add(
            TypeValidationWarning(
              message:
                  'Array element $i has incompatible type: ${elemType.name} vs ${firstType.name}',
              expression: expression.elements[i],
            ),
          );
        }
      }

      return expression.type;
    } else if (expression is CastExpression) {
      final exprType = _inferExpressionType(
        expression.expression,
        variableTypes,
        functionSignatures,
        errors,
        warnings,
      );

      // Warn about potentially unsafe casts
      if (!_isSafeCast(exprType, expression.targetType)) {
        warnings.add(
          TypeValidationWarning(
            message:
                'Potentially unsafe cast from ${exprType.name} to ${expression.targetType.name}',
            expression: expression,
          ),
        );
      }

      return expression.targetType;
    }

    return expression.type;
  }

  /// Check if two types are compatible
  static bool _isTypeCompatible(DWType actual, DWType expected) {
    // Exact match
    if (actual.name == expected.name) return true;

    // Numeric compatibility
    if (_isNumericType(actual) && _isNumericType(expected)) {
      return true;
    }

    // Use built-in compatibility check
    return actual.isCompatibleWith(expected);
  }

  /// Check if type is numeric
  static bool _isNumericType(DWType type) {
    return type is PrimitiveType &&
        (type.name.contains('int') ||
            type.name.contains('float') ||
            type.name.contains('double') ||
            type.name == 'long');
  }

  /// Check if type is integer
  static bool _isIntegerType(DWType type) {
    return type is PrimitiveType &&
        (type.name.contains('int') || type.name == 'long');
  }

  /// Check if operator is comparison
  static bool _isComparisonOperator(BinaryOperator op) {
    return op == BinaryOperator.equal ||
        op == BinaryOperator.notEqual ||
        op == BinaryOperator.lessThan ||
        op == BinaryOperator.lessThanOrEqual ||
        op == BinaryOperator.greaterThan ||
        op == BinaryOperator.greaterThanOrEqual;
  }

  /// Check if operator is logical
  static bool _isLogicalOperator(BinaryOperator op) {
    return op == BinaryOperator.logicalAnd || op == BinaryOperator.logicalOr;
  }

  /// Get wider type for binary operations
  static DWType _getWiderType(DWType left, DWType right) {
    if (left.name == 'double' || right.name == 'double') {
      return DWTypes.double_;
    }
    if (left.name == 'float' || right.name == 'float') {
      return DWTypes.float;
    }
    if (left.name == 'long' ||
        left.name == 'int64' ||
        right.name == 'long' ||
        right.name == 'int64') {
      return DWTypes.int64;
    }
    return left;
  }

  /// Check if cast is safe
  static bool _isSafeCast(DWType from, DWType to) {
    // Numeric widening is safe
    if (_isNumericType(from) && _isNumericType(to)) {
      final numericOrder = ['int32', 'int64', 'float', 'double'];
      final fromIdx = numericOrder.indexOf(from.name);
      final toIdx = numericOrder.indexOf(to.name);
      if (fromIdx != -1 && toIdx != -1 && fromIdx <= toIdx) {
        return true;
      }
    }

    return from.isCompatibleWith(to);
  }
}

/// Function signature for type checking
class FunctionSignature {
  final String name;
  final DWType returnType;
  final List<DWType> parameterTypes;

  const FunctionSignature({
    required this.name,
    required this.returnType,
    required this.parameterTypes,
  });
}
