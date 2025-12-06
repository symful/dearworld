/// Example usage of builtin collection types in DWCP
///
/// This demonstrates how to use vector, set, map, priority_queue, etc.
/// in your competitive programming solutions.
library;

import 'package:dearworld/dwcp/dwcp.dart';

void main() {
  print('=== DWCP Builtin Types Examples ===\n');

  // Initialize builtin methods registry
  BuiltinMethodRegistry.initialize();

  printAvailableTypes();
  print('\n');
  demonstrateVectorUsage();
  print('\n');
  demonstrateSetUsage();
  print('\n');
  demonstrateMapUsage();
  print('\n');
  demonstratePairUsage();
  print('\n');
  demonstrateGraphUsage();
}

void printAvailableTypes() {
  print('=== Available Builtin Types ===');
  print('');
  print('Collections:');
  print('  - vector<T>           : Dynamic array (most common)');
  print('  - set<T>              : Ordered unique elements');
  print('  - unordered_set<T>    : Unordered unique elements');
  print('  - map<K,V>            : Ordered key-value pairs');
  print('  - unordered_map<K,V>  : Unordered key-value pairs');
  print('  - multiset<T>         : Ordered elements with duplicates');
  print('  - priority_queue<T>   : Heap (max or min)');
  print('  - queue<T>            : FIFO queue');
  print('  - deque<T>            : Double-ended queue');
  print('  - stack<T>            : LIFO stack');
  print('  - pair<T1,T2>         : Two elements');
  print('  - bitset<N>           : Fixed-size bit array');
  print('');
  print('CP Data Structures:');
  print('  - SegmentTree<T>      : Range queries');
  print('  - FenwickTree<T>      : Binary indexed tree');
  print('  - DSU                 : Disjoint set union');
  print('  - Trie                : Prefix tree');
  print('  - SparseTable<T>      : Static RMQ');
  print('  - GraphType           : Graph representation');
}

void demonstrateVectorUsage() {
  print('=== Vector Example ===');
  print('Problem: Sum of array elements');
  print('');

  // Create vector types
  final vecInt = DWTypesBuiltin.vi; // vector<int>
  final vecLong = DWTypesBuiltin.vll; // vector<long long>
  final vecDouble = DWTypesBuiltin.vd; // vector<double>
  final vecString = DWTypesBuiltin.vs; // vector<string>

  // Create nested vectors
  final vecVecInt = DWTypesBuiltin.vvi; // vector<vector<int>>
  final vecPairInt = DWTypesBuiltin.vpii; // vector<pair<int,int>>

  print('Available vector types:');
  print('  vi   = ${vecInt.name}');
  print('  vll  = ${vecLong.name}');
  print('  vd   = ${vecDouble.name}');
  print('  vs   = ${vecString.name}');
  print('  vvi  = ${vecVecInt.name}');
  print('  vpii = ${vecPairInt.name}');
  print('');
  print('Vector methods: push_back, pop_back, size, empty, clear, front, back');
}

void demonstrateSetUsage() {
  print('=== Set Example ===');
  print('Problem: Count unique elements');
  print('');

  // Create set types
  final setInt = DWTypesBuiltin.si; // set<int>
  final setLong = DWTypesBuiltin.sll; // set<long long>
  final setString = DWTypesBuiltin.ss; // set<string>
  final unorderedSet = DWTypesBuiltin.setOf(
    DWTypes.int32,
    ordered: false,
  ); // unordered_set<int>

  print('Available set types:');
  print('  si  = ${setInt.name}');
  print('  sll = ${setLong.name}');
  print('  ss  = ${setString.name}');
  print('  unordered_set<int> = ${unorderedSet.name}');
  print('');
  print('Set methods: insert, erase, find, count, size, empty, clear');
  print('Ordered set extra: lower_bound, upper_bound');
}

void demonstrateMapUsage() {
  print('=== Map Example ===');
  print('Problem: Frequency counting');
  print('');

  // Create map types
  final mapIntInt = DWTypesBuiltin.mii; // map<int,int>
  final mapStringInt = DWTypesBuiltin.msi; // map<string,int>
  final mapIntString = DWTypesBuiltin.mis; // map<int,string>
  final unorderedMap = DWTypesBuiltin.mapOf(
    DWTypes.int32,
    DWTypes.int32,
    ordered: false,
  ); // unordered_map<int,int>

  print('Available map types:');
  print('  mii = ${mapIntInt.name}');
  print('  msi = ${mapStringInt.name}');
  print('  mis = ${mapIntString.name}');
  print('  unordered_map<int,int> = ${unorderedMap.name}');
  print('');
  print('Map methods: insert, erase, find, count, size, empty, clear, at');
}

void demonstratePairUsage() {
  print('=== Pair Example ===');
  print('Problem: Store coordinate points');
  print('');

  // Create pair types
  final pairIntInt = DWTypesBuiltin.pii; // pair<int,int>
  final pairLongLong = DWTypesBuiltin.pll; // pair<long long, long long>
  final pairIntString = DWTypesBuiltin.pis; // pair<int,string>
  final pairStringInt = DWTypesBuiltin.psi; // pair<string,int>

  // Custom pair
  final customPair = DWTypesBuiltin.pairOf(
    DWTypes.double_,
    DWTypes.string,
  ); // pair<double,string>

  print('Available pair types:');
  print('  pii = ${pairIntInt.name}');
  print('  pll = ${pairLongLong.name}');
  print('  pis = ${pairIntString.name}');
  print('  psi = ${pairStringInt.name}');
  print('  custom = ${customPair.name}');
  print('');
  print('Pair access: .first, .second');
}

void demonstrateGraphUsage() {
  print('=== Graph Example ===');
  print('Problem: Build graph adjacency list');
  print('');

  // Create graph types
  final undirectedGraph = DWTypesBuiltin.undirectedGraph();
  final directedGraph = DWTypesBuiltin.directedGraph();
  final weightedGraph = DWTypesBuiltin.undirectedGraph(
    weighted: true,
    weightType: DWTypes.int32,
  );

  print('Graph types:');
  print('  Undirected = ${undirectedGraph.name}');
  print('  Directed   = ${directedGraph.name}');
  print('  Weighted   = ${weightedGraph.name}');
  print('');
  print('Typical representation: vector<vector<int>> for adjacency list');
}

/// Example: Creating a simple program with vectors
void vectorProgramExample() {
  // Problem: Read n integers, store in vector, output sum
  // This is a simplified example showing the structure

  print('\n=== Vector Program Example ===');
  print('This would generate a program that:');
  print('1. Declares int n');
  print('2. Reads n from input');
  print('3. Creates vector<int> arr');
  print('4. Resizes arr to n elements');
  print('5. Reads array elements');
  print('6. Outputs the sum');
  print('');
  print('Key types used:');
  print('  - DWTypes.int32 for n');
  print('  - DWTypesBuiltin.vi for vector<int>');
}

/// Common CP data structures usage
void dataStructuresExample() {
  print('\n=== CP Data Structures ===');
  print('');

  // Segment Tree
  final segTree = DWTypesBuiltin.segmentTreeOf(DWTypes.int64);
  print('Segment Tree: ${segTree.name}');

  // Fenwick Tree / BIT
  final fenwickTree = DWTypesBuiltin.fenwickTreeOf(DWTypes.int64);
  print('Fenwick Tree: ${fenwickTree.name}');

  // DSU / Union-Find
  final dsu = DWTypesBuiltin.dsu;
  print('DSU: ${dsu.name}');

  // Trie
  final trie = DWTypesBuiltin.trie;
  print('Trie: ${trie.name}');

  // Sparse Table
  final sparseTable = DWTypesBuiltin.sparseTableOf(DWTypes.int32);
  print('Sparse Table: ${sparseTable.name}');

  // Priority Queue (heap)
  final maxHeap = DWTypesBuiltin.priorityQueueOf(DWTypes.int32);
  final minHeap = DWTypesBuiltin.priorityQueueOf(
    DWTypes.int32,
    isMinHeap: true,
  );
  print('Max Heap: ${maxHeap.name}');
  print('Min Heap: ${minHeap.name}');

  // Multiset
  final multiset = DWTypesBuiltin.multisetOf(DWTypes.int32);
  print('Multiset: ${multiset.name}');

  // Deque
  final deque = DWTypesBuiltin.dequeOf(DWTypes.int32);
  print('Deque: ${deque.name}');

  // Stack and Queue
  final stack = DWTypesBuiltin.stackOf(DWTypes.int32);
  final queue = DWTypesBuiltin.queueOf(DWTypes.int32);
  print('Stack: ${stack.name}');
  print('Queue: ${queue.name}');

  // Bitset
  final bitset = DWTypesBuiltin.bitsetOf(1000);
  print('Bitset: ${bitset.name}');
}
