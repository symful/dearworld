/// C++ code transformer for DWCP
///
/// Transforms DWCP AST to C++ code optimized for competitive programming.
library;

import '../ast/base.dart';
import '../ast/expression.dart';
import '../ast/statement.dart';
import '../ast/types.dart';
import '../ast/builtin_types.dart';
import '../input/input_spec.dart';
import 'transformer.dart';

/// C++ code generator for competitive programming
class CppTransformer extends BaseTransformer {
  final bool useFastIO;
  final bool useTemplates;
  final CppStandard standard;

  CppTransformer({
    this.useFastIO = true,
    this.useTemplates = true,
    this.standard = CppStandard.cpp17,
  });

  @override
  String get fileExtension => '.cpp';

  @override
  String get languageName => 'C++';

  @override
  List<String> getRequiredImports(List<Statement> statements) {
    final imports = <String>{
      '#include <iostream>',
      '#include <vector>',
      '#include <string>',
      '#include <algorithm>',
    };

    // Analyze statements to determine required headers
    for (final stmt in statements) {
      _analyzeStatement(stmt, imports);
    }

    return imports.toList()..sort();
  }

  void _analyzeStatement(Statement stmt, Set<String> imports) {
    if (stmt is Block) {
      for (final s in stmt.statements) {
        _analyzeStatement(s, imports);
      }
    } else if (stmt is IfStatement) {
      _analyzeStatement(stmt.thenBranch, imports);
      if (stmt.elseBranch != null) {
        _analyzeStatement(stmt.elseBranch!, imports);
      }
    } else if (stmt is WhileStatement) {
      _analyzeStatement(stmt.body, imports);
    } else if (stmt is ForStatement) {
      _analyzeStatement(stmt.body, imports);
    } else if (stmt is ForEachStatement) {
      _analyzeStatement(stmt.body, imports);
    }
    // Add more analysis as needed
  }

  @override
  String getSetupCode() {
    final buffer = StringBuffer();

    if (useTemplates) {
      buffer.writeln('using namespace std;');
      buffer.writeln();
      buffer.writeln('// Type aliases for competitive programming');
      buffer.writeln('typedef long long ll;');
      buffer.writeln('typedef vector<int> vi;');
      buffer.writeln('typedef vector<ll> vll;');
      buffer.writeln('typedef pair<int, int> pii;');
      buffer.writeln('typedef pair<ll, ll> pll;');
      buffer.writeln();
      buffer.writeln('// Macros for convenience');
      buffer.writeln('#define pb push_back');
      buffer.writeln('#define mp make_pair');
      buffer.writeln('#define all(x) (x).begin(), (x).end()');
      buffer.writeln('#define sz(x) (int)(x).size()');
      buffer.writeln('#define rep(i, a, b) for(int i = a; i < (b); ++i)');
    }

    return buffer.toString();
  }

  @override
  String getCleanupCode() => '';

  @override
  String wrapInMain(String code) {
    final buffer = StringBuffer();
    buffer.writeln('int main() {');

    if (useFastIO) {
      buffer.writeln('    ios_base::sync_with_stdio(false);');
      buffer.writeln('    cin.tie(NULL);');
      buffer.writeln();
    }

    // Indent the code
    final lines = code.split('\n');
    for (final line in lines) {
      if (line.isNotEmpty) {
        buffer.writeln('    $line');
      } else {
        buffer.writeln();
      }
    }

    buffer.writeln('    return 0;');
    buffer.writeln('}');

    return buffer.toString();
  }

  @override
  String transformType(DWType type) {
    if (type is PrimitiveType) {
      switch (type.name) {
        case 'int32':
          return 'int';
        case 'int64':
        case 'long':
          return 'long long';
        case 'uint32':
          return 'unsigned int';
        case 'uint64':
          return 'unsigned long long';
        case 'float':
          return 'float';
        case 'double':
          return 'double';
        case 'bool':
          return 'bool';
        case 'char':
          return 'char';
        default:
          return type.name;
      }
    } else if (type is VectorType) {
      return 'vector<${transformType(type.elementType)}>';
    } else if (type is ArrayType) {
      return 'vector<${transformType(type.elementType)}>';
    } else if (type is MatrixType) {
      return 'vector<vector<${transformType(type.elementType)}>>';
    } else if (type is SetType) {
      return type.isOrdered
          ? 'set<${transformType(type.elementType)}>'
          : 'unordered_set<${transformType(type.elementType)}>';
    } else if (type is MapType) {
      return type.isOrdered
          ? 'map<${transformType(type.keyType)}, ${transformType(type.valueType)}>'
          : 'unordered_map<${transformType(type.keyType)}, ${transformType(type.valueType)}>';
    } else if (type is MultisetType) {
      return type.isOrdered
          ? 'multiset<${transformType(type.elementType)}>'
          : 'unordered_multiset<${transformType(type.elementType)}>';
    } else if (type is QueueType) {
      return 'queue<${transformType(type.elementType)}>';
    } else if (type is DequeType) {
      return 'deque<${transformType(type.elementType)}>';
    } else if (type is StackType) {
      return 'stack<${transformType(type.elementType)}>';
    } else if (type is PriorityQueueType) {
      if (type.isMinHeap) {
        return 'priority_queue<${transformType(type.elementType)}, vector<${transformType(type.elementType)}>, greater<${transformType(type.elementType)}>>';
      }
      return 'priority_queue<${transformType(type.elementType)}>';
    } else if (type is PairType) {
      return 'pair<${transformType(type.firstType)}, ${transformType(type.secondType)}>';
    } else if (type is BitsetType) {
      return 'bitset<${type.size}>';
    } else if (type is StringType) {
      return 'string';
    } else if (type is TupleType) {
      if (type.elementTypes.length == 2) {
        return 'pair<${transformType(type.elementTypes[0])}, ${transformType(type.elementTypes[1])}>';
      }
      return 'tuple<${type.elementTypes.map(transformType).join(', ')}>';
    } else if (type is StructType) {
      return type.structName;
    } else if (type is VoidType) {
      return 'void';
    } else if (type is GraphType) {
      // Graph is typically represented as adjacency list
      return 'vector<vector<${type.hasWeights ? 'pair<int, ${transformType(type.weightType!)}>' : 'int'}>>';
    } else if (type is DSUType) {
      // DSU requires custom class - for now use placeholder
      return 'DSU /* Requires custom implementation */';
    } else if (type is SegmentTreeType) {
      return 'SegmentTree<${transformType(type.elementType)}> /* Requires custom implementation */';
    } else if (type is FenwickTreeType) {
      return 'FenwickTree<${transformType(type.elementType)}> /* Requires custom implementation */';
    } else if (type is TrieType) {
      return 'Trie /* Requires custom implementation */';
    } else if (type is SparseTableType) {
      return 'SparseTable<${transformType(type.elementType)}> /* Requires custom implementation */';
    }

    // Fallback for unknown types - should warn in production
    return 'auto /* UNKNOWN TYPE: ${type.runtimeType} */';
  }

  @override
  String transformInput(InputFormat format, String variableName, DWType type) {
    if (format is SingleInput) {
      return 'cin >> $variableName;';
    } else if (format is ArrayInputFormat) {
      final buffer = StringBuffer();
      final sizeExpr = _getSizeExpression(format.size);
      buffer.writeln('$variableName.resize($sizeExpr);');
      buffer.writeln('for(int i = 0; i < $sizeExpr; i++) {');
      buffer.writeln('    cin >> $variableName[i];');
      buffer.write('}');
      return buffer.toString();
    } else if (format is MatrixInputFormat) {
      final buffer = StringBuffer();
      final rowsExpr = _getSizeExpression(format.rows);
      final colsExpr = _getSizeExpression(format.cols);
      buffer.writeln('$variableName.resize($rowsExpr);');
      buffer.writeln('for(int i = 0; i < $rowsExpr; i++) {');
      buffer.writeln('    $variableName[i].resize($colsExpr);');
      buffer.writeln('    for(int j = 0; j < $colsExpr; j++) {');
      buffer.writeln('        cin >> $variableName[i][j];');
      buffer.writeln('    }');
      buffer.write('}');
      return buffer.toString();
    }

    return 'cin >> $variableName;';
  }

  String _getSizeExpression(InputSize size) {
    if (size is FixedSize) {
      return size.value.toString();
    } else if (size is VariableSize) {
      return size.variableName;
    } else if (size is ExpressionSize) {
      return transformExpression(size.expression);
    }
    return '0';
  }

  @override
  String transformExpressionStatement(
    ExpressionStatement statement,
    TransformerContext context,
  ) {
    return '${context.indent}${transformExpression(statement.expression, context: context)};';
  }

  @override
  String transformBlock(Block statement, TransformerContext context) {
    final buffer = StringBuffer();
    buffer.writeln('${context.indent}{');
    context.increaseIndent();

    for (final stmt in statement.statements) {
      buffer.writeln(transformStatement(stmt, context: context));
    }

    context.decreaseIndent();
    buffer.write('${context.indent}}');
    return buffer.toString();
  }

  @override
  String transformVariableDeclaration(
    VariableDeclaration statement,
    TransformerContext context,
  ) {
    context.registerVariable(statement.name, statement.type);

    final typeStr = transformType(statement.type);
    final buffer = StringBuffer();
    buffer.write('${context.indent}$typeStr ${statement.name}');

    if (statement.initializer != null) {
      buffer.write(
        ' = ${transformExpression(statement.initializer!, context: context)}',
      );
    }

    buffer.write(';');
    return buffer.toString();
  }

  @override
  String transformIfStatement(
    IfStatement statement,
    TransformerContext context,
  ) {
    final buffer = StringBuffer();
    buffer.write(
      '${context.indent}if (${transformExpression(statement.condition, context: context)}) ',
    );

    if (statement.thenBranch is Block) {
      buffer.write(transformBlock(statement.thenBranch as Block, context));
    } else {
      buffer.writeln('{');
      context.increaseIndent();
      buffer.writeln(
        transformStatement(statement.thenBranch, context: context),
      );
      context.decreaseIndent();
      buffer.write('${context.indent}}');
    }

    if (statement.elseBranch != null) {
      buffer.write(' else ');
      if (statement.elseBranch is Block) {
        buffer.write(transformBlock(statement.elseBranch as Block, context));
      } else if (statement.elseBranch is IfStatement) {
        // else if case
        buffer.write(
          transformIfStatement(
            statement.elseBranch as IfStatement,
            context,
          ).trimLeft(),
        );
      } else {
        buffer.writeln('{');
        context.increaseIndent();
        buffer.writeln(
          transformStatement(statement.elseBranch!, context: context),
        );
        context.decreaseIndent();
        buffer.write('${context.indent}}');
      }
    }

    return buffer.toString();
  }

  @override
  String transformWhileStatement(
    WhileStatement statement,
    TransformerContext context,
  ) {
    final buffer = StringBuffer();
    buffer.write(
      '${context.indent}while (${transformExpression(statement.condition, context: context)}) ',
    );

    if (statement.body is Block) {
      buffer.write(transformBlock(statement.body as Block, context));
    } else {
      buffer.writeln('{');
      context.increaseIndent();
      buffer.writeln(transformStatement(statement.body, context: context));
      context.decreaseIndent();
      buffer.write('${context.indent}}');
    }

    return buffer.toString();
  }

  @override
  String transformForStatement(
    ForStatement statement,
    TransformerContext context,
  ) {
    final buffer = StringBuffer();
    buffer.write('${context.indent}for (');

    if (statement.initializer != null) {
      final init = transformStatement(
        statement.initializer!,
        context: context,
      ).trim();
      // Remove indent and semicolon from initializer
      buffer.write(
        init.replaceAll(RegExp(r'^\s+'), '').replaceAll(RegExp(r';$'), ''),
      );
    }
    buffer.write('; ');

    if (statement.condition != null) {
      buffer.write(transformExpression(statement.condition!, context: context));
    }
    buffer.write('; ');

    if (statement.increment != null) {
      buffer.write(transformExpression(statement.increment!, context: context));
    }
    buffer.write(') ');

    if (statement.body is Block) {
      buffer.write(transformBlock(statement.body as Block, context));
    } else {
      buffer.writeln('{');
      context.increaseIndent();
      buffer.writeln(transformStatement(statement.body, context: context));
      context.decreaseIndent();
      buffer.write('${context.indent}}');
    }

    return buffer.toString();
  }

  @override
  String transformForEachStatement(
    ForEachStatement statement,
    TransformerContext context,
  ) {
    final buffer = StringBuffer();
    buffer.write('${context.indent}for (auto ${statement.variableName} : ');
    buffer.write(transformExpression(statement.iterable, context: context));
    buffer.write(') ');

    if (statement.body is Block) {
      buffer.write(transformBlock(statement.body as Block, context));
    } else {
      buffer.writeln('{');
      context.increaseIndent();
      buffer.writeln(transformStatement(statement.body, context: context));
      context.decreaseIndent();
      buffer.write('${context.indent}}');
    }

    return buffer.toString();
  }

  @override
  String transformReturnStatement(
    ReturnStatement statement,
    TransformerContext context,
  ) {
    if (statement.value != null) {
      return '${context.indent}return ${transformExpression(statement.value!, context: context)};';
    }
    return '${context.indent}return;';
  }

  @override
  String transformBreakStatement(
    BreakStatement statement,
    TransformerContext context,
  ) {
    return '${context.indent}break;';
  }

  @override
  String transformContinueStatement(
    ContinueStatement statement,
    TransformerContext context,
  ) {
    return '${context.indent}continue;';
  }

  @override
  String transformFunctionDeclaration(
    FunctionDeclaration statement,
    TransformerContext context,
  ) {
    final buffer = StringBuffer();
    final returnType = transformType(statement.returnType);
    final params = statement.parameters
        .map((p) {
          return '${transformType(p.type)} ${p.name}';
        })
        .join(', ');

    buffer.writeln('${context.indent}$returnType ${statement.name}($params) {');
    context.increaseIndent();

    for (final stmt in statement.body.statements) {
      buffer.writeln(transformStatement(stmt, context: context));
    }

    context.decreaseIndent();
    buffer.write('${context.indent}}');

    return buffer.toString();
  }

  @override
  String transformInputStatement(
    InputStatement statement,
    TransformerContext context,
  ) {
    context.registerVariable(statement.variableName, statement.type);

    if (statement.inputSpec != null) {
      final lines = transformInput(
        statement.inputSpec!,
        statement.variableName,
        statement.type,
      ).split('\n');
      return lines.map((line) => '${context.indent}$line').join('\n');
    }

    return '${context.indent}cin >> ${statement.variableName};';
  }

  @override
  String transformOutputStatement(
    OutputStatement statement,
    TransformerContext context,
  ) {
    final value = transformExpression(statement.value, context: context);
    if (statement.newline) {
      return '${context.indent}cout << $value << "\\n";';
    }
    return '${context.indent}cout << $value;';
  }

  @override
  String transformAssertStatement(
    AssertStatement statement,
    TransformerContext context,
  ) {
    final condition = transformExpression(
      statement.condition,
      context: context,
    );
    return '${context.indent}assert($condition);';
  }

  @override
  String transformCommentStatement(
    CommentStatement statement,
    TransformerContext context,
  ) {
    if (statement.isMultiline) {
      return '${context.indent}/* ${statement.text} */';
    }
    return '${context.indent}// ${statement.text}';
  }

  @override
  String transformTestCaseStatement(
    TestCaseStatement statement,
    TransformerContext context,
  ) {
    final buffer = StringBuffer();

    if (statement.testCaseCount != null) {
      buffer.write(
        '${context.indent}int ${statement.testCaseVariable ?? 't'}; ',
      );
      buffer.writeln('cin >> ${statement.testCaseVariable ?? 't'};');
      buffer.writeln(
        '${context.indent}while(${statement.testCaseVariable ?? 't'}--) {',
      );
    } else if (statement.testCaseVariable != null) {
      buffer.writeln(
        '${context.indent}while(cin >> ${statement.testCaseVariable}) {',
      );
    } else {
      buffer.writeln('${context.indent}while(true) {');
    }

    context.increaseIndent();
    if (statement.body is Block) {
      for (final stmt in (statement.body as Block).statements) {
        buffer.writeln(transformStatement(stmt, context: context));
      }
    } else {
      buffer.writeln(transformStatement(statement.body, context: context));
    }
    context.decreaseIndent();

    buffer.write('${context.indent}}');
    return buffer.toString();
  }

  @override
  String transformLiteralExpression(
    LiteralExpression expression,
    TransformerContext context,
  ) {
    final value = expression.value;
    if (value is String) {
      return '"${value.replaceAll('"', '\\"')}"';
    } else if (value is bool) {
      return value ? 'true' : 'false';
    } else if (value is List) {
      final elements = value
          .map((e) {
            return transformExpression(
              LiteralExpression(value: e, type: DWTypes.inferFromValue(e)),
              context: context,
            );
          })
          .join(', ');
      return '{$elements}';
    }
    return value.toString();
  }

  @override
  String transformVariableExpression(
    VariableExpression expression,
    TransformerContext context,
  ) {
    return expression.variableName;
  }

  @override
  String transformBinaryExpression(
    BinaryExpression expression,
    TransformerContext context,
  ) {
    final left = transformExpression(expression.left, context: context);
    final right = transformExpression(expression.right, context: context);

    // Handle special CP operations
    if (expression.operator == BinaryOperator.min) {
      return 'min($left, $right)';
    } else if (expression.operator == BinaryOperator.max) {
      return 'max($left, $right)';
    } else if (expression.operator == BinaryOperator.gcd) {
      return '__gcd($left, $right)';
    }

    return '($left ${expression.operator.symbol} $right)';
  }

  @override
  String transformUnaryExpression(
    UnaryExpression expression,
    TransformerContext context,
  ) {
    final operand = transformExpression(expression.operand, context: context);
    if (expression.isPrefix) {
      return '${expression.operator.symbol}$operand';
    }
    return '$operand${expression.operator.symbol}';
  }

  @override
  String transformCallExpression(
    CallExpression expression,
    TransformerContext context,
  ) {
    final args = expression.arguments
        .map((arg) => transformExpression(arg, context: context))
        .join(', ');
    return '${expression.functionName}($args)';
  }

  @override
  String transformIndexExpression(
    IndexExpression expression,
    TransformerContext context,
  ) {
    final array = transformExpression(expression.array, context: context);
    final index = transformExpression(expression.index, context: context);
    return '$array[$index]';
  }

  @override
  String transformMemberExpression(
    MemberExpression expression,
    TransformerContext context,
  ) {
    final object = transformExpression(expression.object, context: context);
    return '$object.${expression.memberName}';
  }

  @override
  String transformAssignmentExpression(
    AssignmentExpression expression,
    TransformerContext context,
  ) {
    final target = transformExpression(expression.target, context: context);
    final value = transformExpression(expression.value, context: context);
    return '$target ${expression.operator.symbol} $value';
  }

  @override
  String transformArrayLiteralExpression(
    ArrayLiteralExpression expression,
    TransformerContext context,
  ) {
    final elements = expression.elements
        .map((e) => transformExpression(e, context: context))
        .join(', ');
    return '{$elements}';
  }

  @override
  String transformConditionalExpression(
    ConditionalExpression expression,
    TransformerContext context,
  ) {
    final condition = transformExpression(
      expression.condition,
      context: context,
    );
    final trueExpr = transformExpression(
      expression.trueExpression,
      context: context,
    );
    final falseExpr = transformExpression(
      expression.falseExpression,
      context: context,
    );
    return '($condition ? $trueExpr : $falseExpr)';
  }

  @override
  String transformCastExpression(
    CastExpression expression,
    TransformerContext context,
  ) {
    final expr = transformExpression(expression.expression, context: context);
    final type = transformType(expression.targetType);
    return 'static_cast<$type>($expr)';
  }
}

/// C++ standard version
enum CppStandard { cpp11, cpp14, cpp17, cpp20 }
