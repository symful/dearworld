/// Builtin collection types for DWCP
///
/// This module defines competitive programming focused collection types
/// like vector, map, set, priority_queue, etc.
library;

import 'types.dart';

/// Vector type (dynamic array) - most common in CP
class VectorType extends DWType {
  final DWType elementType;

  const VectorType(this.elementType);

  @override
  String get name => 'vector<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is VectorType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    // Vector is compatible with Array
    if (other is ArrayType && other.fixedSize == null) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'VectorType', 'elementType': elementType.toJson()};
  }
}

/// Set type (unique elements)
class SetType extends DWType {
  final DWType elementType;
  final bool isOrdered;

  const SetType(this.elementType, {this.isOrdered = true});

  @override
  String get name => isOrdered
      ? 'set<${elementType.name}>'
      : 'unordered_set<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is SetType) {
      return elementType.isCompatibleWith(other.elementType) &&
          isOrdered == other.isOrdered;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'SetType',
      'elementType': elementType.toJson(),
      'isOrdered': isOrdered,
    };
  }
}

/// Map type (key-value pairs)
class MapType extends DWType {
  final DWType keyType;
  final DWType valueType;
  final bool isOrdered;

  const MapType(this.keyType, this.valueType, {this.isOrdered = true});

  @override
  String get name => isOrdered
      ? 'map<${keyType.name}, ${valueType.name}>'
      : 'unordered_map<${keyType.name}, ${valueType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is MapType) {
      return keyType.isCompatibleWith(other.keyType) &&
          valueType.isCompatibleWith(other.valueType) &&
          isOrdered == other.isOrdered;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'MapType',
      'keyType': keyType.toJson(),
      'valueType': valueType.toJson(),
      'isOrdered': isOrdered,
    };
  }
}

/// Multiset type (allows duplicates, keeps count)
class MultisetType extends DWType {
  final DWType elementType;
  final bool isOrdered;

  const MultisetType(this.elementType, {this.isOrdered = true});

  @override
  String get name => isOrdered
      ? 'multiset<${elementType.name}>'
      : 'unordered_multiset<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is MultisetType) {
      return elementType.isCompatibleWith(other.elementType) &&
          isOrdered == other.isOrdered;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'MultisetType',
      'elementType': elementType.toJson(),
      'isOrdered': isOrdered,
    };
  }
}

/// Priority Queue type (heap) - common in CP for greedy algorithms
class PriorityQueueType extends DWType {
  final DWType elementType;
  final bool isMinHeap;

  const PriorityQueueType(this.elementType, {this.isMinHeap = false});

  @override
  String get name {
    if (isMinHeap) {
      return 'priority_queue<${elementType.name}, vector<${elementType.name}>, greater<${elementType.name}>>';
    }
    return 'priority_queue<${elementType.name}>';
  }

  @override
  bool isCompatibleWith(DWType other) {
    if (other is PriorityQueueType) {
      return elementType.isCompatibleWith(other.elementType) &&
          isMinHeap == other.isMinHeap;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'PriorityQueueType',
      'elementType': elementType.toJson(),
      'isMinHeap': isMinHeap,
    };
  }
}

/// Queue type (FIFO)
class QueueType extends DWType {
  final DWType elementType;

  const QueueType(this.elementType);

  @override
  String get name => 'queue<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is QueueType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'QueueType', 'elementType': elementType.toJson()};
  }
}

/// Deque type (double-ended queue)
class DequeType extends DWType {
  final DWType elementType;

  const DequeType(this.elementType);

  @override
  String get name => 'deque<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is DequeType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'DequeType', 'elementType': elementType.toJson()};
  }
}

/// Stack type (LIFO)
class StackType extends DWType {
  final DWType elementType;

  const StackType(this.elementType);

  @override
  String get name => 'stack<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is StackType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'StackType', 'elementType': elementType.toJson()};
  }
}

/// Bitset type (fixed-size array of bits)
class BitsetType extends DWType {
  final int size;

  const BitsetType(this.size);

  @override
  String get name => 'bitset<$size>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is BitsetType) {
      return size == other.size;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'BitsetType', 'size': size};
  }
}

/// Pair type (exactly 2 elements, common in CP)
class PairType extends DWType {
  final DWType firstType;
  final DWType secondType;

  const PairType(this.firstType, this.secondType);

  @override
  String get name => 'pair<${firstType.name}, ${secondType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is PairType) {
      return firstType.isCompatibleWith(other.firstType) &&
          secondType.isCompatibleWith(other.secondType);
    }
    // Pair is compatible with 2-element tuple
    if (other is TupleType && other.elementTypes.length == 2) {
      return firstType.isCompatibleWith(other.elementTypes[0]) &&
          secondType.isCompatibleWith(other.elementTypes[1]);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'PairType',
      'firstType': firstType.toJson(),
      'secondType': secondType.toJson(),
    };
  }
}

/// Graph type - specialized for CP graph problems
class GraphType extends DWType {
  final bool isDirected;
  final bool hasWeights;
  final DWType? weightType;
  final int? nodeCount;

  const GraphType({
    required this.isDirected,
    this.hasWeights = false,
    this.weightType,
    this.nodeCount,
  });

  @override
  String get name {
    final base = isDirected ? 'DirectedGraph' : 'UndirectedGraph';
    if (hasWeights && weightType != null) {
      return '$base<${weightType!.name}>';
    }
    return base;
  }

  @override
  bool isCompatibleWith(DWType other) {
    if (other is GraphType) {
      return isDirected == other.isDirected &&
          hasWeights == other.hasWeights &&
          (weightType?.isCompatibleWith(other.weightType ?? DWTypes.int32) ??
              true);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'GraphType',
      'isDirected': isDirected,
      'hasWeights': hasWeights,
      'weightType': weightType?.toJson(),
      'nodeCount': nodeCount,
    };
  }
}

/// Union-Find / Disjoint Set Union type
class DSUType extends DWType {
  final int? size;

  const DSUType({this.size});

  @override
  String get name => 'DSU';

  @override
  bool isCompatibleWith(DWType other) {
    return other is DSUType;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'DSUType', 'size': size};
  }
}

/// Segment Tree type
class SegmentTreeType extends DWType {
  final DWType elementType;
  final int? size;

  const SegmentTreeType(this.elementType, {this.size});

  @override
  String get name => 'SegmentTree<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is SegmentTreeType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'SegmentTreeType',
      'elementType': elementType.toJson(),
      'size': size,
    };
  }
}

/// Fenwick Tree / Binary Indexed Tree type
class FenwickTreeType extends DWType {
  final DWType elementType;
  final int? size;

  const FenwickTreeType(this.elementType, {this.size});

  @override
  String get name => 'FenwickTree<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is FenwickTreeType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'FenwickTreeType',
      'elementType': elementType.toJson(),
      'size': size,
    };
  }
}

/// Trie type (prefix tree)
class TrieType extends DWType {
  final int alphabetSize;

  const TrieType({this.alphabetSize = 26});

  @override
  String get name => 'Trie';

  @override
  bool isCompatibleWith(DWType other) {
    return other is TrieType;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'TrieType', 'alphabetSize': alphabetSize};
  }
}

/// Sparse Table type (for range queries)
class SparseTableType extends DWType {
  final DWType elementType;

  const SparseTableType(this.elementType);

  @override
  String get name => 'SparseTable<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is SparseTableType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'SparseTableType', 'elementType': elementType.toJson()};
  }
}

/// Extended DWTypes with builtin collection types
extension DWTypesBuiltin on DWTypes {
  // Vector types
  static VectorType vectorOf(DWType elementType) => VectorType(elementType);
  static VectorType get vi => VectorType(DWTypes.int32);
  static VectorType get vll => VectorType(DWTypes.int64);
  static VectorType get vd => VectorType(DWTypes.double_);
  static VectorType get vs => VectorType(DWTypes.string);

  // Set types
  static SetType setOf(DWType elementType, {bool ordered = true}) =>
      SetType(elementType, isOrdered: ordered);
  static SetType get si => SetType(DWTypes.int32);
  static SetType get sll => SetType(DWTypes.int64);
  static SetType get ss => SetType(DWTypes.string);

  // Map types
  static MapType mapOf(
    DWType keyType,
    DWType valueType, {
    bool ordered = true,
  }) => MapType(keyType, valueType, isOrdered: ordered);
  static MapType get mii => MapType(DWTypes.int32, DWTypes.int32);
  static MapType get msi => MapType(DWTypes.string, DWTypes.int32);
  static MapType get mis => MapType(DWTypes.int32, DWTypes.string);

  // Multiset types
  static MultisetType multisetOf(DWType elementType, {bool ordered = true}) =>
      MultisetType(elementType, isOrdered: ordered);

  // Priority Queue types
  static PriorityQueueType priorityQueueOf(
    DWType elementType, {
    bool isMinHeap = false,
  }) => PriorityQueueType(elementType, isMinHeap: isMinHeap);
  static PriorityQueueType get pqi => PriorityQueueType(DWTypes.int32);
  static PriorityQueueType get pqll => PriorityQueueType(DWTypes.int64);

  // Queue and Deque types
  static QueueType queueOf(DWType elementType) => QueueType(elementType);
  static DequeType dequeOf(DWType elementType) => DequeType(elementType);
  static StackType stackOf(DWType elementType) => StackType(elementType);

  // Pair types
  static PairType pairOf(DWType firstType, DWType secondType) =>
      PairType(firstType, secondType);
  static PairType get pii => PairType(DWTypes.int32, DWTypes.int32);
  static PairType get pll => PairType(DWTypes.int64, DWTypes.int64);
  static PairType get pis => PairType(DWTypes.int32, DWTypes.string);
  static PairType get psi => PairType(DWTypes.string, DWTypes.int32);

  // Bitset
  static BitsetType bitsetOf(int size) => BitsetType(size);

  // Graph types
  static GraphType directedGraph({bool weighted = false, DWType? weightType}) =>
      GraphType(isDirected: true, hasWeights: weighted, weightType: weightType);
  static GraphType undirectedGraph({
    bool weighted = false,
    DWType? weightType,
  }) => GraphType(
    isDirected: false,
    hasWeights: weighted,
    weightType: weightType,
  );

  // Data structure types
  static DSUType get dsu => const DSUType();
  static SegmentTreeType segmentTreeOf(DWType elementType) =>
      SegmentTreeType(elementType);
  static FenwickTreeType fenwickTreeOf(DWType elementType) =>
      FenwickTreeType(elementType);
  static TrieType get trie => const TrieType();
  static SparseTableType sparseTableOf(DWType elementType) =>
      SparseTableType(elementType);

  // Common nested types
  static VectorType get vvi => VectorType(VectorType(DWTypes.int32));
  static VectorType get vvll => VectorType(VectorType(DWTypes.int64));
  static VectorType get vpii =>
      VectorType(PairType(DWTypes.int32, DWTypes.int32));
  static VectorType get vpll =>
      VectorType(PairType(DWTypes.int64, DWTypes.int64));
}

/// Helper to deserialize builtin types from JSON
class BuiltinTypesSerializer {
  static DWType fromJson(Map<String, dynamic> json) {
    final className = json['class'] as String;

    switch (className) {
      case 'VectorType':
        return VectorType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
        );
      case 'SetType':
        return SetType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
          isOrdered: json['isOrdered'] as bool? ?? true,
        );
      case 'MapType':
        return MapType(
          DWTypes.fromJson(json['keyType'] as Map<String, dynamic>),
          DWTypes.fromJson(json['valueType'] as Map<String, dynamic>),
          isOrdered: json['isOrdered'] as bool? ?? true,
        );
      case 'MultisetType':
        return MultisetType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
          isOrdered: json['isOrdered'] as bool? ?? true,
        );
      case 'PriorityQueueType':
        return PriorityQueueType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
          isMinHeap: json['isMinHeap'] as bool? ?? false,
        );
      case 'QueueType':
        return QueueType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
        );
      case 'DequeType':
        return DequeType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
        );
      case 'StackType':
        return StackType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
        );
      case 'BitsetType':
        return BitsetType(json['size'] as int);
      case 'PairType':
        return PairType(
          DWTypes.fromJson(json['firstType'] as Map<String, dynamic>),
          DWTypes.fromJson(json['secondType'] as Map<String, dynamic>),
        );
      case 'GraphType':
        return GraphType(
          isDirected: json['isDirected'] as bool,
          hasWeights: json['hasWeights'] as bool? ?? false,
          weightType: json['weightType'] != null
              ? DWTypes.fromJson(json['weightType'] as Map<String, dynamic>)
              : null,
          nodeCount: json['nodeCount'] as int?,
        );
      case 'DSUType':
        return DSUType(size: json['size'] as int?);
      case 'SegmentTreeType':
        return SegmentTreeType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
          size: json['size'] as int?,
        );
      case 'FenwickTreeType':
        return FenwickTreeType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
          size: json['size'] as int?,
        );
      case 'TrieType':
        return TrieType(alphabetSize: json['alphabetSize'] as int? ?? 26);
      case 'SparseTableType':
        return SparseTableType(
          DWTypes.fromJson(json['elementType'] as Map<String, dynamic>),
        );
      default:
        // Fall back to base type deserialization
        return DWTypes.fromJson(json);
    }
  }
}
