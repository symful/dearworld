/// Builtin methods for DWCP collection types
///
/// This module defines methods available on builtin types for competitive programming.
/// Since we're function-based, these are represented as callable operations on types.
library;

import 'types.dart';
import 'builtin_types.dart';

/// Represents a method that can be called on a type
class BuiltinMethod {
  final String name;
  final DWType returnType;
  final List<MethodParameter> parameters;
  final String? cppImplementation;
  final String description;

  const BuiltinMethod({
    required this.name,
    required this.returnType,
    this.parameters = const [],
    this.cppImplementation,
    required this.description,
  });

  /// Check if this method matches a given signature
  bool matchesSignature(String methodName, List<DWType> argTypes) {
    if (name != methodName) return false;
    if (parameters.length != argTypes.length) return false;

    for (int i = 0; i < parameters.length; i++) {
      if (!argTypes[i].isCompatibleWith(parameters[i].type)) {
        return false;
      }
    }
    return true;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'returnType': returnType.toJson(),
      'parameters': parameters.map((p) => p.toJson()).toList(),
      'description': description,
    };
  }
}

/// Parameter for a builtin method
class MethodParameter {
  final String name;
  final DWType type;
  final bool isOptional;
  final dynamic defaultValue;

  const MethodParameter({
    required this.name,
    required this.type,
    this.isOptional = false,
    this.defaultValue,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type.toJson(),
      'isOptional': isOptional,
      'defaultValue': defaultValue,
    };
  }
}

/// Registry of builtin methods for each type
class BuiltinMethodRegistry {
  static final Map<Type, List<BuiltinMethod>> _methods = {};

  static void registerMethod(Type typeClass, BuiltinMethod method) {
    _methods.putIfAbsent(typeClass, () => []);
    _methods[typeClass]!.add(method);
  }

  static List<BuiltinMethod> getMethodsForType(DWType type) {
    return _methods[type.runtimeType] ?? [];
  }

  static BuiltinMethod? findMethod(
    DWType type,
    String methodName,
    List<DWType> argTypes,
  ) {
    final methods = getMethodsForType(type);
    for (final method in methods) {
      if (method.matchesSignature(methodName, argTypes)) {
        return method;
      }
    }
    return null;
  }

  /// Initialize all builtin methods
  static void initialize() {
    _registerVectorMethods();
    _registerSetMethods();
    _registerMapMethods();
    _registerMultisetMethods();
    _registerPriorityQueueMethods();
    _registerQueueMethods();
    _registerDequeMethods();
    _registerStackMethods();
    _registerPairMethods();
    _registerStringMethods();
    _registerBitsetMethods();
  }

  static void _registerVectorMethods() {
    final methods = [
      BuiltinMethod(
        name: 'push_back',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Add element to the end of vector',
      ),
      BuiltinMethod(
        name: 'pop_back',
        returnType: DWTypes.void_,
        description: 'Remove last element from vector',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get the number of elements in vector',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if vector is empty',
      ),
      BuiltinMethod(
        name: 'clear',
        returnType: DWTypes.void_,
        description: 'Remove all elements from vector',
      ),
      BuiltinMethod(
        name: 'front',
        returnType: DWTypes.int32,
        description: 'Access first element',
      ),
      BuiltinMethod(
        name: 'back',
        returnType: DWTypes.int32,
        description: 'Access last element',
      ),
      BuiltinMethod(
        name: 'resize',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'n', type: DWTypes.int64)],
        description: 'Resize vector to n elements',
      ),
      BuiltinMethod(
        name: 'reserve',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'n', type: DWTypes.int64)],
        description: 'Reserve capacity for n elements',
      ),
      BuiltinMethod(
        name: 'insert',
        returnType: DWTypes.void_,
        parameters: [
          MethodParameter(name: 'pos', type: DWTypes.int64),
          MethodParameter(name: 'value', type: DWTypes.int32),
        ],
        description: 'Insert element at position',
      ),
      BuiltinMethod(
        name: 'erase',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'pos', type: DWTypes.int64)],
        description: 'Erase element at position',
      ),
    ];

    for (final method in methods) {
      registerMethod(VectorType, method);
    }
  }

  static void _registerSetMethods() {
    final methods = [
      BuiltinMethod(
        name: 'insert',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Insert element into set',
      ),
      BuiltinMethod(
        name: 'erase',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Remove element from set',
      ),
      BuiltinMethod(
        name: 'find',
        returnType: DWTypes.bool_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Check if element exists in set',
      ),
      BuiltinMethod(
        name: 'count',
        returnType: DWTypes.int64,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Count occurrences of element (0 or 1 for set)',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get number of elements in set',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if set is empty',
      ),
      BuiltinMethod(
        name: 'clear',
        returnType: DWTypes.void_,
        description: 'Remove all elements from set',
      ),
      BuiltinMethod(
        name: 'lower_bound',
        returnType: DWTypes.int32,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Find first element not less than value',
      ),
      BuiltinMethod(
        name: 'upper_bound',
        returnType: DWTypes.int32,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Find first element greater than value',
      ),
    ];

    for (final method in methods) {
      registerMethod(SetType, method);
    }
  }

  static void _registerMapMethods() {
    final methods = [
      BuiltinMethod(
        name: 'insert',
        returnType: DWTypes.void_,
        parameters: [
          MethodParameter(name: 'key', type: DWTypes.int32),
          MethodParameter(name: 'value', type: DWTypes.int32),
        ],
        description: 'Insert key-value pair into map',
      ),
      BuiltinMethod(
        name: 'erase',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'key', type: DWTypes.int32)],
        description: 'Remove element with given key',
      ),
      BuiltinMethod(
        name: 'find',
        returnType: DWTypes.bool_,
        parameters: [MethodParameter(name: 'key', type: DWTypes.int32)],
        description: 'Check if key exists in map',
      ),
      BuiltinMethod(
        name: 'count',
        returnType: DWTypes.int64,
        parameters: [MethodParameter(name: 'key', type: DWTypes.int32)],
        description: 'Count occurrences of key (0 or 1)',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get number of elements in map',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if map is empty',
      ),
      BuiltinMethod(
        name: 'clear',
        returnType: DWTypes.void_,
        description: 'Remove all elements from map',
      ),
      BuiltinMethod(
        name: 'at',
        returnType: DWTypes.int32,
        parameters: [MethodParameter(name: 'key', type: DWTypes.int32)],
        description: 'Access element with given key',
      ),
    ];

    for (final method in methods) {
      registerMethod(MapType, method);
    }
  }

  static void _registerMultisetMethods() {
    final methods = [
      BuiltinMethod(
        name: 'insert',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Insert element into multiset',
      ),
      BuiltinMethod(
        name: 'erase',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Remove one occurrence of element',
      ),
      BuiltinMethod(
        name: 'count',
        returnType: DWTypes.int64,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Count occurrences of element',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get number of elements',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if multiset is empty',
      ),
      BuiltinMethod(
        name: 'clear',
        returnType: DWTypes.void_,
        description: 'Remove all elements',
      ),
    ];

    for (final method in methods) {
      registerMethod(MultisetType, method);
    }
  }

  static void _registerPriorityQueueMethods() {
    final methods = [
      BuiltinMethod(
        name: 'push',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Insert element into priority queue',
      ),
      BuiltinMethod(
        name: 'pop',
        returnType: DWTypes.void_,
        description: 'Remove top element',
      ),
      BuiltinMethod(
        name: 'top',
        returnType: DWTypes.int32,
        description: 'Access top element',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get number of elements',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if priority queue is empty',
      ),
    ];

    for (final method in methods) {
      registerMethod(PriorityQueueType, method);
    }
  }

  static void _registerQueueMethods() {
    final methods = [
      BuiltinMethod(
        name: 'push',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Insert element at back',
      ),
      BuiltinMethod(
        name: 'pop',
        returnType: DWTypes.void_,
        description: 'Remove front element',
      ),
      BuiltinMethod(
        name: 'front',
        returnType: DWTypes.int32,
        description: 'Access front element',
      ),
      BuiltinMethod(
        name: 'back',
        returnType: DWTypes.int32,
        description: 'Access back element',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get number of elements',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if queue is empty',
      ),
    ];

    for (final method in methods) {
      registerMethod(QueueType, method);
    }
  }

  static void _registerDequeMethods() {
    final methods = [
      BuiltinMethod(
        name: 'push_back',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Insert element at back',
      ),
      BuiltinMethod(
        name: 'push_front',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Insert element at front',
      ),
      BuiltinMethod(
        name: 'pop_back',
        returnType: DWTypes.void_,
        description: 'Remove back element',
      ),
      BuiltinMethod(
        name: 'pop_front',
        returnType: DWTypes.void_,
        description: 'Remove front element',
      ),
      BuiltinMethod(
        name: 'front',
        returnType: DWTypes.int32,
        description: 'Access front element',
      ),
      BuiltinMethod(
        name: 'back',
        returnType: DWTypes.int32,
        description: 'Access back element',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get number of elements',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if deque is empty',
      ),
      BuiltinMethod(
        name: 'clear',
        returnType: DWTypes.void_,
        description: 'Remove all elements',
      ),
    ];

    for (final method in methods) {
      registerMethod(DequeType, method);
    }
  }

  static void _registerStackMethods() {
    final methods = [
      BuiltinMethod(
        name: 'push',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'value', type: DWTypes.int32)],
        description: 'Insert element on top',
      ),
      BuiltinMethod(
        name: 'pop',
        returnType: DWTypes.void_,
        description: 'Remove top element',
      ),
      BuiltinMethod(
        name: 'top',
        returnType: DWTypes.int32,
        description: 'Access top element',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get number of elements',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if stack is empty',
      ),
    ];

    for (final method in methods) {
      registerMethod(StackType, method);
    }
  }

  static void _registerPairMethods() {
    final methods = [
      BuiltinMethod(
        name: 'first',
        returnType: DWTypes.int32,
        description: 'Access first element of pair',
      ),
      BuiltinMethod(
        name: 'second',
        returnType: DWTypes.int32,
        description: 'Access second element of pair',
      ),
    ];

    for (final method in methods) {
      registerMethod(PairType, method);
    }
  }

  static void _registerStringMethods() {
    final methods = [
      BuiltinMethod(
        name: 'length',
        returnType: DWTypes.int64,
        description: 'Get string length',
      ),
      BuiltinMethod(
        name: 'size',
        returnType: DWTypes.int64,
        description: 'Get string size',
      ),
      BuiltinMethod(
        name: 'empty',
        returnType: DWTypes.bool_,
        description: 'Check if string is empty',
      ),
      BuiltinMethod(
        name: 'clear',
        returnType: DWTypes.void_,
        description: 'Clear string',
      ),
      BuiltinMethod(
        name: 'substr',
        returnType: DWTypes.string,
        parameters: [
          MethodParameter(name: 'pos', type: DWTypes.int64),
          MethodParameter(name: 'len', type: DWTypes.int64, isOptional: true),
        ],
        description: 'Get substring',
      ),
      BuiltinMethod(
        name: 'find',
        returnType: DWTypes.int64,
        parameters: [MethodParameter(name: 'str', type: DWTypes.string)],
        description: 'Find substring',
      ),
      BuiltinMethod(
        name: 'push_back',
        returnType: DWTypes.void_,
        parameters: [MethodParameter(name: 'c', type: DWTypes.char)],
        description: 'Append character',
      ),
      BuiltinMethod(
        name: 'pop_back',
        returnType: DWTypes.void_,
        description: 'Remove last character',
      ),
    ];

    for (final method in methods) {
      registerMethod(StringType, method);
    }
  }

  static void _registerBitsetMethods() {
    final methods = [
      BuiltinMethod(
        name: 'set',
        returnType: DWTypes.void_,
        parameters: [
          MethodParameter(name: 'pos', type: DWTypes.int64, isOptional: true),
        ],
        description: 'Set bit(s) to 1',
      ),
      BuiltinMethod(
        name: 'reset',
        returnType: DWTypes.void_,
        parameters: [
          MethodParameter(name: 'pos', type: DWTypes.int64, isOptional: true),
        ],
        description: 'Set bit(s) to 0',
      ),
      BuiltinMethod(
        name: 'flip',
        returnType: DWTypes.void_,
        parameters: [
          MethodParameter(name: 'pos', type: DWTypes.int64, isOptional: true),
        ],
        description: 'Flip bit(s)',
      ),
      BuiltinMethod(
        name: 'count',
        returnType: DWTypes.int64,
        description: 'Count number of set bits',
      ),
      BuiltinMethod(
        name: 'test',
        returnType: DWTypes.bool_,
        parameters: [MethodParameter(name: 'pos', type: DWTypes.int64)],
        description: 'Test if bit is set',
      ),
      BuiltinMethod(
        name: 'any',
        returnType: DWTypes.bool_,
        description: 'Check if any bit is set',
      ),
      BuiltinMethod(
        name: 'none',
        returnType: DWTypes.bool_,
        description: 'Check if no bits are set',
      ),
      BuiltinMethod(
        name: 'all',
        returnType: DWTypes.bool_,
        description: 'Check if all bits are set',
      ),
    ];

    for (final method in methods) {
      registerMethod(BitsetType, method);
    }
  }
}

/// Common CP algorithms as builtin functions
class BuiltinFunctions {
  static final List<BuiltinMethod> functions = [
    // Sorting
    BuiltinMethod(
      name: 'sort',
      returnType: DWTypes.void_,
      parameters: [MethodParameter(name: 'container', type: DWTypes.int32)],
      description: 'Sort container in ascending order',
    ),
    BuiltinMethod(
      name: 'reverse',
      returnType: DWTypes.void_,
      parameters: [MethodParameter(name: 'container', type: DWTypes.int32)],
      description: 'Reverse container elements',
    ),

    // Searching
    BuiltinMethod(
      name: 'binary_search',
      returnType: DWTypes.bool_,
      parameters: [
        MethodParameter(name: 'container', type: DWTypes.int32),
        MethodParameter(name: 'value', type: DWTypes.int32),
      ],
      description: 'Binary search for value',
    ),
    BuiltinMethod(
      name: 'lower_bound',
      returnType: DWTypes.int64,
      parameters: [
        MethodParameter(name: 'container', type: DWTypes.int32),
        MethodParameter(name: 'value', type: DWTypes.int32),
      ],
      description: 'Find first element not less than value',
    ),
    BuiltinMethod(
      name: 'upper_bound',
      returnType: DWTypes.int64,
      parameters: [
        MethodParameter(name: 'container', type: DWTypes.int32),
        MethodParameter(name: 'value', type: DWTypes.int32),
      ],
      description: 'Find first element greater than value',
    ),

    // Min/Max
    BuiltinMethod(
      name: 'min',
      returnType: DWTypes.int32,
      parameters: [
        MethodParameter(name: 'a', type: DWTypes.int32),
        MethodParameter(name: 'b', type: DWTypes.int32),
      ],
      description: 'Get minimum of two values',
    ),
    BuiltinMethod(
      name: 'max',
      returnType: DWTypes.int32,
      parameters: [
        MethodParameter(name: 'a', type: DWTypes.int32),
        MethodParameter(name: 'b', type: DWTypes.int32),
      ],
      description: 'Get maximum of two values',
    ),
    BuiltinMethod(
      name: 'min_element',
      returnType: DWTypes.int32,
      parameters: [MethodParameter(name: 'container', type: DWTypes.int32)],
      description: 'Find minimum element in container',
    ),
    BuiltinMethod(
      name: 'max_element',
      returnType: DWTypes.int32,
      parameters: [MethodParameter(name: 'container', type: DWTypes.int32)],
      description: 'Find maximum element in container',
    ),

    // Numeric
    BuiltinMethod(
      name: 'gcd',
      returnType: DWTypes.int64,
      parameters: [
        MethodParameter(name: 'a', type: DWTypes.int64),
        MethodParameter(name: 'b', type: DWTypes.int64),
      ],
      description: 'Compute greatest common divisor',
    ),
    BuiltinMethod(
      name: 'lcm',
      returnType: DWTypes.int64,
      parameters: [
        MethodParameter(name: 'a', type: DWTypes.int64),
        MethodParameter(name: 'b', type: DWTypes.int64),
      ],
      description: 'Compute least common multiple',
    ),
    BuiltinMethod(
      name: 'abs',
      returnType: DWTypes.int32,
      parameters: [MethodParameter(name: 'x', type: DWTypes.int32)],
      description: 'Get absolute value',
    ),
    BuiltinMethod(
      name: 'pow',
      returnType: DWTypes.int64,
      parameters: [
        MethodParameter(name: 'base', type: DWTypes.int64),
        MethodParameter(name: 'exp', type: DWTypes.int64),
      ],
      description: 'Compute power',
    ),
    BuiltinMethod(
      name: 'sqrt',
      returnType: DWTypes.double_,
      parameters: [MethodParameter(name: 'x', type: DWTypes.double_)],
      description: 'Compute square root',
    ),

    // Accumulation
    BuiltinMethod(
      name: 'accumulate',
      returnType: DWTypes.int64,
      parameters: [
        MethodParameter(name: 'container', type: DWTypes.int32),
        MethodParameter(name: 'init', type: DWTypes.int64, isOptional: true),
      ],
      description: 'Sum all elements',
    ),

    // Permutation
    BuiltinMethod(
      name: 'next_permutation',
      returnType: DWTypes.bool_,
      parameters: [MethodParameter(name: 'container', type: DWTypes.int32)],
      description: 'Generate next permutation',
    ),
    BuiltinMethod(
      name: 'prev_permutation',
      returnType: DWTypes.bool_,
      parameters: [MethodParameter(name: 'container', type: DWTypes.int32)],
      description: 'Generate previous permutation',
    ),

    // Other
    BuiltinMethod(
      name: 'unique',
      returnType: DWTypes.void_,
      parameters: [MethodParameter(name: 'container', type: DWTypes.int32)],
      description: 'Remove consecutive duplicates',
    ),
    BuiltinMethod(
      name: 'fill',
      returnType: DWTypes.void_,
      parameters: [
        MethodParameter(name: 'container', type: DWTypes.int32),
        MethodParameter(name: 'value', type: DWTypes.int32),
      ],
      description: 'Fill container with value',
    ),
    BuiltinMethod(
      name: 'swap',
      returnType: DWTypes.void_,
      parameters: [
        MethodParameter(name: 'a', type: DWTypes.int32),
        MethodParameter(name: 'b', type: DWTypes.int32),
      ],
      description: 'Swap two values',
    ),
  ];

  static BuiltinMethod? findFunction(String name, List<DWType> argTypes) {
    for (final func in functions) {
      if (func.matchesSignature(name, argTypes)) {
        return func;
      }
    }
    return null;
  }
}
