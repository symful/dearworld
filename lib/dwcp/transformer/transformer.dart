/// Base transformer interface for DWCP
///
/// This module defines the interface for code generation transformers.
/// Each target language implements this interface to generate code from AST.
library;

import '../ast/base.dart';
import '../ast/expression.dart';
import '../ast/statement.dart';
import '../ast/types.dart';
import '../input/input_spec.dart';

/// Base class for all code transformers
///
/// Transforms AST to target language code
abstract class CodeTransformer {
  /// Transform an entire program (list of statements) to code
  String transformProgram(
    List<Statement> statements, {
    TransformerContext? context,
  });

  /// Transform a statement to code
  String transformStatement(Statement statement, {TransformerContext? context});

  /// Transform an expression to code
  String transformExpression(
    Expression expression, {
    TransformerContext? context,
  });

  /// Transform a type to target language type
  String transformType(DWType type);

  /// Transform an input specification to input reading code
  String transformInput(InputFormat format, String variableName, DWType type);

  /// Get the file extension for this language
  String get fileExtension;

  /// Get the language name
  String get languageName;

  /// Get any required imports/headers
  List<String> getRequiredImports(List<Statement> statements);

  /// Get any required setup code (before main)
  String getSetupCode();

  /// Get any required cleanup code (after main)
  String getCleanupCode();

  /// Wrap code in main function/entry point
  String wrapInMain(String code);
}

/// Context for transformation
/// Tracks state during code generation
class TransformerContext {
  final Map<String, dynamic> _data = {};
  final TransformerContext? parent;
  int _indentLevel = 0;
  final String indentString;
  final Map<String, DWType> _variables = {};

  TransformerContext({this.parent, this.indentString = '  '});

  /// Get current indentation
  String get indent => indentString * _indentLevel;

  /// Increase indentation level
  void increaseIndent() => _indentLevel++;

  /// Decrease indentation level
  void decreaseIndent() {
    if (_indentLevel > 0) _indentLevel--;
  }

  /// Set a value in the context
  void set(String key, dynamic value) {
    _data[key] = value;
  }

  /// Get a value from the context
  dynamic get(String key) {
    if (_data.containsKey(key)) {
      return _data[key];
    }
    return parent?.get(key);
  }

  /// Check if a key exists
  bool has(String key) {
    if (_data.containsKey(key)) {
      return true;
    }
    return parent?.has(key) ?? false;
  }

  /// Register a variable
  void registerVariable(String name, DWType type) {
    _variables[name] = type;
  }

  /// Get variable type
  DWType? getVariableType(String name) {
    if (_variables.containsKey(name)) {
      return _variables[name];
    }
    return parent?.getVariableType(name);
  }

  /// Check if variable exists
  bool hasVariable(String name) {
    if (_variables.containsKey(name)) {
      return true;
    }
    return parent?.hasVariable(name) ?? false;
  }

  /// Create a child context
  TransformerContext createChild() {
    final child = TransformerContext(parent: this, indentString: indentString);
    child._indentLevel = _indentLevel;
    return child;
  }
}

/// Base implementation with common functionality
abstract class BaseTransformer implements CodeTransformer {
  @override
  String transformProgram(
    List<Statement> statements, {
    TransformerContext? context,
  }) {
    context ??= TransformerContext();
    final buffer = StringBuffer();

    // Add imports
    final imports = getRequiredImports(statements);
    for (final import in imports) {
      buffer.writeln(import);
    }
    if (imports.isNotEmpty) {
      buffer.writeln();
    }

    // Add setup code
    final setup = getSetupCode();
    if (setup.isNotEmpty) {
      buffer.writeln(setup);
      buffer.writeln();
    }

    // Transform statements
    final code = statements
        .map((s) => transformStatement(s, context: context))
        .join('\n');
    buffer.write(wrapInMain(code));

    // Add cleanup code
    final cleanup = getCleanupCode();
    if (cleanup.isNotEmpty) {
      buffer.writeln();
      buffer.write(cleanup);
    }

    return buffer.toString();
  }

  @override
  String transformStatement(
    Statement statement, {
    TransformerContext? context,
  }) {
    context ??= TransformerContext();

    if (statement is ExpressionStatement) {
      return transformExpressionStatement(statement, context);
    } else if (statement is Block) {
      return transformBlock(statement, context);
    } else if (statement is VariableDeclaration) {
      return transformVariableDeclaration(statement, context);
    } else if (statement is IfStatement) {
      return transformIfStatement(statement, context);
    } else if (statement is WhileStatement) {
      return transformWhileStatement(statement, context);
    } else if (statement is ForStatement) {
      return transformForStatement(statement, context);
    } else if (statement is ForEachStatement) {
      return transformForEachStatement(statement, context);
    } else if (statement is ReturnStatement) {
      return transformReturnStatement(statement, context);
    } else if (statement is BreakStatement) {
      return transformBreakStatement(statement, context);
    } else if (statement is ContinueStatement) {
      return transformContinueStatement(statement, context);
    } else if (statement is FunctionDeclaration) {
      return transformFunctionDeclaration(statement, context);
    } else if (statement is InputStatement) {
      return transformInputStatement(statement, context);
    } else if (statement is OutputStatement) {
      return transformOutputStatement(statement, context);
    } else if (statement is AssertStatement) {
      return transformAssertStatement(statement, context);
    } else if (statement is CommentStatement) {
      return transformCommentStatement(statement, context);
    } else if (statement is TestCaseStatement) {
      return transformTestCaseStatement(statement, context);
    }

    throw UnsupportedError('Unknown statement type: ${statement.runtimeType}');
  }

  // Protected methods for subclasses to override
  String transformExpressionStatement(
    ExpressionStatement statement,
    TransformerContext context,
  );
  String transformBlock(Block statement, TransformerContext context);
  String transformVariableDeclaration(
    VariableDeclaration statement,
    TransformerContext context,
  );
  String transformIfStatement(
    IfStatement statement,
    TransformerContext context,
  );
  String transformWhileStatement(
    WhileStatement statement,
    TransformerContext context,
  );
  String transformForStatement(
    ForStatement statement,
    TransformerContext context,
  );
  String transformForEachStatement(
    ForEachStatement statement,
    TransformerContext context,
  );
  String transformReturnStatement(
    ReturnStatement statement,
    TransformerContext context,
  );
  String transformBreakStatement(
    BreakStatement statement,
    TransformerContext context,
  );
  String transformContinueStatement(
    ContinueStatement statement,
    TransformerContext context,
  );
  String transformFunctionDeclaration(
    FunctionDeclaration statement,
    TransformerContext context,
  );
  String transformInputStatement(
    InputStatement statement,
    TransformerContext context,
  );
  String transformOutputStatement(
    OutputStatement statement,
    TransformerContext context,
  );
  String transformAssertStatement(
    AssertStatement statement,
    TransformerContext context,
  );
  String transformCommentStatement(
    CommentStatement statement,
    TransformerContext context,
  );
  String transformTestCaseStatement(
    TestCaseStatement statement,
    TransformerContext context,
  );

  @override
  String transformExpression(
    Expression expression, {
    TransformerContext? context,
  }) {
    context ??= TransformerContext();

    if (expression is LiteralExpression) {
      return transformLiteralExpression(expression, context);
    } else if (expression is VariableExpression) {
      return transformVariableExpression(expression, context);
    } else if (expression is BinaryExpression) {
      return transformBinaryExpression(expression, context);
    } else if (expression is UnaryExpression) {
      return transformUnaryExpression(expression, context);
    } else if (expression is CallExpression) {
      return transformCallExpression(expression, context);
    } else if (expression is IndexExpression) {
      return transformIndexExpression(expression, context);
    } else if (expression is MemberExpression) {
      return transformMemberExpression(expression, context);
    } else if (expression is AssignmentExpression) {
      return transformAssignmentExpression(expression, context);
    } else if (expression is ArrayLiteralExpression) {
      return transformArrayLiteralExpression(expression, context);
    } else if (expression is ConditionalExpression) {
      return transformConditionalExpression(expression, context);
    } else if (expression is CastExpression) {
      return transformCastExpression(expression, context);
    }

    throw UnsupportedError(
      'Unknown expression type: ${expression.runtimeType}',
    );
  }

  // Protected methods for subclasses to override
  String transformLiteralExpression(
    LiteralExpression expression,
    TransformerContext context,
  );
  String transformVariableExpression(
    VariableExpression expression,
    TransformerContext context,
  );
  String transformBinaryExpression(
    BinaryExpression expression,
    TransformerContext context,
  );
  String transformUnaryExpression(
    UnaryExpression expression,
    TransformerContext context,
  );
  String transformCallExpression(
    CallExpression expression,
    TransformerContext context,
  );
  String transformIndexExpression(
    IndexExpression expression,
    TransformerContext context,
  );
  String transformMemberExpression(
    MemberExpression expression,
    TransformerContext context,
  );
  String transformAssignmentExpression(
    AssignmentExpression expression,
    TransformerContext context,
  );
  String transformArrayLiteralExpression(
    ArrayLiteralExpression expression,
    TransformerContext context,
  );
  String transformConditionalExpression(
    ConditionalExpression expression,
    TransformerContext context,
  );
  String transformCastExpression(
    CastExpression expression,
    TransformerContext context,
  );
}
