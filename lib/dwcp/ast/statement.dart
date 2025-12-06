/// Statement node types for DWCP
///
/// This module contains all statement types used in the AST.
/// Each statement is completely detachable and modifiable.

import 'base.dart';
import 'types.dart';
import 'builtin_types.dart';
import '../input/input_spec.dart';

/// Variable declaration statement
class VariableDeclaration extends Statement {
  String name;
  DWType type;
  Expression? initializer;
  bool isConst;
  bool isMutable;

  VariableDeclaration({
    required this.name,
    required this.type,
    this.initializer,
    this.isConst = false,
    this.isMutable = true,
    super.id,
    super.metadata,
  }) {
    initializer?.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  VariableDeclaration clone() {
    return VariableDeclaration(
      name: name,
      type: type,
      initializer: initializer?.clone(),
      isConst: isConst,
      isMutable: isMutable,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() =>
      'VarDecl($name: ${type.name}${initializer != null ? ' = $initializer' : ''})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'VariableDeclaration',
      'id': id,
      'metadata': metadata,
      'name': name,
      'varType': type.toJson(),
      'initializer': initializer?.toJson(),
      'isConst': isConst,
      'isMutable': isMutable,
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check if name is empty
    if (name.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Variable name cannot be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Check if name is valid identifier
    if (!RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(name)) {
      errors.add(
        ValidationError(
          message: 'Variable name "$name" is not a valid identifier',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Validate initializer if present
    if (initializer != null) {
      errors.addAll(initializer!.validate());

      // Debug logging to trace type mismatch
      print('=== DEBUG VariableDeclaration "$name" ===');
      print('Variable type: ${type.name}');
      print('Variable type runtimeType: ${type.runtimeType}');
      if (type is VectorType) {
        print('  elementType: ${(type as VectorType).elementType.name}');
        print(
          '  elementType runtimeType: ${(type as VectorType).elementType.runtimeType}',
        );
      }
      print('Initializer type: ${initializer!.type.name}');
      print('Initializer runtimeType: ${initializer!.runtimeType}');
      print('Initializer.type runtimeType: ${initializer!.type.runtimeType}');
      if (initializer!.type is VectorType) {
        print(
          '  elementType: ${(initializer!.type as VectorType).elementType.name}',
        );
        print(
          '  elementType runtimeType: ${(initializer!.type as VectorType).elementType.runtimeType}',
        );
        if ((initializer!.type as VectorType).elementType is VectorType) {
          print('  elementType IS ALSO A VECTOR!');
          print(
            '    nested elementType: ${((initializer!.type as VectorType).elementType as VectorType).elementType.name}',
          );
        }
      }
      print('Compatible? ${initializer!.type.isCompatibleWith(type)}');
      print('===================================');

      // Check type compatibility
      if (!initializer!.type.isCompatibleWith(type)) {
        errors.add(
          ValidationError(
            message:
                'Initializer type ${initializer!.type.name} is not compatible with variable type ${type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    }

    return errors;
  }
}

/// If statement with optional else
class IfStatement extends Statement {
  Expression condition;
  Statement thenBranch;
  Statement? elseBranch;

  IfStatement({
    required this.condition,
    required this.thenBranch,
    this.elseBranch,
    super.id,
    super.metadata,
  }) {
    condition.parent = this;
    thenBranch.parent = this;
    elseBranch?.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  IfStatement clone() {
    return IfStatement(
      condition: condition.clone(),
      thenBranch: thenBranch.clone(),
      elseBranch: elseBranch?.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isControlFlow => true;

  @override
  bool get canFallThrough =>
      elseBranch == null ||
      thenBranch.canFallThrough ||
      (elseBranch?.canFallThrough ?? true);

  @override
  String toString() => 'If($condition)${elseBranch != null ? ' else' : ''}';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'IfStatement',
      'id': id,
      'metadata': metadata,
      'condition': condition.toJson(),
      'thenBranch': thenBranch.toJson(),
      'elseBranch': elseBranch?.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate condition
    errors.addAll(condition.validate());

    // Check if condition is boolean type
    if (condition.type.name != 'bool') {
      errors.add(
        ValidationError(
          message: 'If condition must be boolean, got ${condition.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Validate branches
    errors.addAll(thenBranch.validate());
    if (elseBranch != null) {
      errors.addAll(elseBranch!.validate());
    }

    return errors;
  }
}

/// While loop statement
class WhileStatement extends Statement {
  Expression condition;
  Statement body;

  WhileStatement({
    required this.condition,
    required this.body,
    super.id,
    super.metadata,
  }) {
    condition.parent = this;
    body.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  WhileStatement clone() {
    return WhileStatement(
      condition: condition.clone(),
      body: body.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isControlFlow => true;

  @override
  String toString() => 'While($condition)';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'WhileStatement',
      'id': id,
      'metadata': metadata,
      'condition': condition.toJson(),
      'body': body.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate condition
    errors.addAll(condition.validate());

    // Check if condition is boolean type
    if (condition.type.name != 'bool') {
      errors.add(
        ValidationError(
          message:
              'While condition must be boolean, got ${condition.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Validate body
    errors.addAll(body.validate());

    return errors;
  }
}

/// For loop statement (C-style)
class ForStatement extends Statement {
  Statement? initializer;
  Expression? condition;
  Expression? increment;
  Statement body;

  ForStatement({
    this.initializer,
    this.condition,
    this.increment,
    required this.body,
    super.id,
    super.metadata,
  }) {
    initializer?.parent = this;
    condition?.parent = this;
    increment?.parent = this;
    body.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  ForStatement clone() {
    return ForStatement(
      initializer: initializer?.clone(),
      condition: condition?.clone(),
      increment: increment?.clone(),
      body: body.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isControlFlow => true;

  @override
  String toString() => 'For($initializer; $condition; $increment)';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'ForStatement',
      'id': id,
      'metadata': metadata,
      'initializer': initializer?.toJson(),
      'condition': condition?.toJson(),
      'increment': increment?.toJson(),
      'body': body.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate initializer
    if (initializer != null) {
      errors.addAll(initializer!.validate());
    }

    // Validate condition
    if (condition != null) {
      errors.addAll(condition!.validate());

      // Check if condition is boolean type
      if (condition!.type.name != 'bool') {
        errors.add(
          ValidationError(
            message:
                'For condition must be boolean, got ${condition!.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    }

    // Validate increment
    if (increment != null) {
      errors.addAll(increment!.validate());
    }

    // Validate body
    errors.addAll(body.validate());

    return errors;
  }
}

/// For-each/range loop statement (for CP)
class ForEachStatement extends Statement {
  String variableName;
  DWType variableType;
  Expression iterable;
  Statement body;

  ForEachStatement({
    required this.variableName,
    required this.variableType,
    required this.iterable,
    required this.body,
    super.id,
    super.metadata,
  }) {
    iterable.parent = this;
    body.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  ForEachStatement clone() {
    return ForEachStatement(
      variableName: variableName,
      variableType: variableType,
      iterable: iterable.clone(),
      body: body.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isControlFlow => true;

  @override
  String toString() =>
      'ForEach($variableName: ${variableType.name} in $iterable)';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'ForEachStatement',
      'id': id,
      'metadata': metadata,
      'variableName': variableName,
      'variableType': variableType.toJson(),
      'iterable': iterable.toJson(),
      'body': body.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check variable name
    if (variableName.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Loop variable name cannot be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Validate iterable
    errors.addAll(iterable.validate());

    // Check if iterable is a collection type
    final isValidCollection =
        iterable.type is VectorType ||
        iterable.type is ArrayType ||
        iterable.type is SetType ||
        iterable.type is MultisetType ||
        iterable.type is DequeType ||
        iterable.type is MapType;

    if (!isValidCollection) {
      errors.add(
        ValidationError(
          message:
              'ForEach iterable must be a collection type (vector, set, deque, map), got ${iterable.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Validate body
    errors.addAll(body.validate());

    return errors;
  }
}

/// Return statement
class ReturnStatement extends Statement {
  Expression? value;

  ReturnStatement({this.value, super.id, super.metadata}) {
    value?.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  ReturnStatement clone() {
    return ReturnStatement(
      value: value?.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isControlFlow => true;

  @override
  bool get canFallThrough => false;

  @override
  String toString() => 'Return(${value ?? 'void'})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'ReturnStatement',
      'id': id,
      'metadata': metadata,
      'value': value?.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    if (value != null) {
      errors.addAll(value!.validate());
    }
    return errors;
  }
}

/// Break statement
class BreakStatement extends Statement {
  String? label;

  BreakStatement({this.label, super.id, super.metadata});

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  BreakStatement clone() {
    return BreakStatement(label: label, id: id, metadata: Map.from(metadata));
  }

  @override
  bool get isControlFlow => true;

  @override
  bool get canFallThrough => false;

  @override
  String toString() => 'Break(${label ?? ''})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'BreakStatement',
      'id': id,
      'metadata': metadata,
      'label': label,
    };
  }

  @override
  List<ValidationError> validate() {
    // Check if break is inside a loop or switch
    ASTNode? current = parent;
    while (current != null) {
      if (current is WhileStatement ||
          current is ForStatement ||
          current is ForEachStatement ||
          current is SwitchStatement) {
        return [];
      }
      current = current.parent;
    }
    return [
      ValidationError(
        message: 'Break statement must be inside a loop or switch',
        nodeId: id ?? '',
      ),
    ];
  }
}

/// Continue statement
class ContinueStatement extends Statement {
  String? label;

  ContinueStatement({this.label, super.id, super.metadata});

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  ContinueStatement clone() {
    return ContinueStatement(
      label: label,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isControlFlow => true;

  @override
  bool get canFallThrough => false;

  @override
  String toString() => 'Continue(${label ?? ''})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'ContinueStatement',
      'id': id,
      'metadata': metadata,
      'label': label,
    };
  }

  @override
  List<ValidationError> validate() {
    // Check if continue is inside a loop
    ASTNode? current = parent;
    while (current != null) {
      if (current is WhileStatement ||
          current is ForStatement ||
          current is ForEachStatement) {
        return [];
      }
      current = current.parent;
    }
    return [
      ValidationError(
        message: 'Continue statement must be inside a loop',
        nodeId: id ?? '',
      ),
    ];
  }
}

/// Switch case for switch statements
class SwitchCase extends ASTNode {
  Expression? value; // null for default case
  Block body;

  SwitchCase({this.value, required this.body, super.id, super.metadata}) {
    value?.parent = this;
    body.parent = this;
  }

  bool get isDefault => value == null;

  @override
  T accept<T>(ASTVisitor<T> visitor) {
    // SwitchCase is not a statement, so we don't visit it directly
    throw UnimplementedError('SwitchCase.accept should not be called directly');
  }

  @override
  SwitchCase clone() {
    return SwitchCase(
      value: value?.clone(),
      body: body.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() => isDefault
      ? 'default: { ${body.statements.length} stmts }'
      : 'case $value: { ${body.statements.length} stmts }';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'SwitchCase',
      'id': id,
      'metadata': metadata,
      'value': value?.toJson(),
      'body': body.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    if (value != null) {
      errors.addAll(value!.validate());
    }
    errors.addAll(body.validate());
    return errors;
  }
}

/// Switch statement
class SwitchStatement extends Statement {
  Expression expression;
  List<SwitchCase> cases;

  SwitchStatement({
    required this.expression,
    required this.cases,
    super.id,
    super.metadata,
  }) {
    expression.parent = this;
    for (var c in cases) {
      c.parent = this;
    }
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  SwitchStatement clone() {
    return SwitchStatement(
      expression: expression.clone(),
      cases: cases.map((c) => c.clone()).toList(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  bool get isControlFlow => true;

  @override
  bool get canFallThrough => true;

  @override
  String toString() => 'Switch($expression) { ${cases.length} cases }';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'SwitchStatement',
      'id': id,
      'metadata': metadata,
      'expression': expression.toJson(),
      'cases': cases.map((c) => c.toJson()).toList(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    errors.addAll(expression.validate());
    for (var c in cases) {
      errors.addAll(c.validate());
    }

    // Check for duplicate case values
    final seen = <String>{};
    for (var c in cases) {
      if (c.value != null) {
        final key = c.value.toString();
        if (seen.contains(key)) {
          errors.add(
            ValidationError(
              message: 'Duplicate case value: $key',
              nodeId: c.id ?? '',
            ),
          );
        }
        seen.add(key);
      }
    }

    return errors;
  }
}

/// Function declaration
class FunctionDeclaration extends Statement {
  String name;
  List<Parameter> parameters;
  DWType returnType;
  Block body;

  FunctionDeclaration({
    required this.name,
    required this.parameters,
    required this.returnType,
    required this.body,
    super.id,
    super.metadata,
  }) {
    body.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  FunctionDeclaration clone() {
    return FunctionDeclaration(
      name: name,
      parameters: parameters.map((p) => p.clone()).toList(),
      returnType: returnType,
      body: body.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() =>
      'Function($name(${parameters.join(', ')}): ${returnType.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'FunctionDeclaration',
      'id': id,
      'metadata': metadata,
      'name': name,
      'parameters': parameters.map((p) => p.toJson()).toList(),
      'returnType': returnType.toJson(),
      'body': body.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check function name
    if (name.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Function name cannot be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Check if name is valid identifier
    if (!RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(name)) {
      errors.add(
        ValidationError(
          message: 'Function name "$name" is not a valid identifier',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Check for duplicate parameter names
    final paramNames = <String>{};
    for (final param in parameters) {
      if (paramNames.contains(param.name)) {
        errors.add(
          ValidationError(
            message: 'Duplicate parameter name: ${param.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
      paramNames.add(param.name);
    }

    // Validate body
    errors.addAll(body.validate());

    return errors;
  }
}

/// Parameter for function declarations
class Parameter {
  String name;
  DWType type;
  Expression? defaultValue;

  Parameter({required this.name, required this.type, this.defaultValue});

  Parameter clone() {
    return Parameter(
      name: name,
      type: type,
      defaultValue: defaultValue?.clone(),
    );
  }

  @override
  String toString() =>
      '$name: ${type.name}${defaultValue != null ? ' = $defaultValue' : ''}';

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type.toJson(),
      'defaultValue': defaultValue?.toJson(),
    };
  }
}

/// Input statement (CP-specific)
/// This will work with the input specification system
class InputStatement extends Statement {
  String variableName;
  DWType type;
  InputFormat? inputSpec;

  InputStatement({
    required this.variableName,
    required this.type,
    this.inputSpec,
    super.id,
    super.metadata,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  InputStatement clone() {
    return InputStatement(
      variableName: variableName,
      type: type,
      inputSpec: inputSpec?.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() => 'Input($variableName: ${type.name})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'InputStatement',
      'id': id,
      'metadata': metadata,
      'variableName': variableName,
      'varType': type.toJson(),
      'inputSpec': inputSpec?.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check variable name
    if (variableName.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Input variable name cannot be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    // Check if name is valid identifier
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

/// Output statement (CP-specific)
class OutputStatement extends Statement {
  Expression value;
  OutputFormat format;
  bool newline;

  OutputStatement({
    required this.value,
    this.format = OutputFormat.normal,
    this.newline = true,
    super.id,
    super.metadata,
  }) {
    value.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  OutputStatement clone() {
    return OutputStatement(
      value: value.clone(),
      format: format,
      newline: newline,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() => 'Output($value${newline ? '\\n' : ''})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'OutputStatement',
      'id': id,
      'metadata': metadata,
      'value': value.toJson(),
      'format': format.name,
      'newline': newline,
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    errors.addAll(value.validate());
    return errors;
  }
}

/// Output format options
enum OutputFormat {
  normal,
  spaced, // Space-separated
  lined, // Line-separated
  custom,
}

/// Assert statement for debugging (CP-specific)
class AssertStatement extends Statement {
  Expression condition;
  String? message;

  AssertStatement({
    required this.condition,
    this.message,
    super.id,
    super.metadata,
  }) {
    condition.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  AssertStatement clone() {
    return AssertStatement(
      condition: condition.clone(),
      message: message,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() =>
      'Assert($condition${message != null ? ': $message' : ''})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'AssertStatement',
      'id': id,
      'metadata': metadata,
      'condition': condition.toJson(),
      'message': message,
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    errors.addAll(condition.validate());

    // Check if condition is boolean type
    final nodeId = id ?? hashCode.toString();
    if (condition.type.name != 'bool') {
      errors.add(
        ValidationError(
          message:
              'Assert condition must be boolean, got ${condition.type.name}',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    return errors;
  }
}

/// Comment statement (preserved in AST for documentation)
class CommentStatement extends Statement {
  String text;
  bool isMultiline;

  CommentStatement({
    required this.text,
    this.isMultiline = false,
    super.id,
    super.metadata,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  CommentStatement clone() {
    return CommentStatement(
      text: text,
      isMultiline: isMultiline,
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() => 'Comment($text)';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'CommentStatement',
      'id': id,
      'metadata': metadata,
      'text': text,
      'isMultiline': isMultiline,
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check if comment text is not empty
    if (text.trim().isEmpty) {
      errors.add(
        ValidationError(
          message: 'Comment text should not be empty',
          nodeId: nodeId,
          severity: ValidationSeverity.warning,
        ),
      );
    }

    return errors;
  }
}

/// Test case wrapper statement
/// Wraps code that should run for each test case
class TestCaseStatement extends Statement {
  Expression? testCaseCount;
  String? testCaseVariable;
  Statement body;

  TestCaseStatement({
    this.testCaseCount,
    this.testCaseVariable,
    required this.body,
    super.id,
    super.metadata,
  }) {
    testCaseCount?.parent = this;
    body.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStatement(this);

  @override
  TestCaseStatement clone() {
    return TestCaseStatement(
      testCaseCount: testCaseCount?.clone(),
      testCaseVariable: testCaseVariable,
      body: body.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  String toString() =>
      'TestCase(${testCaseCount ?? testCaseVariable ?? 'infinite'})';

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'TestCaseStatement',
      'id': id,
      'metadata': metadata,
      'testCaseCount': testCaseCount?.toJson(),
      'testCaseVariable': testCaseVariable,
      'body': body.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Validate test case count expression if present
    if (testCaseCount != null) {
      errors.addAll(testCaseCount!.validate());

      // Check if it's an integer type
      if (!testCaseCount!.type.name.contains('int')) {
        errors.add(
          ValidationError(
            message:
                'Test case count must be integer type, got ${testCaseCount!.type.name}',
            nodeId: nodeId,
            severity: ValidationSeverity.error,
          ),
        );
      }
    }

    // Validate body
    errors.addAll(body.validate());

    return errors;
  }
}
