/// Base AST node classes for DWCP
///
/// This module defines the core abstractions for the AST system.
/// Everything is designed to be detachable and modifiable.
library;

import 'types.dart';

/// Validation error for AST nodes
class ValidationError {
  final String message;
  final String nodeId;
  final ValidationSeverity severity;

  ValidationError({
    required this.message,
    required this.nodeId,
    this.severity = ValidationSeverity.error,
  });

  @override
  String toString() => '${severity.name.toUpperCase()}: $message';
}

/// Severity levels for validation errors
enum ValidationSeverity { error, warning, info }

/// Base class for all AST nodes
/// Every node in the AST extends this class
abstract class ASTNode {
  /// Unique identifier for this node (useful for tracking during transformations)
  final String? id;

  /// Optional metadata that can be attached to any node
  final Map<String, dynamic> metadata;

  /// Parent node reference (null for root nodes)
  ASTNode? parent;

  ASTNode({this.id, Map<String, dynamic>? metadata})
    : metadata = metadata ?? {};

  /// Accept a visitor pattern for traversal
  T accept<T>(ASTVisitor<T> visitor);

  /// Clone this node (deep copy)
  ASTNode clone();

  /// Serialize this node to JSON
  Map<String, dynamic> toJson();

  /// Validate this node and return list of errors
  List<ValidationError> validate();

  /// Attach metadata to this node
  void setMetadata(String key, dynamic value) {
    metadata[key] = value;
  }

  /// Get metadata from this node
  dynamic getMetadata(String key) => metadata[key];

  /// Check if this node has specific metadata
  bool hasMetadata(String key) => metadata.containsKey(key);
}

/// Base class for all expressions
/// Expressions are computations that produce a value
abstract class Expression extends ASTNode {
  /// The type of value this expression produces
  DWType type;

  Expression({required this.type, super.id, super.metadata});

  @override
  Expression clone();

  @override
  Map<String, dynamic> toJson();

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    final nodeId = id ?? hashCode.toString();

    // Check if type is valid
    if (type is VoidType) {
      errors.add(
        ValidationError(
          message: 'Expression cannot have void type',
          nodeId: nodeId,
          severity: ValidationSeverity.error,
        ),
      );
    }

    return errors;
  }

  /// Whether this expression is a constant that can be evaluated at compile time
  bool get isConstant => false;

  /// Whether this expression has side effects
  bool get hasSideEffects => false;
}

/// Base class for all statements
/// Statements are actions that don't directly produce a value
abstract class Statement extends ASTNode {
  Statement({super.id, super.metadata});

  @override
  Statement clone();

  @override
  Map<String, dynamic> toJson();

  @override
  List<ValidationError> validate() {
    // Base validation - subclasses should override
    return [];
  }

  /// Whether this statement can fall through to the next statement
  bool get canFallThrough => true;

  /// Whether this statement is a control flow statement
  bool get isControlFlow => false;
}

/// Wrapper to treat an expression as a statement
/// Required when an expression stands alone on a line
class ExpressionStatement extends Statement {
  Expression expression;

  ExpressionStatement(this.expression, {super.id, super.metadata}) {
    expression.parent = this;
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpressionStatement(this);

  @override
  ExpressionStatement clone() {
    return ExpressionStatement(
      expression.clone(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'ExpressionStatement',
      'id': id,
      'metadata': metadata,
      'expression': expression.toJson(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    errors.addAll(expression.validate());
    return errors;
  }

  /// Whether this has side effects (delegates to expression)
  @override
  bool get canFallThrough => true;
}

/// Block of statements
class Block extends Statement {
  List<Statement> statements;

  Block(this.statements, {super.id, super.metadata}) {
    for (var stmt in statements) {
      stmt.parent = this;
    }
  }

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitBlock(this);

  @override
  Block clone() {
    return Block(
      statements.map((s) => s.clone()).toList(),
      id: id,
      metadata: Map.from(metadata),
    );
  }

  /// Add a statement to this block
  void addStatement(Statement statement) {
    statement.parent = this;
    statements.add(statement);
  }

  /// Insert a statement at a specific index
  void insertStatement(int index, Statement statement) {
    statement.parent = this;
    statements.insert(index, statement);
  }

  /// Remove a statement from this block
  void removeStatement(Statement statement) {
    statements.remove(statement);
    statement.parent = null;
  }

  /// Replace a statement with another
  void replaceStatement(Statement oldStmt, Statement newStmt) {
    final index = statements.indexOf(oldStmt);
    if (index != -1) {
      newStmt.parent = this;
      statements[index] = newStmt;
      oldStmt.parent = null;
    }
  }

  @override
  bool get canFallThrough =>
      statements.isEmpty || statements.last.canFallThrough;

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'Block',
      'id': id,
      'metadata': metadata,
      'statements': statements.map((s) => s.toJson()).toList(),
    };
  }

  @override
  List<ValidationError> validate() {
    final errors = <ValidationError>[];
    for (final stmt in statements) {
      errors.addAll(stmt.validate());
    }
    return errors;
  }
}

/// Visitor pattern for AST traversal
/// Implement this to walk through the AST
abstract class ASTVisitor<T> {
  T visitExpressionStatement(ExpressionStatement node);
  T visitBlock(Block node);

  // These will be implemented when we add specific expression/statement types
  T visitExpression(Expression node);
  T visitStatement(Statement node);
}

/// Base transformer for AST modifications
/// Allows transformation of AST nodes during traversal
abstract class ASTTransformer extends ASTVisitor<ASTNode> {
  @override
  ASTNode visitExpressionStatement(ExpressionStatement node) {
    final expr = node.expression.accept(this) as Expression;
    if (identical(expr, node.expression)) {
      return node;
    }
    return ExpressionStatement(expr, id: node.id, metadata: node.metadata);
  }

  @override
  ASTNode visitBlock(Block node) {
    final statements = <Statement>[];
    bool changed = false;

    for (var stmt in node.statements) {
      final transformed = stmt.accept(this) as Statement;
      statements.add(transformed);
      if (!identical(transformed, stmt)) {
        changed = true;
      }
    }

    if (!changed) {
      return node;
    }

    return Block(statements, id: node.id, metadata: node.metadata);
  }

  @override
  ASTNode visitExpression(Expression node) => node;

  @override
  ASTNode visitStatement(Statement node) => node;
}

/// Helper to build AST nodes with a fluent API
class ASTBuilder {
  /// Create an expression statement
  static ExpressionStatement exprStmt(Expression expr, {String? id}) {
    return ExpressionStatement(expr, id: id);
  }

  /// Create a block
  static Block block(List<Statement> statements, {String? id}) {
    return Block(statements, id: id);
  }
}

/// Context for AST operations
/// Useful for tracking scope, variables, etc. during transformations
class ASTContext {
  final Map<String, dynamic> _data = {};
  final ASTContext? parent;

  ASTContext({this.parent});

  /// Set a value in the context
  void set(String key, dynamic value) {
    _data[key] = value;
  }

  /// Get a value from the context (searches up the chain)
  dynamic get(String key) {
    if (_data.containsKey(key)) {
      return _data[key];
    }
    return parent?.get(key);
  }

  /// Check if a key exists in the context
  bool has(String key) {
    if (_data.containsKey(key)) {
      return true;
    }
    return parent?.has(key) ?? false;
  }

  /// Create a child context
  ASTContext createChild() {
    return ASTContext(parent: this);
  }
}
