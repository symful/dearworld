/// Workspace model for DWCP Editor
///
/// Represents a single competitive programming solution with its AST
library;

import 'dart:convert';
import 'package:dearworld/dwcp/ast/serializer.dart';

import '../../dwcp/dwcp.dart';

/// Workspace contains a complete CP solution
class Workspace {
  String id;
  String name;
  String description;
  List<Statement> statements;
  DateTime createdAt;
  DateTime modifiedAt;
  Map<String, dynamic> metadata;

  Workspace({
    required this.id,
    required this.name,
    this.description = '',
    List<Statement>? statements,
    DateTime? createdAt,
    DateTime? modifiedAt,
    Map<String, dynamic>? metadata,
  }) : statements = statements ?? [],
       createdAt = createdAt ?? DateTime.now(),
       modifiedAt = modifiedAt ?? DateTime.now(),
       metadata = metadata ?? {};

  /// Add a statement to the workspace
  void addStatement(Statement statement) {
    statements.add(statement);
    modifiedAt = DateTime.now();
  }

  /// Insert a statement at a specific index
  void insertStatement(int index, Statement statement) {
    statements.insert(index, statement);
    modifiedAt = DateTime.now();
  }

  /// Remove a statement
  void removeStatement(Statement statement) {
    statements.remove(statement);
    modifiedAt = DateTime.now();
  }

  /// Remove statement at index
  void removeStatementAt(int index) {
    if (index >= 0 && index < statements.length) {
      statements.removeAt(index);
      modifiedAt = DateTime.now();
    }
  }

  /// Replace a statement
  void replaceStatement(int index, Statement newStatement) {
    if (index >= 0 && index < statements.length) {
      statements[index] = newStatement;
      modifiedAt = DateTime.now();
    }
  }

  /// Move a statement from one position to another
  void moveStatement(int fromIndex, int toIndex) {
    if (fromIndex >= 0 &&
        fromIndex < statements.length &&
        toIndex >= 0 &&
        toIndex < statements.length) {
      final statement = statements.removeAt(fromIndex);
      statements.insert(toIndex, statement);
      modifiedAt = DateTime.now();
    }
  }

  /// Clear all statements
  void clear() {
    statements.clear();
    modifiedAt = DateTime.now();
  }

  /// Generate C++ code from this workspace
  String generateCppCode() {
    final transformer = CppTransformer();
    return transformer.transformProgram(statements);
  }

  /// Convert to JSON for serialization
  /// Uses built-in toJson() methods from AST nodes
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'modifiedAt': modifiedAt.toIso8601String(),
      'metadata': metadata,
      'statements': statements.map((s) => s.toJson()).toList(),
    };
  }

  /// Convert to JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  /// Create from JSON
  factory Workspace.fromJson(Map<String, dynamic> json) {
    return Workspace(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      modifiedAt: DateTime.parse(json['modifiedAt'] as String),
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? {}),
      statements:
          (json['statements'] as List?)
              ?.map(
                (s) => StatementSerializer.fromJson(s as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  /// Create from JSON string
  factory Workspace.fromJsonString(String jsonString) {
    return Workspace.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  /// Create a copy of this workspace
  Workspace copy({String? newId, String? newName}) {
    return Workspace(
      id: newId ?? id,
      name: newName ?? name,
      description: description,
      statements: statements.map((s) => s.clone()).toList(),
      createdAt: createdAt,
      modifiedAt: DateTime.now(),
      metadata: Map<String, dynamic>.from(metadata),
    );
  }

  /// Get the number of statements
  int get statementCount => statements.length;

  /// Check if workspace is empty
  bool get isEmpty => statements.isEmpty;

  /// Check if workspace is not empty
  bool get isNotEmpty => statements.isNotEmpty;

  @override
  String toString() => 'Workspace($name, $statementCount statements)';
}
