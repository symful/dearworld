/// Node types and helpers for visual editor
///
/// Defines all available node types that can be created in the visual editor

library;

import '../../dwcp/dwcp.dart';

/// Categories of nodes
enum NodeCategory {
  declarations('Declarations'),
  expressions('Expressions'),
  controlFlow('Conditionals'),
  loops('Loops'),
  io('Input & Output'),
  functions('Functions'),
  utilities('Utilities');

  final String displayName;
  const NodeCategory(this.displayName);
}

/// Types of nodes that can be created
enum NodeType {
  // Declarations
  variableDeclaration('Variable', NodeCategory.declarations, '📦'),
  functionDeclaration('Function', NodeCategory.declarations, '⚙️'),

  // Input/Output
  input('Input', NodeCategory.io, '⬇️'),
  output('Output', NodeCategory.io, '⬆️'),

  // Conditionals
  ifStatement('If-Else', NodeCategory.controlFlow, '🔀'),

  // Loops
  whileLoop('While Loop', NodeCategory.loops, '🔄'),
  forLoop('For Loop', NodeCategory.loops, '🔁'),
  forEachLoop('For-Each Loop', NodeCategory.loops, '➰'),

  // Control Flow
  switchStatement('Switch', NodeCategory.controlFlow, '🔀'),

  // Utilities
  expressionStatement('Expression', NodeCategory.utilities, '📝'),
  block('Code Block', NodeCategory.utilities, '📋'),
  returnStatement('Return', NodeCategory.utilities, '↩️'),
  breakStatement('Break', NodeCategory.utilities, '🛑'),
  continueStatement('Continue', NodeCategory.utilities, '⏭️'),
  comment('Comment', NodeCategory.utilities, '💬'),
  testCase('Test Case', NodeCategory.utilities, '🧪'),

  // Expressions
  literal('Literal', NodeCategory.expressions, '🔢'),
  variable('Variable', NodeCategory.expressions, '📌'),
  binaryOperation('Binary Op', NodeCategory.expressions, '➕'),
  unaryOperation('Unary Op', NodeCategory.expressions, '➖'),
  functionCall('Call', NodeCategory.expressions, '📞'),
  arrayAccess('Array Access', NodeCategory.expressions, '📚'),
  assignment('Assignment', NodeCategory.expressions, '='),
  arrayLiteral('Array', NodeCategory.expressions, '📊'),
  conditional('Ternary', NodeCategory.expressions, '❓');

  final String displayName;
  final NodeCategory category;
  final String icon;

  const NodeType(this.displayName, this.category, this.icon);
}

/// Helper class to create default nodes
class NodeFactory {
  /// Create a default statement of given type
  static Statement createStatement(NodeType type) {
    switch (type) {
      case NodeType.variableDeclaration:
        return VariableDeclaration(name: 'variable', type: DWTypes.int32);

      case NodeType.input:
        return InputStatement(variableName: 'input', type: DWTypes.int32);

      case NodeType.output:
        return OutputStatement(
          value: LiteralExpression(value: 0, type: DWTypes.int32),
        );

      case NodeType.ifStatement:
        return IfStatement(
          condition: LiteralExpression(value: true, type: DWTypes.bool_),
          thenBranch: Block([]),
        );

      case NodeType.whileLoop:
        return WhileStatement(
          condition: LiteralExpression(value: true, type: DWTypes.bool_),
          body: Block([]),
        );

      case NodeType.forLoop:
        return ForStatement(body: Block([]));

      case NodeType.forEachLoop:
        return ForEachStatement(
          variableName: 'item',
          variableType: DWTypes.int32,
          iterable: VariableExpression(
            variableName: 'vec',
            type: VectorType(DWTypes.int32),
          ),
          body: Block([]),
        );

      case NodeType.switchStatement:
        return SwitchStatement(
          expression: VariableExpression(
            variableName: 'value',
            type: DWTypes.int32,
          ),
          cases: [],
        );

      case NodeType.expressionStatement:
        return ExpressionStatement(
          LiteralExpression(value: 0, type: DWTypes.int32),
        );

      case NodeType.block:
        return Block([]);

      case NodeType.returnStatement:
        return ReturnStatement();

      case NodeType.breakStatement:
        return BreakStatement();

      case NodeType.continueStatement:
        return ContinueStatement();

      case NodeType.comment:
        return CommentStatement(text: 'Comment');

      case NodeType.testCase:
        return TestCaseStatement(
          testCaseCount: LiteralExpression(value: 1, type: DWTypes.int32),
          body: Block([]),
        );

      case NodeType.functionDeclaration:
        return FunctionDeclaration(
          name: 'function',
          parameters: [],
          returnType: DWTypes.void_,
          body: Block([]),
        );

      default:
        return CommentStatement(text: 'Unknown node type');
    }
  }

  /// Create a default expression of given type
  static Expression createExpression(NodeType type) {
    switch (type) {
      case NodeType.literal:
        return LiteralExpression(value: 0, type: DWTypes.int32);

      case NodeType.variable:
        return VariableExpression(
          variableName: 'variable',
          type: DWTypes.int32,
        );

      case NodeType.binaryOperation:
        return BinaryExpression(
          left: LiteralExpression(value: 0, type: DWTypes.int32),
          operator: BinaryOperator.add,
          right: LiteralExpression(value: 0, type: DWTypes.int32),
          type: DWTypes.int32,
        );

      case NodeType.unaryOperation:
        return UnaryExpression(
          operator: UnaryOperator.negate,
          operand: LiteralExpression(value: 0, type: DWTypes.int32),
          type: DWTypes.int32,
        );

      case NodeType.functionCall:
        return CallExpression(
          functionName: 'function',
          arguments: [],
          type: DWTypes.void_,
        );

      case NodeType.arrayAccess:
        return IndexExpression(
          array: VariableExpression(
            variableName: 'vec',
            type: VectorType(DWTypes.int32),
          ),
          index: LiteralExpression(value: 0, type: DWTypes.int32),
          type: DWTypes.int32,
        );

      case NodeType.assignment:
        return AssignmentExpression(
          target: VariableExpression(
            variableName: 'variable',
            type: DWTypes.int32,
          ),
          value: LiteralExpression(value: 0, type: DWTypes.int32),
          type: DWTypes.int32,
        );

      case NodeType.arrayLiteral:
        return ArrayLiteralExpression(
          elements: [],
          type: VectorType(DWTypes.int32),
        );

      case NodeType.conditional:
        return ConditionalExpression(
          condition: LiteralExpression(value: true, type: DWTypes.bool_),
          trueExpression: LiteralExpression(value: 1, type: DWTypes.int32),
          falseExpression: LiteralExpression(value: 0, type: DWTypes.int32),
          type: DWTypes.int32,
        );

      default:
        return LiteralExpression(value: 0, type: DWTypes.int32);
    }
  }

  /// Get all statement node types
  static List<NodeType> getStatementTypes() {
    return NodeType.values.where((type) {
      return type.category == NodeCategory.declarations ||
          type.category == NodeCategory.io ||
          type.category == NodeCategory.controlFlow ||
          type.category == NodeCategory.loops ||
          type.category == NodeCategory.utilities ||
          type.category == NodeCategory.functions;
    }).toList();
  }

  /// Get all expression node types
  static List<NodeType> getExpressionTypes() {
    return NodeType.values
        .where((type) => type.category == NodeCategory.expressions)
        .toList();
  }

  /// Get node types by category
  static List<NodeType> getNodeTypesByCategory(NodeCategory category) {
    return NodeType.values.where((type) => type.category == category).toList();
  }

  /// Get all categories
  static List<NodeCategory> getAllCategories() {
    return NodeCategory.values;
  }
}

/// Helper to get a human-readable description of a node
class NodeDescriptor {
  static String describe(ASTNode node) {
    if (node is VariableDeclaration) {
      return '${node.name}: ${node.type.name}';
    } else if (node is InputStatement) {
      return 'Input: ${node.variableName}';
    } else if (node is OutputStatement) {
      return 'Output';
    } else if (node is IfStatement) {
      return 'If';
    } else if (node is WhileStatement) {
      return 'While';
    } else if (node is ForStatement) {
      return 'For';
    } else if (node is ForEachStatement) {
      return 'For Each ${node.variableName}';
    } else if (node is SwitchStatement) {
      return 'Switch (${node.cases.length} cases)';
    } else if (node is ReturnStatement) {
      return 'Return';
    } else if (node is BreakStatement) {
      return 'Break';
    } else if (node is ContinueStatement) {
      return 'Continue';
    } else if (node is CommentStatement) {
      return 'Comment: ${node.text}';
    } else if (node is TestCaseStatement) {
      return 'Test Case';
    } else if (node is FunctionDeclaration) {
      return 'Function: ${node.name}';
    } else if (node is Block) {
      return 'Block (${node.statements.length})';
    } else if (node is ExpressionStatement) {
      return 'Expression';
    } else if (node is LiteralExpression) {
      return 'Literal: ${node.value}';
    } else if (node is VariableExpression) {
      return 'Var: ${node.variableName}';
    } else if (node is BinaryExpression) {
      return 'Binary: ${node.operator.symbol}';
    } else if (node is UnaryExpression) {
      return 'Unary: ${node.operator.symbol}';
    } else if (node is CallExpression) {
      return 'Call: ${node.functionName}';
    } else if (node is IndexExpression) {
      return 'Array Access';
    } else if (node is AssignmentExpression) {
      return 'Assignment';
    }
    return node.runtimeType.toString();
  }

  static String getIcon(ASTNode node) {
    if (node is VariableDeclaration) return '📦';
    if (node is InputStatement) return '⬇️';
    if (node is OutputStatement) return '⬆️';
    if (node is IfStatement) return '🔀';
    if (node is WhileStatement) return '🔄';
    if (node is ForStatement) return '🔁';
    if (node is ForEachStatement) return '➰';
    if (node is SwitchStatement) return '🔀';
    if (node is ReturnStatement) return '↩️';
    if (node is BreakStatement) return '🛑';
    if (node is ContinueStatement) return '⏭️';
    if (node is CommentStatement) return '💬';
    if (node is TestCaseStatement) return '🧪';
    if (node is FunctionDeclaration) return '⚙️';
    if (node is Block) return '📋';
    if (node is ExpressionStatement) return '📝';
    if (node is LiteralExpression) return '🔢';
    if (node is VariableExpression) return '📌';
    if (node is BinaryExpression) return '➕';
    if (node is CallExpression) return '📞';
    if (node is AssignmentExpression) return '=';
    return '•';
  }
}
