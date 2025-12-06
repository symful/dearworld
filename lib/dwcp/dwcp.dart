/// DWCP (DearWorld Competitive Programming)
///
/// A powerful AST-based language system designed specifically for competitive programming.
/// This module provides:
/// - Direct AST manipulation without lexer/parser
/// - Strongly typed system optimized for CP
/// - Flexible transformer architecture
/// - Custom input specification system for CP problems
/// - Easy modification and detachable components
///
/// ## Features
///
/// ### Type System
/// - Primitive types (int32, int64, float, double, bool, char)
/// - Collections (arrays, matrices)
/// - Tuples and structs
/// - String types with length constraints
/// - Type compatibility and implicit conversion
///
/// ### AST Components
/// - **Expressions**: All value-producing computations
///   - Literals, variables, binary/unary operations
///   - Function calls, array indexing, member access
///   - Assignments, conditionals, casts
/// - **Statements**: All actions and control flow
///   - Variable declarations, if/while/for loops
///   - Functions, returns, break/continue
///   - Input/output (CP-optimized)
///   - Test case wrappers
///
/// ### Input System
/// The input specification system is highly optimized for competitive programming:
/// - Single values, arrays, matrices
/// - Graph and tree inputs with various formats
/// - Multiple test cases support
/// - Sequential and structured input patterns
/// - Common patterns pre-defined (n integers, n×m matrix, etc.)
///
/// ### Transformers
/// Convert AST to target languages:
/// - C++ (fully implemented with CP optimizations)
/// - Extensible architecture for other languages
///
/// ## Example Usage
///
/// ```dart
/// import 'package:dearworld/dwcp/dwcp.dart';
///
/// void main() {
///   // Create AST nodes directly
///   final varDecl = VariableDeclaration(
///     name: 'n',
///     type: DWTypes.int32,
///   );
///
///   final inputStmt = InputStatement(
///     variableName: 'n',
///     type: DWTypes.int32,
///   );
///
///   final arrDecl = VariableDeclaration(
///     name: 'arr',
///     type: DWTypes.arrayOf(DWTypes.int32),
///   );
///
///   final arrInput = InputStatement(
///     variableName: 'arr',
///     type: DWTypes.arrayOf(DWTypes.int32),
///     inputSpec: ArrayInputFormat(
///       elementType: DWTypes.int32,
///       size: VariableSize('n'),
///       separator: InputSeparator.space,
///     ),
///   );
///
///   // Build a simple program
///   final program = [
///     varDecl,
///     inputStmt,
///     arrDecl,
///     arrInput,
///     OutputStatement(
///       value: VariableExpression(
///         variableName: 'n',
///         type: DWTypes.int32,
///       ),
///     ),
///   ];
///
///   // Transform to C++
///   final transformer = CppTransformer();
///   final code = transformer.transformProgram(program);
///   print(code);
/// }
/// ```
///
/// ## Architecture
///
/// The system is designed with maximum flexibility:
/// - Every AST node is independent and can be modified
/// - Visitor pattern for traversal and transformation
/// - Context system for tracking state during operations
/// - Metadata support on all nodes
/// - Parent tracking for tree navigation
///
/// ## Creating Custom Transformers
///
/// ```dart
/// class MyLanguageTransformer extends BaseTransformer {
///   @override
///   String get fileExtension => '.my';
///
///   @override
///   String get languageName => 'MyLang';
///
///   // Implement required methods...
/// }
/// ```
library;

// Core AST components
export 'ast/base.dart';
export 'ast/expression.dart';
export 'ast/statement.dart';
export 'ast/types.dart';
export 'ast/builtin_types.dart';
export 'ast/builtin_methods.dart';
export 'ast/type_checker.dart';

// Input specification system
export 'input/input_spec.dart';

// Transformers
export 'transformer/transformer.dart';
export 'transformer/cpp_transformer.dart';

// Convenience builders
import 'ast/base.dart';
import 'ast/expression.dart';
import 'ast/statement.dart';
import 'ast/types.dart';
import 'ast/builtin_types.dart';
import 'input/input_spec.dart';

/// Convenience class for building AST nodes with a fluent API
class DWCP {
  DWCP._();

  // ==================== TYPES ====================

  /// Primitive types
  static const int32 = DWTypes.int32;
  static const int64 = DWTypes.int64;
  static const long = DWTypes.long;
  static const double_ = DWTypes.double_;
  static const bool_ = DWTypes.bool_;
  static const char = DWTypes.char;
  static const string = DWTypes.string;
  static const void_ = DWTypes.void_;

  /// Create vector type
  static VectorType array(DWType elementType, {int? size}) =>
      VectorType(elementType);

  /// Create matrix type
  static MatrixType matrix(DWType elementType, {int? rows, int? cols}) =>
      DWTypes.matrixOf(elementType, rows: rows, cols: cols);

  // ==================== EXPRESSIONS ====================

  /// Create a literal expression
  static LiteralExpression literal(dynamic value, DWType type) {
    return LiteralExpression(value: value, type: type);
  }

  /// Create an integer literal
  static LiteralExpression int_(int value) {
    return LiteralExpression(value: value, type: DWTypes.int32);
  }

  /// Create a long literal
  static LiteralExpression longLit(int value) {
    return LiteralExpression(value: value, type: DWTypes.int64);
  }

  /// Create a string literal
  static LiteralExpression str(String value) {
    return LiteralExpression(value: value, type: DWTypes.string);
  }

  /// Create a boolean literal
  static LiteralExpression boolean(bool value) {
    return LiteralExpression(value: value, type: DWTypes.bool_);
  }

  /// Create a variable expression
  static VariableExpression variable(String name, DWType type) {
    return VariableExpression(variableName: name, type: type);
  }

  /// Create a binary expression
  static BinaryExpression binary(
    Expression left,
    BinaryOperator op,
    Expression right,
    DWType resultType,
  ) {
    return BinaryExpression(
      left: left,
      operator: op,
      right: right,
      type: resultType,
    );
  }

  /// Create an addition expression
  static BinaryExpression add(Expression left, Expression right, DWType type) {
    return binary(left, BinaryOperator.add, right, type);
  }

  /// Create a subtraction expression
  static BinaryExpression subtract(
    Expression left,
    Expression right,
    DWType type,
  ) {
    return binary(left, BinaryOperator.subtract, right, type);
  }

  /// Create a multiplication expression
  static BinaryExpression multiply(
    Expression left,
    Expression right,
    DWType type,
  ) {
    return binary(left, BinaryOperator.multiply, right, type);
  }

  /// Create a division expression
  static BinaryExpression divide(
    Expression left,
    Expression right,
    DWType type,
  ) {
    return binary(left, BinaryOperator.divide, right, type);
  }

  /// Create an assignment expression
  static AssignmentExpression assign(Expression target, Expression value) {
    return AssignmentExpression(
      target: target,
      value: value,
      type: target.type,
    );
  }

  /// Create a function call
  static CallExpression call(
    String name,
    List<Expression> args,
    DWType returnType,
  ) {
    return CallExpression(
      functionName: name,
      arguments: args,
      type: returnType,
    );
  }

  /// Create an array indexing expression
  static IndexExpression index(
    Expression array,
    Expression idx,
    DWType elementType,
  ) {
    return IndexExpression(array: array, index: idx, type: elementType);
  }

  // ==================== STATEMENTS ====================

  /// Create a variable declaration
  static VariableDeclaration varDecl(
    String name,
    DWType type, {
    Expression? initializer,
    bool isConst = false,
  }) {
    return VariableDeclaration(
      name: name,
      type: type,
      initializer: initializer,
      isConst: isConst,
    );
  }

  /// Create an if statement
  static IfStatement if_(
    Expression condition,
    Statement thenBranch, {
    Statement? elseBranch,
  }) {
    return IfStatement(
      condition: condition,
      thenBranch: thenBranch,
      elseBranch: elseBranch,
    );
  }

  /// Create a while loop
  static WhileStatement while_(Expression condition, Statement body) {
    return WhileStatement(condition: condition, body: body);
  }

  /// Create a for loop
  static ForStatement for_({
    Statement? initializer,
    Expression? condition,
    Expression? increment,
    required Statement body,
  }) {
    return ForStatement(
      initializer: initializer,
      condition: condition,
      increment: increment,
      body: body,
    );
  }

  /// Create a for-each loop
  static ForEachStatement forEach(
    String varName,
    DWType varType,
    Expression iterable,
    Statement body,
  ) {
    return ForEachStatement(
      variableName: varName,
      variableType: varType,
      iterable: iterable,
      body: body,
    );
  }

  /// Create a return statement
  static ReturnStatement return_([Expression? value]) {
    return ReturnStatement(value: value);
  }

  /// Create a break statement
  static BreakStatement break_() {
    return BreakStatement();
  }

  /// Create a continue statement
  static ContinueStatement continue_() {
    return ContinueStatement();
  }

  /// Create a block of statements
  static Block block(List<Statement> statements) {
    return Block(statements);
  }

  /// Create an input statement
  static InputStatement input(String name, DWType type, {InputFormat? spec}) {
    return InputStatement(variableName: name, type: type, inputSpec: spec);
  }

  /// Create an output statement
  static OutputStatement output(Expression value, {bool newline = true}) {
    return OutputStatement(value: value, newline: newline);
  }

  /// Create a test case wrapper
  static TestCaseStatement testCase(
    Statement body, {
    Expression? count,
    String? variable,
  }) {
    return TestCaseStatement(
      body: body,
      testCaseCount: count,
      testCaseVariable: variable,
    );
  }

  /// Create a comment statement
  static CommentStatement comment(String text, {bool multiline = false}) {
    return CommentStatement(text: text, isMultiline: multiline);
  }

  /// Wrap an expression as a statement
  static ExpressionStatement exprStmt(Expression expr) {
    return ExpressionStatement(expr);
  }
}
