# DWCP Quick Start Guide

Get started with DWCP (DearWorld Competitive Programming) in 5 minutes!

## What is DWCP?

DWCP is a unique AST-based language system for competitive programming where you build programs by directly creating Abstract Syntax Tree nodes - no parsing required!

## Installation

Add to your Dart project:

```dart
import 'package:dearworld/dwcp/dwcp.dart';
```

## Your First Program

### Problem: Read two integers and output their sum

```dart
import 'package:dearworld/dwcp/dwcp.dart';

void main() {
  // Build the AST directly
  final program = [
    // Declare variables
    DWCP.varDecl('a', DWCP.int32),
    DWCP.varDecl('b', DWCP.int32),
    
    // Read input
    DWCP.input('a', DWCP.int32),
    DWCP.input('b', DWCP.int32),
    
    // Calculate sum
    DWCP.varDecl(
      'sum',
      DWCP.int32,
      initializer: DWCP.add(
        DWCP.variable('a', DWCP.int32),
        DWCP.variable('b', DWCP.int32),
        DWCP.int32,
      ),
    ),
    
    // Output result
    DWCP.output(DWCP.variable('sum', DWCP.int32)),
  ];
  
  // Transform to C++
  final transformer = CppTransformer();
  final code = transformer.transformProgram(program);
  print(code);
}
```

**Output:**
```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

using namespace std;

// Type aliases for competitive programming
typedef long long ll;
typedef vector<int> vi;
// ... more aliases

int main() {
    ios_base::sync_with_stdio(false);
    cin.tie(NULL);

    int a;
    int b;
    cin >> a;
    cin >> b;
    int sum = (a + b);
    cout << sum << "\n";
    return 0;
}
```

## Common Patterns

### Pattern 1: Array Input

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
];
```

### Pattern 2: Multiple Test Cases

```dart
final program = [
  DWCP.varDecl('t', DWCP.int32),
  DWCP.input('t', DWCP.int32),
  
  DWCP.testCase(
    DWCP.block([
      // Your solution here
      DWCP.varDecl('n', DWCP.int32),
      DWCP.input('n', DWCP.int32),
      DWCP.output(DWCP.variable('n', DWCP.int32)),
    ]),
    count: DWCP.variable('t', DWCP.int32),
  ),
];
```

### Pattern 3: Loop Through Array

```dart
DWCP.forEach(
  'x',
  DWCP.int32,
  DWCP.variable('arr', DWCP.array(DWCP.int32)),
  DWCP.block([
    DWCP.output(DWCP.variable('x', DWCP.int32)),
  ]),
)
```

### Pattern 4: Matrix Input

```dart
DWCP.varDecl('matrix', DWCP.matrix(DWCP.int32)),
DWCP.input(
  'matrix',
  DWCP.matrix(DWCP.int32),
  spec: MatrixInputFormat(
    elementType: DWCP.int32,
    rows: VariableSize('n'),
    cols: VariableSize('m'),
  ),
)
```

### Pattern 5: If-Else

```dart
DWCP.if_(
  DWCP.binary(
    DWCP.variable('x', DWCP.int32),
    BinaryOperator.greaterThan,
    DWCP.int_(0),
    DWCP.bool_,
  ),
  DWCP.output(DWCP.str("Positive")),
  elseBranch: DWCP.output(DWCP.str("Non-positive")),
)
```

## Available Types

```dart
DWCP.int32      // int
DWCP.int64      // long long
DWCP.long       // alias for int64
DWCP.double_    // double
DWCP.bool_      // bool
DWCP.char       // char
DWCP.string     // string

// Collections
DWCP.array(DWCP.int32)           // vector<int>
DWCP.matrix(DWCP.int32)          // vector<vector<int>>
```

## Common Operations

### Arithmetic
```dart
DWCP.add(left, right, type)
DWCP.subtract(left, right, type)
DWCP.multiply(left, right, type)
DWCP.divide(left, right, type)
```

### Comparison
```dart
BinaryOperator.equal          // ==
BinaryOperator.notEqual       // !=
BinaryOperator.lessThan       // <
BinaryOperator.greaterThan    // >
BinaryOperator.lessThanOrEqual    // <=
BinaryOperator.greaterThanOrEqual // >=
```

### Assignment
```dart
DWCP.assign(target, value)
```

### Function Calls
```dart
DWCP.call('functionName', [arg1, arg2], returnType)
```

## Quick Reference Card

| Task | Code |
|------|------|
| Declare variable | `DWCP.varDecl('x', type)` |
| Declare with init | `DWCP.varDecl('x', type, initializer: expr)` |
| Read input | `DWCP.input('x', type)` |
| Write output | `DWCP.output(expr)` |
| Variable reference | `DWCP.variable('x', type)` |
| Integer literal | `DWCP.int_(42)` |
| String literal | `DWCP.str("hello")` |
| If statement | `DWCP.if_(condition, thenBranch)` |
| While loop | `DWCP.while_(condition, body)` |
| For-each | `DWCP.forEach(varName, type, iterable, body)` |
| Block | `DWCP.block([stmt1, stmt2, ...])` |
| Comment | `DWCP.comment('text')` |
| Return | `DWCP.return_(expr)` |
| Break | `DWCP.break_()` |
| Continue | `DWCP.continue_()` |

## Pre-built Input Patterns

```dart
// Pattern: n followed by n integers
CommonPatterns.nIntegers()

// Pattern: n, m followed by n×m matrix
CommonPatterns.nmMatrix()

// Pattern: multiple test cases with n integers each
CommonPatterns.multipleArrayTests()

// Pattern: graph input (n nodes, m edges)
CommonPatterns.simpleGraph()

// Pattern: tree input
CommonPatterns.treeInput()
```

## Tips

1. **Always specify types explicitly** - Better code generation
2. **Use blocks for multiple statements** - Cleaner C++ output
3. **Leverage input specs** - Automatic array/matrix reading
4. **Clone nodes when reusing** - Avoid parent conflicts

## Examples to Try

Run the comprehensive examples:
```bash
dart run lib/dwcp/example.dart
```

This demonstrates:
- Simple I/O
- Array operations
- Multiple test cases
- Matrix handling
- Custom functions
- And more!

## Next Steps

1. Read the full [README.md](README.md) for detailed documentation
2. Explore [example.dart](example.dart) for more examples
3. Check the API documentation for all available nodes
4. Create your own transformer for other languages!

## Common Competitive Programming Templates

### Template 1: Single Test Case with Array
```dart
final program = [
  DWCP.varDecl('n', DWCP.int32),
  DWCP.input('n', DWCP.int32),
  
  DWCP.varDecl('arr', DWCP.array(DWCP.int32)),
  DWCP.input('arr', DWCP.array(DWCP.int32),
    spec: ArrayInputFormat(
      elementType: DWCP.int32,
      size: VariableSize('n'),
    ),
  ),
  
  // Your solution here
];
```

### Template 2: Multiple Test Cases
```dart
final program = [
  DWCP.varDecl('t', DWCP.int32),
  DWCP.input('t', DWCP.int32),
  
  DWCP.testCase(
    DWCP.block([
      // Your solution per test case
    ]),
    count: DWCP.variable('t', DWCP.int32),
  ),
];
```

### Template 3: Graph Problems
```dart
final program = [
  DWCP.varDecl('n', DWCP.int32),
  DWCP.varDecl('m', DWCP.int32),
  DWCP.input('n', DWCP.int32),
  DWCP.input('m', DWCP.int32),
  
  // Read edges
  DWCP.for_(
    initializer: DWCP.varDecl('i', DWCP.int32, initializer: DWCP.int_(0)),
    condition: DWCP.binary(
      DWCP.variable('i', DWCP.int32),
      BinaryOperator.lessThan,
      DWCP.variable('m', DWCP.int32),
      DWCP.bool_,
    ),
    increment: UnaryExpression(
      operator: UnaryOperator.increment,
      operand: DWCP.variable('i', DWCP.int32),
      type: DWCP.int32,
    ),
    body: DWCP.block([
      DWCP.varDecl('u', DWCP.int32),
      DWCP.varDecl('v', DWCP.int32),
      DWCP.input('u', DWCP.int32),
      DWCP.input('v', DWCP.int32),
      // Process edge (u, v)
    ]),
  ),
];
```

## Troubleshooting

**Q: How do I create a for loop?**
```dart
DWCP.for_(
  initializer: DWCP.varDecl('i', DWCP.int32, initializer: DWCP.int_(0)),
  condition: DWCP.binary(
    DWCP.variable('i', DWCP.int32),
    BinaryOperator.lessThan,
    DWCP.int_(n),
    DWCP.bool_,
  ),
  increment: UnaryExpression(
    operator: UnaryOperator.increment,
    operand: DWCP.variable('i', DWCP.int32),
    type: DWCP.int32,
  ),
  body: // your loop body
)
```

**Q: How do I access array elements?**
```dart
DWCP.index(
  DWCP.variable('arr', DWCP.array(DWCP.int32)),
  DWCP.variable('i', DWCP.int32),
  DWCP.int32,
)
```

**Q: How do I call STL functions?**
```dart
DWCP.call('sort', [
  DWCP.call('arr.begin', [], DWCP.void_),
  DWCP.call('arr.end', [], DWCP.void_),
], DWCP.void_)
```

---

**Happy Competitive Programming with DWCP! 🚀**