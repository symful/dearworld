# DWCP - DearWorld Competitive Programming

**A powerful AST-based language system designed specifically for competitive programming.**

## Overview

DWCP (DearWorld Competitive Programming) is a unique language system that allows you to create competitive programming solutions by directly manipulating Abstract Syntax Trees (AST) - no lexer or parser needed! The system is designed with maximum flexibility, allowing almost every component to be detached, modified, and recomposed.

### Key Features

- 🎯 **Direct AST Manipulation** - Build programs by creating AST nodes directly
- 🔧 **Maximum Flexibility** - Every component is detachable and modifiable
- 💪 **Strongly Typed** - Comprehensive type system optimized for CP
- 📥 **Intelligent Input System** - Purpose-built input specifications for common CP patterns
- 🔄 **Flexible Transformers** - Convert AST to target languages (C++ fully implemented)
- 🚀 **CP-Optimized** - Fast I/O, STL usage, and competitive programming best practices

## Architecture

```
DWCP
├── ast/
│   ├── base.dart          - Base classes (ASTNode, Expression, Statement)
│   ├── types.dart         - Type system (primitives, arrays, matrices, etc.)
│   ├── expression.dart    - Expression nodes (literals, binary ops, calls, etc.)
│   └── statement.dart     - Statement nodes (if, for, while, I/O, etc.)
├── input/
│   └── input_spec.dart    - Input specification system for CP
├── transformer/
│   ├── transformer.dart   - Base transformer interface
│   └── cpp_transformer.dart - C++ code generator
├── dwcp.dart             - Main export and convenience API
└── example.dart          - Comprehensive usage examples
```

## Core Concepts

### 1. AST Components

#### Expressions
Expressions are computations that produce values:
- **Literals**: `LiteralExpression` - Constants (numbers, strings, bools)
- **Variables**: `VariableExpression` - Variable references
- **Binary Operations**: `BinaryExpression` - Arithmetic, comparison, logical ops
- **Unary Operations**: `UnaryExpression` - Negation, increment, decrement
- **Function Calls**: `CallExpression` - Function invocations
- **Array Access**: `IndexExpression` - Array/matrix indexing
- **Assignments**: `AssignmentExpression` - Variable assignments
- **Conditionals**: `ConditionalExpression` - Ternary operator
- **Type Casts**: `CastExpression` - Type conversions

#### Statements
Statements are actions that don't directly produce values:
- **Variable Declaration**: `VariableDeclaration` - Declare variables
- **Control Flow**: `IfStatement`, `WhileStatement`, `ForStatement`, `ForEachStatement`
- **Functions**: `FunctionDeclaration` - Define functions
- **I/O**: `InputStatement`, `OutputStatement` - Read/write data
- **Test Cases**: `TestCaseStatement` - Handle multiple test cases
- **Comments**: `CommentStatement` - Documentation
- **Blocks**: `Block` - Group statements

### 2. Type System

The type system is strongly typed and optimized for competitive programming:

```dart
// Primitive types
DWTypes.int32       // 32-bit integer
DWTypes.int64       // 64-bit integer (long long)
DWTypes.float       // Floating point
DWTypes.double_     // Double precision
DWTypes.bool_       // Boolean
DWTypes.char        // Character
DWTypes.string      // String

// Collection types
DWTypes.arrayOf(DWTypes.int32)                    // vector<int>
DWTypes.matrixOf(DWTypes.int32, rows: 10, cols: 10) // 2D array

// Advanced types
TupleType           // Pairs, tuples
StructType          // Custom structures
```

### 3. Input Specification System

DWCP provides a powerful input specification system tailored for competitive programming:

#### Single Value
```dart
SingleInput(DWTypes.int32)
```

#### Arrays
```dart
ArrayInputFormat(
  elementType: DWTypes.int32,
  size: VariableSize('n'),  // Size from variable
  separator: InputSeparator.space,
)
```

#### Matrices
```dart
MatrixInputFormat(
  elementType: DWTypes.int32,
  rows: VariableSize('n'),
  cols: VariableSize('m'),
  separator: InputSeparator.space,
)
```

#### Graphs
```dart
GraphInputFormat(
  graphType: GraphType.undirected,
  nodeCount: VariableSize('n'),
  edgeCount: VariableSize('m'),
  hasWeights: true,
)
```

#### Common Patterns
```dart
CommonPatterns.nIntegers()        // n followed by n integers
CommonPatterns.nmMatrix()         // n, m followed by n×m matrix
CommonPatterns.simpleGraph()      // n, m followed by m edges
CommonPatterns.treeInput()        // n followed by tree edges
```

## Usage Examples

### Example 1: Simple I/O
```dart
import 'package:dearworld/dwcp/dwcp.dart';

void main() {
  final program = [
    DWCP.varDecl('n', DWCP.int32),
    DWCP.input('n', DWCP.int32),
    DWCP.output(DWCP.variable('n', DWCP.int32)),
  ];

  final transformer = CppTransformer();
  print(transformer.transformProgram(program));
}
```

**Generated C++ Code:**
```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

using namespace std;

// Type aliases for competitive programming
typedef long long ll;
typedef vector<int> vi;
typedef vector<ll> vll;
typedef pair<int, int> pii;
typedef pair<ll, ll> pll;

// Macros for convenience
#define pb push_back
#define mp make_pair
#define all(x) (x).begin(), (x).end()
#define sz(x) (int)(x).size()
#define rep(i, a, b) for(int i = a; i < (b); ++i)

int main() {
    ios_base::sync_with_stdio(false);
    cin.tie(NULL);

    int n;
    cin >> n;
    cout << n << "\n";
    return 0;
}
```

### Example 2: Array Sum
```dart
final program = [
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

  DWCP.varDecl('sum', DWCP.int32, initializer: DWCP.int_(0)),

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

  DWCP.output(DWCP.variable('sum', DWCP.int32)),
];
```

### Example 3: Multiple Test Cases
```dart
final program = [
  DWCP.varDecl('t', DWCP.int32),
  DWCP.input('t', DWCP.int32),

  DWCP.testCase(
    DWCP.block([
      // Your solution for each test case
      DWCP.varDecl('n', DWCP.int32),
      DWCP.input('n', DWCP.int32),
      DWCP.output(DWCP.variable('n', DWCP.int32)),
    ]),
    count: DWCP.variable('t', DWCP.int32),
  ),
];
```

### Example 4: Custom Functions
```dart
final program = [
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
];
```

## AST Modification

One of DWCP's most powerful features is the ability to modify AST nodes after creation:

```dart
// Create a block
final block = DWCP.block([
  DWCP.varDecl('x', DWCP.int32, initializer: DWCP.int_(10)),
]);

// Add statements dynamically
block.addStatement(
  DWCP.varDecl('y', DWCP.int32, initializer: DWCP.int_(20))
);

// Insert at specific position
block.insertStatement(0, DWCP.comment('Initialize variables'));

// Replace statements
block.replaceStatement(oldStmt, newStmt);

// Remove statements
block.removeStatement(someStmt);
```

## Metadata Support

Attach custom metadata to any AST node:

```dart
final stmt = DWCP.varDecl('x', DWCP.int32);

stmt.setMetadata('optimization_hint', 'inline');
stmt.setMetadata('source_line', 100);

if (stmt.hasMetadata('optimization_hint')) {
  final hint = stmt.getMetadata('optimization_hint');
  print('Optimization hint: $hint');
}
```

## Creating Custom Transformers

Extend the system to generate code for other languages:

```dart
class PythonTransformer extends BaseTransformer {
  @override
  String get fileExtension => '.py';

  @override
  String get languageName => 'Python';

  @override
  String transformType(DWType type) {
    // Python is dynamically typed
    return '';
  }

  @override
  String transformLiteralExpression(
    LiteralExpression expression,
    TransformerContext context,
  ) {
    if (expression.value is String) {
      return '"${expression.value}"';
    }
    return expression.value.toString();
  }

  // Implement other required methods...
}
```

## Advanced Features

### Visitor Pattern
```dart
class MyVisitor extends ASTVisitor<void> {
  @override
  void visitExpressionStatement(ExpressionStatement node) {
    print('Found expression statement');
    node.expression.accept(this);
  }

  // Implement other visit methods...
}
```

### AST Transformer
```dart
class OptimizationTransformer extends ASTTransformer {
  @override
  ASTNode visitBinaryExpression(BinaryExpression node) {
    // Optimize constant expressions
    if (node.left.isConstant && node.right.isConstant) {
      // Fold constants
      return evaluateConstant(node);
    }
    return super.visitBinaryExpression(node);
  }
}
```

### Context Tracking
```dart
final context = TransformerContext();

// Register variables
context.registerVariable('x', DWTypes.int32);

// Track custom data
context.set('loop_depth', 0);

// Create child contexts (for scoping)
final childContext = context.createChild();
```

## Best Practices

1. **Type Safety**: Always specify types explicitly for better code generation
2. **Metadata**: Use metadata to track source information for debugging
3. **Cloning**: Clone nodes when reusing them in multiple places
4. **Context**: Use context for tracking state during transformations
5. **Blocks**: Wrap multiple statements in blocks for cleaner code

## Performance Tips for Generated C++ Code

The C++ transformer automatically includes:
- Fast I/O (`ios_base::sync_with_stdio(false)`)
- Useful type aliases (`ll`, `vi`, `pii`)
- Common macros (`pb`, `all`, `sz`)
- STL algorithm support

Disable these if needed:
```dart
final transformer = CppTransformer(
  useFastIO: false,
  useTemplates: false,
  standard: CppStandard.cpp17,
);
```

## Contributing

To add support for a new language:

1. Create a new transformer class extending `BaseTransformer`
2. Implement all required methods
3. Add language-specific optimizations
4. Test with various CP problems

## Future Enhancements

- [ ] Python transformer
- [ ] Java transformer
- [ ] Rust transformer
- [ ] Optimization passes (constant folding, dead code elimination)
- [ ] Debug mode with assertions
- [ ] Interactive AST builder UI
- [ ] Template library for common algorithms
- [ ] AST serialization/deserialization

## License

Part of the DearWorld project.

## Examples

Run the comprehensive examples:
```bash
dart run lib/dwcp/example.dart
```

This will demonstrate:
- Simple I/O
- Array operations
- Multiple test cases
- Matrix handling
- Custom functions
- Common patterns
- Filtering/conditionals
- AST modification
- Metadata usage
- Type system features

---

**Happy Competitive Programming! 🚀**
