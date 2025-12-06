/// Comprehensive examples demonstrating DWCP usage
///
/// This file shows how to use the DWCP system to create competitive programming
/// solutions by directly manipulating the AST.
library;

import 'package:dearworld/dwcp/dwcp.dart';

/// Example 1: Simple input/output
/// Problem: Read an integer n and print n
void example1SimpleIO() {
  print('=== Example 1: Simple Input/Output ===\n');

  // Create AST nodes
  final program = [
    DWCP.varDecl('n', DWCP.int32),
    DWCP.input('n', DWCP.int32),
    DWCP.output(DWCP.variable('n', DWCP.int32)),
  ];

  // Transform to C++
  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
  print('\n');
}

/// Example 2: Array input and processing
/// Problem: Read n, then n integers, output their sum
void example2ArraySum() {
  print('=== Example 2: Array Sum ===\n');

  final program = [
    // Declare n
    DWCP.varDecl('n', DWCP.int32),
    DWCP.input('n', DWCP.int32),

    // Declare and input array
    DWCP.varDecl('arr', DWCP.array(DWCP.int32)),
    DWCP.input(
      'arr',
      DWCP.array(DWCP.int32),
      spec: ArrayInputFormat(
        elementType: DWCP.int32,
        size: VariableSize('n'),
        separator: InputSeparator.space,
      ),
    ),

    // Calculate sum
    DWCP.varDecl('sum', DWCP.int32, initializer: DWCP.int_(0)),

    // Loop to sum
    DWCP.forEach(
      'x',
      DWCP.int32,
      DWCP.variable('arr', DWCP.array(DWCP.int32)),
      DWCP.exprStmt(
        DWCP.assign(
          DWCP.variable('sum', DWCP.int32),
          DWCP.add(
            DWCP.variable('sum', DWCP.int32),
            DWCP.variable('x', DWCP.int32),
            DWCP.int32,
          ),
        ),
      ),
    ),

    // Output result
    DWCP.output(DWCP.variable('sum', DWCP.int32)),
  ];

  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
  print('\n');
}

/// Example 3: Multiple test cases
/// Problem: T test cases, each with n integers, output their max
void example3MultipleTests() {
  print('=== Example 3: Multiple Test Cases ===\n');

  final program = [
    DWCP.varDecl('t', DWCP.int32),
    DWCP.input('t', DWCP.int32),

    DWCP.testCase(
      DWCP.block([
        DWCP.varDecl('n', DWCP.int32),
        DWCP.input('n', DWCP.int32),

        DWCP.varDecl('arr', DWCP.array(DWCP.int32)),
        DWCP.input(
          'arr',
          DWCP.array(DWCP.int32),
          spec: ArrayInputFormat(
            elementType: DWCP.int32,
            size: VariableSize('n'),
          ),
        ),

        // Find max using built-in
        DWCP.varDecl(
          'maxVal',
          DWCP.int32,
          initializer: DWCP.call('*max_element', [
            DWCP.call('arr.begin', [], DWCP.void_),
            DWCP.call('arr.end', [], DWCP.void_),
          ], DWCP.int32),
        ),

        DWCP.output(DWCP.variable('maxVal', DWCP.int32)),
      ]),
      count: DWCP.variable('t', DWCP.int32),
    ),
  ];

  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
  print('\n');
}

/// Example 4: Matrix input
/// Problem: Read n×m matrix and find sum of all elements
void example4Matrix() {
  print('=== Example 4: Matrix Sum ===\n');

  final program = [
    DWCP.varDecl('n', DWCP.int32),
    DWCP.varDecl('m', DWCP.int32),
    DWCP.input('n', DWCP.int32),
    DWCP.input('m', DWCP.int32),

    DWCP.varDecl('matrix', DWCP.matrix(DWCP.int32)),
    DWCP.input(
      'matrix',
      DWCP.matrix(DWCP.int32),
      spec: MatrixInputFormat(
        elementType: DWCP.int32,
        rows: VariableSize('n'),
        cols: VariableSize('m'),
      ),
    ),

    DWCP.varDecl('sum', DWCP.int64, initializer: DWCP.longLit(0)),

    // Nested loops to sum
    DWCP.for_(
      initializer: DWCP.varDecl('i', DWCP.int32, initializer: DWCP.int_(0)),
      condition: DWCP.binary(
        DWCP.variable('i', DWCP.int32),
        BinaryOperator.lessThan,
        DWCP.variable('n', DWCP.int32),
        DWCP.bool_,
      ),
      increment: UnaryExpression(
        operator: UnaryOperator.increment,
        operand: DWCP.variable('i', DWCP.int32),
        type: DWCP.int32,
      ),
      body: DWCP.for_(
        initializer: DWCP.varDecl('j', DWCP.int32, initializer: DWCP.int_(0)),
        condition: DWCP.binary(
          DWCP.variable('j', DWCP.int32),
          BinaryOperator.lessThan,
          DWCP.variable('m', DWCP.int32),
          DWCP.bool_,
        ),
        increment: UnaryExpression(
          operator: UnaryOperator.increment,
          operand: DWCP.variable('j', DWCP.int32),
          type: DWCP.int32,
        ),
        body: DWCP.exprStmt(
          DWCP.assign(
            DWCP.variable('sum', DWCP.int64),
            DWCP.add(
              DWCP.variable('sum', DWCP.int64),
              DWCP.index(
                DWCP.index(
                  DWCP.variable('matrix', DWCP.matrix(DWCP.int32)),
                  DWCP.variable('i', DWCP.int32),
                  DWCP.array(DWCP.int32),
                ),
                DWCP.variable('j', DWCP.int32),
                DWCP.int32,
              ),
              DWCP.int64,
            ),
          ),
        ),
      ),
    ),

    DWCP.output(DWCP.variable('sum', DWCP.int64)),
  ];

  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
  print('\n');
}

/// Example 5: Custom function
/// Problem: Define gcd function and use it
void example5CustomFunction() {
  print('=== Example 5: Custom Function ===\n');

  final program = [
    // Define gcd function
    FunctionDeclaration(
      name: 'gcd',
      parameters: [
        Parameter(name: 'a', type: DWCP.int64),
        Parameter(name: 'b', type: DWCP.int64),
      ],
      returnType: DWCP.int64,
      body: Block([
        DWCP.if_(
          DWCP.binary(
            DWCP.variable('b', DWCP.int64),
            BinaryOperator.equal,
            DWCP.longLit(0),
            DWCP.bool_,
          ),
          DWCP.return_(DWCP.variable('a', DWCP.int64)),
        ),
        DWCP.return_(
          DWCP.call('gcd', [
            DWCP.variable('b', DWCP.int64),
            DWCP.binary(
              DWCP.variable('a', DWCP.int64),
              BinaryOperator.modulo,
              DWCP.variable('b', DWCP.int64),
              DWCP.int64,
            ),
          ], DWCP.int64),
        ),
      ]),
    ),

    // Use the function
    DWCP.varDecl('a', DWCP.int64),
    DWCP.varDecl('b', DWCP.int64),
    DWCP.input('a', DWCP.int64),
    DWCP.input('b', DWCP.int64),

    DWCP.varDecl(
      'result',
      DWCP.int64,
      initializer: DWCP.call('gcd', [
        DWCP.variable('a', DWCP.int64),
        DWCP.variable('b', DWCP.int64),
      ], DWCP.int64),
    ),

    DWCP.output(DWCP.variable('result', DWCP.int64)),
  ];

  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
  print('\n');
}

/// Example 6: Using common patterns
/// Problem: Standard "n integers" pattern
void example6CommonPatterns() {
  print('=== Example 6: Using Common Patterns ===\n');

  // Using the pre-built common pattern
  final pattern = CommonPatterns.nIntegers();

  print('Pattern description: ${pattern.description}');
  print('Fields:');
  for (final field in pattern.fields) {
    print('  - ${field.name}: ${field.format.description}');
  }
  print('\n');
}

/// Example 7: Conditional logic and loops
/// Problem: Find all even numbers in array
void example7Filtering() {
  print('=== Example 7: Filtering Even Numbers ===\n');

  final program = [
    DWCP.varDecl('n', DWCP.int32),
    DWCP.input('n', DWCP.int32),

    DWCP.varDecl('arr', DWCP.array(DWCP.int32)),
    DWCP.input(
      'arr',
      DWCP.array(DWCP.int32),
      spec: ArrayInputFormat(elementType: DWCP.int32, size: VariableSize('n')),
    ),

    DWCP.varDecl('even', DWCP.array(DWCP.int32)),

    DWCP.forEach(
      'x',
      DWCP.int32,
      DWCP.variable('arr', DWCP.array(DWCP.int32)),
      DWCP.if_(
        DWCP.binary(
          DWCP.binary(
            DWCP.variable('x', DWCP.int32),
            BinaryOperator.modulo,
            DWCP.int_(2),
            DWCP.int32,
          ),
          BinaryOperator.equal,
          DWCP.int_(0),
          DWCP.bool_,
        ),
        DWCP.exprStmt(
          DWCP.call('even.push_back', [
            DWCP.variable('x', DWCP.int32),
          ], DWCP.void_),
        ),
      ),
    ),

    DWCP.comment('Output even numbers'),
    DWCP.forEach(
      'x',
      DWCP.int32,
      DWCP.variable('even', DWCP.array(DWCP.int32)),
      DWCP.output(DWCP.variable('x', DWCP.int32)),
    ),
  ];

  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
  print('\n');
}

/// Example 8: AST modification
/// Demonstrates how to modify AST nodes after creation
void example8ASTModification() {
  print('=== Example 8: AST Modification ===\n');

  // Create initial block
  final block = DWCP.block([
    DWCP.varDecl('x', DWCP.int32, initializer: DWCP.int_(10)),
  ]);

  print('Initial block: ${block.statements.length} statement(s)');

  // Add more statements
  block.addStatement(DWCP.varDecl('y', DWCP.int32, initializer: DWCP.int_(20)));
  block.addStatement(
    DWCP.varDecl(
      'sum',
      DWCP.int32,
      initializer: DWCP.add(
        DWCP.variable('x', DWCP.int32),
        DWCP.variable('y', DWCP.int32),
        DWCP.int32,
      ),
    ),
  );
  block.addStatement(DWCP.output(DWCP.variable('sum', DWCP.int32)));

  print('After modification: ${block.statements.length} statement(s)');

  // Transform to C++
  final transformer = CppTransformer();
  final code = transformer.transformProgram([block]);
  print(code);
  print('\n');
}

/// Example 9: Metadata usage
/// Shows how to attach metadata to AST nodes
void example9Metadata() {
  print('=== Example 9: Metadata Usage ===\n');

  final stmt = DWCP.varDecl('x', DWCP.int32, initializer: DWCP.int_(42));

  // Attach metadata
  stmt.setMetadata('optimization_hint', 'inline');
  stmt.setMetadata('source_line', 100);
  stmt.setMetadata('author', 'DWCP');

  print('Metadata on variable declaration:');
  print('  optimization_hint: ${stmt.getMetadata('optimization_hint')}');
  print('  source_line: ${stmt.getMetadata('source_line')}');
  print('  author: ${stmt.getMetadata('author')}');
  print('\n');
}

/// Example 10: Type system
void example10TypeSystem() {
  print('=== Example 10: Type System ===\n');

  final int32 = DWTypes.int32;
  final int64 = DWTypes.int64;
  final arr = DWTypes.arrayOf(DWCP.int32);
  final matrix = DWTypes.matrixOf(DWCP.int32, rows: 10, cols: 10);

  print('Type names:');
  print('  int32: ${int32.name}');
  print('  int64: ${int64.name}');
  print('  array<int32>: ${arr.name}');
  print('  matrix<int32, 10, 10>: ${matrix.name}');
  print('\nType compatibility:');
  print('  int32 compatible with int64: ${int32.isCompatibleWith(int64)}');
  print('  int64 compatible with int32: ${int64.isCompatibleWith(int32)}');
  print('\n');
}

void main() {
  print('╔════════════════════════════════════════════════════════════╗');
  print('║  DWCP (DearWorld Competitive Programming) Examples        ║');
  print('║  AST-based Language System for Competitive Programming    ║');
  print('╚════════════════════════════════════════════════════════════╝');
  print('\n');

  // Run all examples
  example1SimpleIO();
  example2ArraySum();
  example3MultipleTests();
  example4Matrix();
  example5CustomFunction();
  example6CommonPatterns();
  example7Filtering();
  example8ASTModification();
  example9Metadata();
  example10TypeSystem();

  print('╔════════════════════════════════════════════════════════════╗');
  print('║  All examples completed!                                   ║');
  print('║  Check the generated C++ code above.                       ║');
  print('╚════════════════════════════════════════════════════════════╝');
}
