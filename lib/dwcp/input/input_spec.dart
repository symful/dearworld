/// Input specification system for DWCP
///
/// This module provides a powerful and flexible way to specify input formats
/// for competitive programming problems. The system is designed to handle
/// common CP input patterns with ease.
library;

import 'package:dearworld/dwcp/ast/base.dart';

import '../ast/types.dart';

/// Base class for input specifications
/// This defines how input should be read and parsed
abstract class InputFormat {
  const InputFormat();

  /// Description of this input format
  String get description;

  /// Clone this format
  InputFormat clone();

  /// Serialize to JSON
  Map<String, dynamic> toJson();
}

/// Single value input format
/// Reads a single value of the specified type
class SingleInput extends InputFormat {
  final DWType type;

  const SingleInput(this.type);

  @override
  String get description => 'Single value of type ${type.name}';

  @override
  SingleInput clone() => SingleInput(type);

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'SingleInput', 'type': type.toJson()};
  }
}

/// Array/Vector input format
/// Reads multiple values into an array
class ArrayInputFormat extends InputFormat {
  final DWType elementType;
  final InputSize size;
  final InputSeparator separator;

  const ArrayInputFormat({
    required this.elementType,
    required this.size,
    this.separator = InputSeparator.space,
  });

  @override
  String get description =>
      'Array of ${elementType.name} with size ${size.description}, separated by ${separator.name}';

  @override
  ArrayInputFormat clone() {
    return ArrayInputFormat(
      elementType: elementType,
      size: size.clone(),
      separator: separator,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'ArrayInputFormat',
      'elementType': elementType.toJson(),
      'size': _serializeInputSize(size),
      'separator': separator.name,
    };
  }
}

/// Matrix input format
/// Reads a 2D grid of values
class MatrixInputFormat extends InputFormat {
  final DWType elementType;
  final InputSize rows;
  final InputSize cols;
  final InputSeparator separator;
  final bool rowByRow; // true: read row by row, false: read column by column

  const MatrixInputFormat({
    required this.elementType,
    required this.rows,
    required this.cols,
    this.separator = InputSeparator.space,
    this.rowByRow = true,
  });

  @override
  String get description =>
      'Matrix of ${elementType.name} (${rows.description} × ${cols.description}), '
      'separated by ${separator.name}';

  @override
  MatrixInputFormat clone() {
    return MatrixInputFormat(
      elementType: elementType,
      rows: rows.clone(),
      cols: cols.clone(),
      separator: separator,
      rowByRow: rowByRow,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'MatrixInputFormat',
      'elementType': elementType.toJson(),
      'rows': _serializeInputSize(rows),
      'cols': _serializeInputSize(cols),
      'separator': separator.name,
      'rowByRow': rowByRow,
    };
  }
}

/// Graph input format
/// Reads graph edges in various formats
/// Graph input format (adjacency list or edge list)
class GraphInputFormat implements InputFormat {
  final GraphInputType graphType;
  final InputSize nodeCount;
  final InputSize edgeCount;
  final bool hasWeights;
  final DWType? weightType;

  const GraphInputFormat({
    required this.graphType,
    required this.nodeCount,
    required this.edgeCount,
    this.hasWeights = false,
    this.weightType,
  });

  @override
  String get description =>
      '${graphType.name} graph with ${nodeCount.description} nodes and '
      '${edgeCount.description} edges${hasWeights ? ' (weighted)' : ''}';

  @override
  GraphInputFormat clone() {
    return GraphInputFormat(
      graphType: graphType,
      nodeCount: nodeCount.clone(),
      edgeCount: edgeCount.clone(),
      hasWeights: hasWeights,
      weightType: weightType,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'GraphInputFormat',
      'graphType': graphType.name,
      'nodeCount': _serializeInputSize(nodeCount),
      'edgeCount': _serializeInputSize(edgeCount),
      'hasWeights': hasWeights,
      'weightType': weightType?.toJson(),
    };
  }
}

/// Tree input format
/// Reads tree structure (special case of graph)
class TreeInputFormat extends InputFormat {
  final InputSize nodeCount;
  final TreeFormat format;
  final bool oneIndexed;

  const TreeInputFormat({
    required this.nodeCount,
    this.format = TreeFormat.edgeList,
    this.oneIndexed = true,
  });

  @override
  String get description =>
      'Tree with ${nodeCount.description} nodes in ${format.name} format';

  @override
  TreeInputFormat clone() {
    return TreeInputFormat(
      nodeCount: nodeCount.clone(),
      format: format,
      oneIndexed: oneIndexed,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'TreeInputFormat',
      'nodeCount': _serializeInputSize(nodeCount),
      'format': format.name,
      'oneIndexed': oneIndexed,
    };
  }
}

/// Multiple test cases format
class MultiTestFormat extends InputFormat {
  final InputSize testCaseCount;
  final InputFormat perTestFormat;

  const MultiTestFormat({
    required this.testCaseCount,
    required this.perTestFormat,
  });

  @override
  String get description =>
      '${testCaseCount.description} test cases, each with: ${perTestFormat.description}';

  @override
  MultiTestFormat clone() {
    return MultiTestFormat(
      testCaseCount: testCaseCount.clone(),
      perTestFormat: perTestFormat.clone(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'MultiTestFormat',
      'testCaseCount': _serializeInputSize(testCaseCount),
      'perTestFormat': perTestFormat.toJson(),
    };
  }
}

/// Custom sequential format
/// For complex input patterns with multiple fields
class SequentialInputFormat extends InputFormat {
  final List<NamedInputField> fields;

  const SequentialInputFormat(this.fields);

  @override
  String get description =>
      'Sequential input: ${fields.map((f) => f.name).join(', ')}';

  @override
  SequentialInputFormat clone() {
    return SequentialInputFormat(fields.map((f) => f.clone()).toList());
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'SequentialInputFormat',
      'fields': fields.map((f) => f.toJson()).toList(),
    };
  }
}

/// Struct/Record input format
/// Reads multiple values as a structured record
class StructInputFormat extends InputFormat {
  final String structName;
  final List<NamedInputField> fields;
  final InputSize count;

  const StructInputFormat({
    required this.structName,
    required this.fields,
    required this.count,
  });

  @override
  String get description =>
      '${count.description} records of $structName (${fields.map((f) => f.name).join(', ')})';

  @override
  StructInputFormat clone() {
    return StructInputFormat(
      structName: structName,
      fields: fields.map((f) => f.clone()).toList(),
      count: count.clone(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'StructInputFormat',
      'structName': structName,
      'fields': fields.map((f) => f.toJson()).toList(),
      'count': _serializeInputSize(count),
    };
  }
}

/// Named input field with format
class NamedInputField {
  final String name;
  final InputFormat format;

  const NamedInputField(this.name, this.format);

  NamedInputField clone() => NamedInputField(name, format.clone());

  Map<String, dynamic> toJson() {
    return {'name': name, 'format': format.toJson()};
  }
}

/// Represents the size of input data
abstract class InputSize {
  const InputSize();

  String get description;
  InputSize clone();
}

/// Fixed size (known at parse time)
class FixedSize extends InputSize {
  final int value;

  const FixedSize(this.value);

  @override
  String get description => value.toString();

  @override
  FixedSize clone() => FixedSize(value);
}

/// Size from a variable (read earlier)
class VariableSize extends InputSize {
  final String variableName;

  const VariableSize(this.variableName);

  @override
  String get description => variableName;

  @override
  VariableSize clone() => VariableSize(variableName);
}

/// Size from an expression
class ExpressionSize extends InputSize {
  final Expression expression;

  const ExpressionSize(this.expression);

  @override
  String get description => 'computed';

  @override
  ExpressionSize clone() => ExpressionSize(expression.clone());
}

/// Size is unknown (read until EOF)
class UnknownSize extends InputSize {
  const UnknownSize();

  @override
  String get description => 'until EOF';

  @override
  UnknownSize clone() => const UnknownSize();
}

/// Helper to serialize InputSize
Map<String, dynamic> _serializeInputSize(InputSize size) {
  if (size is FixedSize) {
    return {'class': 'FixedSize', 'value': size.value};
  } else if (size is VariableSize) {
    return {'class': 'VariableSize', 'variableName': size.variableName};
  } else if (size is ExpressionSize) {
    return {'class': 'ExpressionSize', 'expression': size.expression.toJson()};
  } else if (size is UnknownSize) {
    return {'class': 'UnknownSize'};
  }
  return {'class': 'UnknownSize'};
}

/// Input separator types
enum InputSeparator {
  space('space'),
  newline('newline'),
  comma('comma'),
  tab('tab'),
  none('none');

  final String name;
  const InputSeparator(this.name);
}

/// Graph input types
enum GraphInputType {
  directed('directed'),
  undirected('undirected'),
  dag('DAG');

  final String name;
  const GraphInputType(this.name);
}

/// Tree format types
enum TreeFormat {
  edgeList('edge list'),
  parentArray('parent array'),
  levelOrder('level order');

  final String name;
  const TreeFormat(this.name);
}

/// Builder class for creating input specifications fluently
class InputSpecBuilder {
  /// Create a single value input
  static SingleInput single(DWType type) => SingleInput(type);

  /// Create an array input
  static ArrayInputFormat array({
    required DWType elementType,
    required InputSize size,
    InputSeparator separator = InputSeparator.space,
  }) {
    return ArrayInputFormat(
      elementType: elementType,
      size: size,
      separator: separator,
    );
  }

  /// Create a matrix input
  static MatrixInputFormat matrix({
    required DWType elementType,
    required InputSize rows,
    required InputSize cols,
    InputSeparator separator = InputSeparator.space,
    bool rowByRow = true,
  }) {
    return MatrixInputFormat(
      elementType: elementType,
      rows: rows,
      cols: cols,
      separator: separator,
      rowByRow: rowByRow,
    );
  }

  /// Create a graph input
  static GraphInputFormat graph({
    required GraphInputType type,
    required InputSize nodeCount,
    required InputSize edgeCount,
    bool hasWeights = false,
  }) {
    return GraphInputFormat(
      graphType: type,
      nodeCount: nodeCount,
      edgeCount: edgeCount,
      hasWeights: hasWeights,
    );
  }

  /// Create a tree input
  static TreeInputFormat tree({
    required InputSize nodeCount,
    TreeFormat format = TreeFormat.edgeList,
    bool oneIndexed = true,
  }) {
    return TreeInputFormat(
      nodeCount: nodeCount,
      format: format,
      oneIndexed: oneIndexed,
    );
  }

  /// Create multiple test cases
  static MultiTestFormat multiTest({
    required InputSize testCaseCount,
    required InputFormat perTestFormat,
  }) {
    return MultiTestFormat(
      testCaseCount: testCaseCount,
      perTestFormat: perTestFormat,
    );
  }

  /// Create sequential input
  static SequentialInputFormat sequential(List<NamedInputField> fields) {
    return SequentialInputFormat(fields);
  }

  /// Create struct input
  static StructInputFormat struct({
    required String name,
    required List<NamedInputField> fields,
    required InputSize count,
  }) {
    return StructInputFormat(structName: name, fields: fields, count: count);
  }

  /// Create a fixed size
  static FixedSize fixed(int value) => FixedSize(value);

  /// Create a variable size
  static VariableSize variable(String name) => VariableSize(name);

  /// Create an expression size
  static ExpressionSize expr(Expression expression) =>
      ExpressionSize(expression);

  /// Create an unknown size (EOF)
  static UnknownSize unknown() => const UnknownSize();

  /// Create a named field
  static NamedInputField field(String name, InputFormat format) {
    return NamedInputField(name, format);
  }
}

/// Common input patterns for competitive programming
class CommonPatterns {
  /// Pattern: n followed by n integers
  static SequentialInputFormat nIntegers() {
    return SequentialInputFormat([
      NamedInputField('n', SingleInput(DWTypes.int32)),
      NamedInputField(
        'arr',
        ArrayInputFormat(
          elementType: DWTypes.int32,
          size: VariableSize('n'),
          separator: InputSeparator.space,
        ),
      ),
    ]);
  }

  /// Pattern: n, m followed by n×m matrix
  static SequentialInputFormat nmMatrix() {
    return SequentialInputFormat([
      NamedInputField('n', SingleInput(DWTypes.int32)),
      NamedInputField('m', SingleInput(DWTypes.int32)),
      NamedInputField(
        'matrix',
        MatrixInputFormat(
          elementType: DWTypes.int32,
          rows: VariableSize('n'),
          cols: VariableSize('m'),
          separator: InputSeparator.space,
        ),
      ),
    ]);
  }

  /// Pattern: t test cases, each with n followed by n integers
  static MultiTestFormat multipleArrayTests() {
    return MultiTestFormat(
      testCaseCount: VariableSize('t'),
      perTestFormat: nIntegers(),
    );
  }

  /// Pattern: n, m followed by m edges (u, v)
  static SequentialInputFormat simpleGraph({bool weighted = false}) {
    return SequentialInputFormat([
      NamedInputField('n', SingleInput(DWTypes.int32)),
      NamedInputField('m', SingleInput(DWTypes.int32)),
      NamedInputField(
        'edges',
        GraphInputFormat(
          graphType: GraphInputType.undirected,
          nodeCount: VariableSize('n'),
          edgeCount: VariableSize('m'),
          hasWeights: weighted,
        ),
      ),
    ]);
  }

  /// Pattern: n followed by n-1 edges (tree)
  static SequentialInputFormat treeInput() {
    return SequentialInputFormat([
      NamedInputField('n', SingleInput(DWTypes.int32)),
      NamedInputField(
        'tree',
        TreeInputFormat(
          nodeCount: VariableSize('n'),
          format: TreeFormat.edgeList,
        ),
      ),
    ]);
  }
}
