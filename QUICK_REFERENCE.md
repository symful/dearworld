# DWCP Editor - Quick Reference Guide

## 🚀 What's New

### Expression Builder
**Access:** Click "Edit Expression" button on any node with expressions
- **Literal**: Enter values directly (numbers, strings, booleans)
- **Variable**: Reference existing variables
- **Binary Op**: Math/logic operations (a + b, a == b, etc.)
- **Unary Op**: Single operand operations (-a, !a, etc.)
- **Function Call**: Call functions with method suggestions
- **Array Access**: Access array elements by index
- **Assignment**: Assign values to variables
- **Array Literal**: Create arrays [1, 2, 3]
- **Conditional**: Ternary operator (condition ? true : false)

### Builtin Types Available
```
Primitives: int32, int64, float, double, bool, string
Arrays: int32[], int64[], string[]
Vectors: vector<int32>, vector<int64>, vector<string>
Sets: set<int32>, set<int64>, set<string>
Maps: map<int32,int32>, map<string,int32>, map<int32,string>
Stacks: stack<int32>
Queues: queue<int32>
Priority Queues: priority_queue<int32>
```

### Common Builtin Methods
```
Container Operations:
- push_back(value)  - Add to end
- pop_back()        - Remove from end
- size()            - Get size
- empty()           - Check if empty
- clear()           - Remove all elements
- front()           - Get first element
- back()            - Get last element

Set/Map Operations:
- insert(value)     - Insert element
- erase(value)      - Remove element
- find(value)       - Find element
- count(value)      - Count occurrences

Math Functions:
- abs(x)            - Absolute value
- sqrt(x)           - Square root
- pow(x, y)         - Power
- max(a, b)         - Maximum
- min(a, b)         - Minimum
- gcd(a, b)         - Greatest common divisor
- lcm(a, b)         - Least common multiple

Algorithm Functions:
- sort(container)   - Sort elements
- reverse(container)- Reverse order
```

## 📋 Node Categories

### Declarations
- **Variable**: Declare variables with types
- **Function**: Define functions with parameters and return type

### Expressions
- All expression types (use Expression Builder to create)

### Conditionals
- **If-Else**: Conditional execution with optional else branch

### Loops
- **While Loop**: Repeat while condition is true
- **For Loop**: Classic for loop (init; condition; increment)
- **ForEach Loop**: Iterate over arrays/collections (auto-infers type)

### Input & Output
- **Input**: Read input from stdin
- **Output**: Write output to stdout

### Utilities
- **Expression**: Standalone expression statement
- **Block**: Group statements in a scope
- **Return**: Return from function
- **Break**: Exit loop
- **Continue**: Skip to next iteration
- **Comment**: Add code comments
- **Test Case**: Test case wrapper

## 💡 Tips

### ForEach Type Inference
1. Create ForEach node
2. Set iterable to array variable
3. Type is automatically inferred
4. Click "Auto-fix Type" if mismatch detected

### Expression Editing
1. Click "Edit Expression" button
2. Choose type from left palette
3. Configure on right panel
4. Use "Edit" buttons for nested expressions
5. Click "Apply" to save

### Function Calls
- Method suggestions appear automatically
- Click suggestion to auto-fill
- Add arguments as needed

## 🎯 Common Workflows

### Reading Array Input
```
1. Add Variable: name="arr", type=vector<int32>
2. Add Variable: name="n", type=int32
3. Add Input: variable="n"
4. Add ForEach: var="i", iterable="range(n)"
5. Inside loop, add Input for array elements
```

### Conditional Logic
```
1. Add If statement
2. Click "Edit Condition"
3. Build boolean expression (e.g., a > b)
4. Add statements to then branch
5. Check "Has Else Branch" if needed
6. Add statements to else branch
```

### Using Vectors
```
1. Declare: name="v", type=vector<int32>
2. Use push_back: Call expression with "push_back"
3. Get size: Call expression with "size"
4. Access elements: Use array access expression
```

## 🔧 Keyboard Shortcuts (Future)
- Ctrl+Z: Undo (in Expression Builder)
- Ctrl+Y: Redo (in Expression Builder)
- Ctrl+S: Save workspace (planned)

## 📖 Learn More
- See `FINAL_IMPROVEMENTS.md` for detailed feature list
- See `IMPROVEMENTS_SUMMARY.md` for architecture details
- Check inline help text in property editors
