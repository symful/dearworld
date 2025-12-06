import 'package:dearworld/dwcp/ast/base.dart';
import 'package:dearworld/dwcp/ast/expression.dart';
import 'package:dearworld/dwcp/ast/statement.dart';
import 'package:dearworld/dwcp/ast/types.dart';
import 'package:dearworld/dwcp/input/input_spec.dart';

/// Helper class to deserialize statements from JSON
class StatementSerializer {
  /// Deserialize a statement from JSON
  static Statement fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    final id = json['id'] as String?;
    final metadata = Map<String, dynamic>.from(json['metadata'] as Map? ?? {});

    switch (type) {
      case 'VariableDeclaration':
        return VariableDeclaration(
          name: json['name'] as String,
          type: DWTypes.fromJson(json['varType'] as Map<String, dynamic>),
          initializer: json['initializer'] != null
              ? ExpressionSerializer.fromJson(
                  json['initializer'] as Map<String, dynamic>,
                )
              : null,
          isConst: json['isConst'] as bool? ?? false,
          isMutable: json['isMutable'] as bool? ?? true,
          id: id,
          metadata: metadata,
        );

      case 'InputStatement':
        return InputStatement(
          variableName: json['variableName'] as String,
          type: DWTypes.fromJson(json['varType'] as Map<String, dynamic>),
          inputSpec: json['inputSpec'] != null
              ? InputFormatSerializer.fromJson(
                  json['inputSpec'] as Map<String, dynamic>,
                )
              : null,
          id: id,
          metadata: metadata,
        );

      case 'OutputStatement':
        return OutputStatement(
          value: ExpressionSerializer.fromJson(
            json['value'] as Map<String, dynamic>,
          ),
          newline: json['newline'] as bool? ?? true,
          id: id,
          metadata: metadata,
        );

      case 'ExpressionStatement':
        return ExpressionStatement(
          ExpressionSerializer.fromJson(
            json['expression'] as Map<String, dynamic>,
          ),
          id: id,
          metadata: metadata,
        );

      case 'Block':
        return Block(
          (json['statements'] as List)
              .map((s) => fromJson(s as Map<String, dynamic>))
              .toList(),
          id: id,
          metadata: metadata,
        );

      case 'IfStatement':
        return IfStatement(
          condition: ExpressionSerializer.fromJson(
            json['condition'] as Map<String, dynamic>,
          ),
          thenBranch: fromJson(json['thenBranch'] as Map<String, dynamic>),
          elseBranch: json['elseBranch'] != null
              ? fromJson(json['elseBranch'] as Map<String, dynamic>)
              : null,
          id: id,
          metadata: metadata,
        );

      case 'WhileStatement':
        return WhileStatement(
          condition: ExpressionSerializer.fromJson(
            json['condition'] as Map<String, dynamic>,
          ),
          body: fromJson(json['body'] as Map<String, dynamic>),
          id: id,
          metadata: metadata,
        );

      case 'ForStatement':
        return ForStatement(
          initializer: json['initializer'] != null
              ? fromJson(json['initializer'] as Map<String, dynamic>)
              : null,
          condition: json['condition'] != null
              ? ExpressionSerializer.fromJson(
                  json['condition'] as Map<String, dynamic>,
                )
              : null,
          increment: json['increment'] != null
              ? ExpressionSerializer.fromJson(
                  json['increment'] as Map<String, dynamic>,
                )
              : null,
          body: fromJson(json['body'] as Map<String, dynamic>),
          id: id,
          metadata: metadata,
        );

      case 'ForEachStatement':
        return ForEachStatement(
          variableName: json['variableName'] as String,
          variableType: DWTypes.fromJson(
            json['variableType'] as Map<String, dynamic>,
          ),
          iterable: ExpressionSerializer.fromJson(
            json['iterable'] as Map<String, dynamic>,
          ),
          body: fromJson(json['body'] as Map<String, dynamic>),
          id: id,
          metadata: metadata,
        );

      case 'ReturnStatement':
        return ReturnStatement(
          value: json['value'] != null
              ? ExpressionSerializer.fromJson(
                  json['value'] as Map<String, dynamic>,
                )
              : null,
          id: id,
          metadata: metadata,
        );

      case 'BreakStatement':
        return BreakStatement(
          label: json['label'] as String?,
          id: id,
          metadata: metadata,
        );

      case 'ContinueStatement':
        return ContinueStatement(
          label: json['label'] as String?,
          id: id,
          metadata: metadata,
        );

      case 'CommentStatement':
        return CommentStatement(
          text: json['text'] as String,
          isMultiline: json['isMultiline'] as bool? ?? false,
          id: id,
          metadata: metadata,
        );

      case 'TestCaseStatement':
        return TestCaseStatement(
          testCaseCount: json['testCaseCount'] != null
              ? ExpressionSerializer.fromJson(
                  json['testCaseCount'] as Map<String, dynamic>,
                )
              : null,
          testCaseVariable: json['testCaseVariable'] as String?,
          body: fromJson(json['body'] as Map<String, dynamic>),
          id: id,
          metadata: metadata,
        );

      default:
        // Fallback: create a comment with the unknown type
        return CommentStatement(
          text: 'Unknown statement type: $type',
          id: id,
          metadata: metadata,
        );
    }
  }
}

/// Helper class to deserialize expressions from JSON
class ExpressionSerializer {
  /// Deserialize an expression from JSON
  static Expression fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    final id = json['id'] as String?;
    final metadata = Map<String, dynamic>.from(json['metadata'] as Map? ?? {});
    final exprType = DWTypes.fromJson(json['exprType'] as Map<String, dynamic>);

    switch (type) {
      case 'LiteralExpression':
        return LiteralExpression(
          value: json['value'],
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'VariableExpression':
        return VariableExpression(
          variableName: json['variableName'] as String,
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'BinaryExpression':
        return BinaryExpression(
          left: fromJson(json['left'] as Map<String, dynamic>),
          operator: _parseBinaryOperator(json['operator'] as String),
          right: fromJson(json['right'] as Map<String, dynamic>),
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'UnaryExpression':
        return UnaryExpression(
          operator: _parseUnaryOperator(json['operator'] as String),
          operand: fromJson(json['operand'] as Map<String, dynamic>),
          type: exprType,
          isPrefix: json['isPrefix'] as bool? ?? true,
          id: id,
          metadata: metadata,
        );

      case 'CallExpression':
        return CallExpression(
          functionName: json['functionName'] as String,
          arguments: (json['arguments'] as List)
              .map((a) => fromJson(a as Map<String, dynamic>))
              .toList(),
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'IndexExpression':
        return IndexExpression(
          array: fromJson(json['array'] as Map<String, dynamic>),
          index: fromJson(json['index'] as Map<String, dynamic>),
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'MemberExpression':
        return MemberExpression(
          object: fromJson(json['object'] as Map<String, dynamic>),
          memberName: json['memberName'] as String,
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'AssignmentExpression':
        return AssignmentExpression(
          target: fromJson(json['target'] as Map<String, dynamic>),
          value: fromJson(json['value'] as Map<String, dynamic>),
          operator: _parseAssignmentOperator(json['operator'] as String),
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'ArrayLiteralExpression':
        return ArrayLiteralExpression(
          elements: (json['elements'] as List)
              .map((e) => fromJson(e as Map<String, dynamic>))
              .toList(),
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'ConditionalExpression':
        return ConditionalExpression(
          condition: fromJson(json['condition'] as Map<String, dynamic>),
          trueExpression: fromJson(
            json['trueExpression'] as Map<String, dynamic>,
          ),
          falseExpression: fromJson(
            json['falseExpression'] as Map<String, dynamic>,
          ),
          type: exprType,
          id: id,
          metadata: metadata,
        );

      case 'CastExpression':
        return CastExpression(
          expression: fromJson(json['expression'] as Map<String, dynamic>),
          targetType: DWTypes.fromJson(
            json['targetType'] as Map<String, dynamic>,
          ),
          id: id,
          metadata: metadata,
        );

      default:
        // Fallback: return a literal 0
        return LiteralExpression(
          value: 0,
          type: DWTypes.int32,
          id: id,
          metadata: metadata,
        );
    }
  }

  static BinaryOperator _parseBinaryOperator(String name) {
    return BinaryOperator.values.firstWhere(
      (op) => op.name == name,
      orElse: () => BinaryOperator.add,
    );
  }

  static UnaryOperator _parseUnaryOperator(String name) {
    return UnaryOperator.values.firstWhere(
      (op) => op.name == name,
      orElse: () => UnaryOperator.plus,
    );
  }

  static AssignmentOperator _parseAssignmentOperator(String name) {
    return AssignmentOperator.values.firstWhere(
      (op) => op.name == name,
      orElse: () => AssignmentOperator.assign,
    );
  }
}

/// Helper class to deserialize input formats from JSON
class InputFormatSerializer {
  static InputFormat fromJson(Map<String, dynamic> json) {
    final className = json['class'] as String;

    switch (className) {
      case 'SingleInput':
        return SingleInput(
          DWTypes.fromJson(json['type'] as Map<String, dynamic>),
        );

      case 'ArrayInputFormat':
        return ArrayInputFormat(
          elementType: DWTypes.fromJson(
            json['elementType'] as Map<String, dynamic>,
          ),
          size: _deserializeInputSize(json['size'] as Map<String, dynamic>),
          separator: _parseInputSeparator(json['separator'] as String),
        );

      case 'MatrixInputFormat':
        return MatrixInputFormat(
          elementType: DWTypes.fromJson(
            json['elementType'] as Map<String, dynamic>,
          ),
          rows: _deserializeInputSize(json['rows'] as Map<String, dynamic>),
          cols: _deserializeInputSize(json['cols'] as Map<String, dynamic>),
          separator: _parseInputSeparator(json['separator'] as String),
          rowByRow: json['rowByRow'] as bool? ?? true,
        );

      default:
        return SingleInput(DWTypes.int32);
    }
  }

  static InputSize _deserializeInputSize(Map<String, dynamic> json) {
    final className = json['class'] as String;
    switch (className) {
      case 'FixedSize':
        return FixedSize(json['value'] as int);
      case 'VariableSize':
        return VariableSize(json['variableName'] as String);
      case 'UnknownSize':
        return const UnknownSize();
      default:
        return const UnknownSize();
    }
  }

  static InputSeparator _parseInputSeparator(String name) {
    return InputSeparator.values.firstWhere(
      (sep) => sep.name == name,
      orElse: () => InputSeparator.space,
    );
  }
}
