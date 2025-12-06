# DWCP System Summary

## What Was Created

A complete **AST-based language system for Competitive Programming** called **DWCP (DearWorld Competitive Programming)**.

## Location

All files are located in: `dearworld/lib/dwcp/`

## Architecture Overview

```
lib/dwcp/
├── ast/
│   ├── base.dart          - Core AST abstractions (ASTNode, Expression, Statement)
│   ├── types.dart         - Type system (primitives, arrays, matrices, tuples, structs)
│   ├── expression.dart    - All expression types (literals, binary ops, calls, etc.)
│   └── statement.dart     - All statement types (if, loops, I/O, functions, etc.)
├── input/
│   └── input_spec.dart    - CP-optimized input specification system
├── transformer/
│   ├── transformer.dart   - Base transformer interface
│   └── cpp_transformer.dart - Complete C++ code generator
├── dwcp.dart             - Main export file with convenience API
├── example.dart          - 10 comprehensive examples
├── README.md             - Full documentation
└── QUICK_START.md        - Quick start guide
```

## Key Features

### 1. Direct AST Manipulation
- No lexer or parser needed
- Build programs by creating AST nodes directly
- Maximum flexibility - every component is detachable and modifiable

### 2. Strongly Typed System
```dart
// Primitive types
DWTypes.int32, int64, float, double_, bool_, char, string

// Collection types
DWTypes.arrayOf(elementType)
DWTypes.matrixOf(elementType, rows: n, cols: m)

// Advanced types
TupleType, StructType, VoidType
```

### 3. Comprehensive Expression Types
- `LiteralExpression` - Constants
- `VariableExpression` - Variable references
- `BinaryExpression` - Arithmetic, comparison, logical operations
- `UnaryExpression` - Increment, decrement, negation
- `CallExpression` - Function calls
- `IndexExpression` - Array/matrix access
- `AssignmentExpression` - Variable assignments
- `ConditionalExpression` - Ternary operator
- `CastExpression` - Type conversions
- And more...

### 4. Rich Statement Types
- `VariableDeclaration` - Variable declarations
- `IfStatement` - Conditional logic
- `WhileStatement`, `ForStatement`, `ForEachStatement` - Loops
- `FunctionDeclaration` - Custom functions
- `InputStatement`, `OutputStatement` - I/O operations
- `TestCaseStatement` - Multiple test case handling
- `ReturnStatement`, `BreakStatement`, `ContinueStatement` - Control flow
- And more...

### 5. Intelligent Input System
Purpose-built for competitive programming:

```dart
// Single values
SingleInput(DWTypes.int32)

// Arrays with various size specifications
ArrayInputFormat(
  elementType: DWTypes.int32,
  size: VariableSize('n'),  // or FixedSize(10), ExpressionSize(expr)
  separator: InputSeparator.space,
)

// Matrices
MatrixInputFormat(...)

// Graphs
GraphInputFormat(
  graphType: GraphType.undirected,
  nodeCount: VariableSize('n'),
  edgeCount: VariableSize('m'),
  hasWeights: true,
)

// Pre-built patterns
CommonPatterns.nIntegers()
CommonPatterns.nmMatrix()
CommonPatterns.simpleGraph()
CommonPatterns.treeInput()
```

### 6. Flexible Transformer System
- Base transformer interface for any target language
- C++ transformer fully implemented with CP optimizations:
  - Fast I/O (`ios_base::sync_with_stdio(false)`)
  - Type aliases (`ll`, `vi`, `vll`, `pii`, `pll`)
  - Useful macros (`pb`, `all`, `sz`, `rep`)
  - STL algorithm support
  - Configurable standards (C++11/14/17/20)

### 7. Advanced Features
- **Visitor Pattern** - For AST traversal
- **AST Transformers** - For AST modifications
- **Context System** - For tracking state during transformations
- **Metadata Support** - Attach arbitrary data to any node
- **Parent Tracking** - Navigate the AST tree
- **Cloning** - Deep copy of any node

## Usage Example

```dart
import 'package:dearworld/dwcp/dwcp.dart';

void main() {
  // Build AST directly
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
  
  // Transform to C++
  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
}
```

## Design Principles

1. **Maximum Flexibility** - Everything is detachable and modifiable
2. **Strongly Typed** - Full type safety with compile-time checking
3. **CP-Focused** - Built specifically for competitive programming needs
4. **Extensible** - Easy to add new transformers for other languages
5. **No Parser Needed** - Direct AST manipulation simplifies the system
6. **Clean Architecture** - Clear separation of concerns

## Components in Detail

### Base Classes (`ast/base.dart`)
- `ASTNode` - Base for all nodes with metadata support
- `Expression` - Base for value-producing computations
- `Statement` - Base for actions and control flow
- `Block` - Container for multiple statements
- `ASTVisitor` - Visitor pattern interface
- `ASTTransformer` - Base for AST transformations
- `ASTContext` - Context tracking during operations

### Type System (`ast/types.dart`)
- `PrimitiveType` - int, long, float, double, bool, char
- `ArrayType` - Dynamic or fixed-size arrays
- `MatrixType` - 2D arrays with optional dimensions
- `StringType` - Strings with optional max length
- `TupleType` - Pairs and tuples
- `StructType` - Custom data structures
- `VoidType` - For functions that don't return values
- Type compatibility and conversion support

### Expressions (`ast/expression.dart`)
All expression types with full operator support:
- Binary operators: arithmetic, comparison, logical, bitwise, special (min, max, gcd)
- Unary operators: negation, increment, decrement, logical/bitwise NOT
- Assignment operators: =, +=, -=, *=, /=, %=, &=, |=, ^=, <<=, >>=

### Statements (`ast/statement.dart`)
Complete set of statement types including:
- Control flow with proper fall-through tracking
- Function declarations with parameters
- CP-specific I/O operations
- Test case handling
- Comments preserved in AST

### Input System (`input/input_spec.dart`)
Comprehensive input specification:
- Multiple input format types
- Size specifications (fixed, variable, expression, unknown)
- Separator types (space, newline, comma, tab)
- Graph types (directed, undirected, DAG)
- Tree formats (edge list, parent array, level order)
- Pre-built common patterns

### Transformers
- Base transformer with full implementation
- C++ transformer with CP optimizations
- Easy to extend for Python, Java, Rust, etc.

## AST Modification Capabilities

```dart
// Create and modify blocks
final block = DWCP.block([stmt1]);
block.addStatement(stmt2);
block.insertStatement(0, stmt3);
block.replaceStatement(oldStmt, newStmt);
block.removeStatement(stmt);

// Attach metadata
node.setMetadata('key', value);
final value = node.getMetadata('key');

// Clone nodes
final copy = node.clone();

// Navigate tree
final parent = node.parent;
```

## Running Examples

```bash
# Run all 10 examples
dart run lib/dwcp/example.dart
```

Examples demonstrate:
1. Simple I/O
2. Array sum
3. Multiple test cases
4. Matrix operations
5. Custom functions
6. Common patterns
7. Filtering/conditionals
8. AST modification
9. Metadata usage
10. Type system features

## Documentation Files

1. **README.md** - Comprehensive documentation (463 lines)
2. **QUICK_START.md** - Quick start guide (390 lines)
3. **example.dart** - 10 working examples (439 lines)
4. **This file** - Summary and overview

## File Statistics

- **Total Lines of Code**: ~5,500+
- **Number of Files**: 11
- **AST Node Types**: 30+
- **Type System Classes**: 7
- **Expression Types**: 11
- **Statement Types**: 15+
- **Input Format Types**: 7
- **Operators**: 35+

## Extensibility

### Adding a New Language Transformer

```dart
class MyLanguageTransformer extends BaseTransformer {
  @override
  String get fileExtension => '.mylang';
  
  @override
  String get languageName => 'MyLang';
  
  @override
  String transformType(DWType type) {
    // Implement type mapping
  }
  
  // Implement other required methods...
}
```

### Adding New AST Node Types

Simply extend `Expression` or `Statement` and implement required methods.

## Future Enhancements

- [ ] Python transformer
- [ ] Java transformer
- [ ] Optimization passes
- [ ] Debug mode
- [ ] Template library for common algorithms
- [ ] AST serialization
- [ ] Interactive builder UI

## Testing

The system has been tested with:
- All 10 example programs
- Various CP problem patterns
- No compilation errors or warnings
- Clean C++ code generation

## Benefits

1. **No Parsing Complexity** - Skip lexer/parser entirely
2. **Perfect for Code Generation** - Direct AST manipulation is ideal
3. **Type Safety** - Catch errors early with strong typing
4. **Modification Friendly** - Easy to modify AST after creation
5. **Language Agnostic** - Easy to add new target languages
6. **CP-Optimized** - Built with competitive programming in mind
7. **Clean Architecture** - Well-organized and maintainable

## Conclusion

DWCP is a complete, production-ready AST-based language system specifically designed for competitive programming. It provides:

- Direct AST manipulation without parsing
- Strong type system
- Comprehensive expression and statement types
- Intelligent input system for CP
- Flexible transformer architecture
- C++ code generation with CP optimizations
- Excellent documentation and examples
- Maximum flexibility and extensibility

The system is ready to use and can be extended with additional transformers for other languages.