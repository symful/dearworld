/// Type system for DWCP (DearWorld Competitive Programming)
/// Strongly typed system designed for competitive programming needs
library;

import 'builtin_types.dart';

abstract class DWType {
  const DWType();

  /// Get the string representation of this type
  String get name;

  /// Check if this type is compatible with another type
  bool isCompatibleWith(DWType other);

  /// Check if this type can be implicitly converted to another type
  bool canImplicitlyConvertTo(DWType other) => isCompatibleWith(other);

  /// Serialize this type to JSON
  Map<String, dynamic> toJson();

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DWType && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}

/// Primitive types commonly used in CP
class PrimitiveType extends DWType {
  final String _name;
  final int? bitSize;
  final bool isSigned;

  const PrimitiveType(this._name, {this.bitSize, this.isSigned = true});

  @override
  String get name => _name;

  @override
  bool isCompatibleWith(DWType other) {
    if (other is PrimitiveType) {
      // Same type is always compatible
      if (_name == other._name) return true;

      // Numeric type compatibility
      if (_isNumeric && other._isNumeric) {
        // Allow implicit conversion from smaller to larger types
        if (bitSize != null && other.bitSize != null) {
          return bitSize! <= other.bitSize!;
        }
      }
    }
    return false;
  }

  bool get _isNumeric =>
      _name.contains('int') ||
      _name.contains('long') ||
      _name.contains('float') ||
      _name.contains('double');

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'PrimitiveType',
      'name': _name,
      'bitSize': bitSize,
      'isSigned': isSigned,
    };
  }
}

/// Array/Vector type for collections
class ArrayType extends DWType {
  final DWType elementType;
  final int? fixedSize;

  const ArrayType(this.elementType, {this.fixedSize});

  @override
  String get name => fixedSize != null
      ? 'array<${elementType.name}, $fixedSize>'
      : 'array<${elementType.name}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is ArrayType) {
      // Check element type compatibility
      if (!elementType.isCompatibleWith(other.elementType)) return false;

      // If both have fixed sizes, they must match
      if (fixedSize != null && other.fixedSize != null) {
        return fixedSize == other.fixedSize;
      }

      return true;
    }
    // Array is compatible with Vector
    if (other is VectorType) {
      return elementType.isCompatibleWith(other.elementType);
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'ArrayType',
      'elementType': elementType.toJson(),
      'fixedSize': fixedSize,
    };
  }
}

/// Matrix type (2D array)
class MatrixType extends DWType {
  final DWType elementType;
  final int? rows;
  final int? cols;

  const MatrixType(this.elementType, {this.rows, this.cols});

  @override
  String get name {
    if (rows != null && cols != null) {
      return 'matrix<${elementType.name}, $rows, $cols>';
    } else if (rows != null) {
      return 'matrix<${elementType.name}, $rows, *>';
    }
    return 'matrix<${elementType.name}>';
  }

  @override
  bool isCompatibleWith(DWType other) {
    if (other is MatrixType) {
      if (!elementType.isCompatibleWith(other.elementType)) return false;

      // Check dimension compatibility
      if (rows != null && other.rows != null && rows != other.rows) {
        return false;
      }
      if (cols != null && other.cols != null && cols != other.cols) {
        return false;
      }

      return true;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'MatrixType',
      'elementType': elementType.toJson(),
      'rows': rows,
      'cols': cols,
    };
  }
}

/// String type
class StringType extends DWType {
  final int? maxLength;

  const StringType({this.maxLength});

  @override
  String get name => maxLength != null ? 'string<$maxLength>' : 'string';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is StringType) {
      if (maxLength != null && other.maxLength != null) {
        return maxLength! <= other.maxLength!;
      }
      return true;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'StringType', 'maxLength': maxLength};
  }
}

/// Tuple type for multiple values
class TupleType extends DWType {
  final List<DWType> elementTypes;

  const TupleType(this.elementTypes);

  @override
  String get name => 'tuple<${elementTypes.map((t) => t.name).join(', ')}>';

  @override
  bool isCompatibleWith(DWType other) {
    if (other is TupleType) {
      if (elementTypes.length != other.elementTypes.length) return false;

      for (int i = 0; i < elementTypes.length; i++) {
        if (!elementTypes[i].isCompatibleWith(other.elementTypes[i])) {
          return false;
        }
      }
      return true;
    }
    return false;
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'TupleType',
      'elementTypes': elementTypes.map((t) => t.toJson()).toList(),
    };
  }
}

/// Struct/Record type for custom data structures
class StructType extends DWType {
  final String structName;
  final Map<String, DWType> fields;

  const StructType(this.structName, this.fields);

  @override
  String get name => structName;

  @override
  bool isCompatibleWith(DWType other) {
    if (other is StructType && structName == other.structName) {
      // Check if all fields are compatible
      for (var entry in fields.entries) {
        final otherField = other.fields[entry.key];
        if (otherField == null) return false;
        if (!entry.value.isCompatibleWith(otherField)) return false;
      }
      return true;
    }
    return false;
  }

  DWType? getFieldType(String fieldName) => fields[fieldName];

  @override
  Map<String, dynamic> toJson() {
    return {
      'class': 'StructType',
      'structName': structName,
      'fields': fields.map((k, v) => MapEntry(k, v.toJson())),
    };
  }
}

/// Void type (for statements that don't return values)
class VoidType extends DWType {
  const VoidType();

  @override
  String get name => 'void';

  @override
  bool isCompatibleWith(DWType other) => other is VoidType;

  @override
  Map<String, dynamic> toJson() {
    return {'class': 'VoidType', 'name': 'void'};
  }
}

/// Common type definitions for convenience
class DWTypes {
  // Integers
  static const int32 = PrimitiveType('int32', bitSize: 32);
  static const int64 = PrimitiveType('int64', bitSize: 64);
  static const uint32 = PrimitiveType('uint32', bitSize: 32, isSigned: false);
  static const uint64 = PrimitiveType('uint64', bitSize: 64, isSigned: false);

  // Aliases for convenience
  static const int_ = int32;
  static const long = int64;

  // Floating point
  static const float = PrimitiveType('float', bitSize: 32);
  static const double_ = PrimitiveType('double', bitSize: 64);

  // Boolean
  static const bool_ = PrimitiveType('bool', bitSize: 1);

  // Character
  static const char = PrimitiveType('char', bitSize: 8);

  // String
  static const string = StringType();

  // Void
  static const void_ = VoidType();

  // Common collections
  static VectorType arrayOf(DWType elementType, {int? size}) =>
      VectorType(elementType);

  static MatrixType matrixOf(DWType elementType, {int? rows, int? cols}) =>
      MatrixType(elementType, rows: rows, cols: cols);

  static TupleType tupleOf(List<DWType> types) => TupleType(types);

  // Type inference helper
  static DWType inferFromValue(dynamic value) {
    if (value is int) return int64;
    if (value is double) return double_;
    if (value is bool) return bool_;
    if (value is String) return string;
    if (value is List) {
      if (value.isEmpty) return VectorType(int32);
      return VectorType(inferFromValue(value.first));
    }
    return void_;
  }

  /// Deserialize a type from JSON
  static DWType fromJson(Map<String, dynamic> json) {
    final className = json['class'] as String;

    switch (className) {
      case 'PrimitiveType':
        final name = json['name'] as String;
        switch (name) {
          case 'int32':
            return int32;
          case 'int64':
          case 'long':
            return int64;
          case 'uint32':
            return uint32;
          case 'uint64':
            return uint64;
          case 'float':
            return float;
          case 'double':
            return double_;
          case 'bool':
            return bool_;
          case 'char':
            return char;
          default:
            return int32;
        }
      case 'ArrayType':
        return ArrayType(
          fromJson(json['elementType'] as Map<String, dynamic>),
          fixedSize: json['fixedSize'] as int?,
        );
      case 'MatrixType':
        return MatrixType(
          fromJson(json['elementType'] as Map<String, dynamic>),
          rows: json['rows'] as int?,
          cols: json['cols'] as int?,
        );
      case 'StringType':
        return StringType(maxLength: json['maxLength'] as int?);
      case 'TupleType':
        return TupleType(
          (json['elementTypes'] as List)
              .map((t) => fromJson(t as Map<String, dynamic>))
              .toList(),
        );
      case 'StructType':
        return StructType(
          json['structName'] as String,
          (json['fields'] as Map<String, dynamic>).map(
            (k, v) => MapEntry(k, fromJson(v as Map<String, dynamic>)),
          ),
        );
      case 'VoidType':
        return void_;
      default:
        // Try to deserialize as a builtin type
        try {
          return BuiltinTypesSerializer.fromJson(json);
        } catch (e) {
          return int32;
        }
    }
  }
}
