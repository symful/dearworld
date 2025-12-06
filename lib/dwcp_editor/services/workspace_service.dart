/// Workspace service for DWCP Editor
///
/// Handles saving, loading, and caching of workspaces
library;

import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workspace.dart';

/// Service for managing workspaces
class WorkspaceService {
  static const String _currentWorkspaceKey = 'current_workspace_id';
  static const String _workspaceListKey = 'workspace_list';
  static const String _workspaceDirectory = 'dwcp_workspaces';

  /// Get the directory where workspaces are stored
  Future<Directory> getWorkspaceDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final workspaceDir = Directory('${appDir.path}/$_workspaceDirectory');

    if (!await workspaceDir.exists()) {
      await workspaceDir.create(recursive: true);
    }

    return workspaceDir;
  }

  /// Get the file path for a workspace
  Future<String> getWorkspaceFilePath(String workspaceId) async {
    final dir = await getWorkspaceDirectory();
    return '${dir.path}/$workspaceId.dwcp';
  }

  /// Save a workspace to disk
  Future<void> saveWorkspace(Workspace workspace) async {
    final filePath = await getWorkspaceFilePath(workspace.id);
    final file = File(filePath);

    // Serialize workspace to JSON
    final jsonString = workspace.toJsonString();

    // Write to file
    await file.writeAsString(jsonString);

    // Update workspace list
    await _updateWorkspaceList(workspace);
  }

  /// Load a workspace from disk
  Future<Workspace?> loadWorkspace(String workspaceId) async {
    try {
      final filePath = await getWorkspaceFilePath(workspaceId);
      final file = File(filePath);

      if (!await file.exists()) {
        return null;
      }

      final jsonString = await file.readAsString();
      return Workspace.fromJsonString(jsonString);
    } catch (e) {
      print('Error loading workspace: $e');
      return null;
    }
  }

  /// Delete a workspace
  Future<bool> deleteWorkspace(String workspaceId) async {
    try {
      final filePath = await getWorkspaceFilePath(workspaceId);
      final file = File(filePath);

      if (await file.exists()) {
        await file.delete();
      }

      // Remove from workspace list
      await _removeFromWorkspaceList(workspaceId);

      return true;
    } catch (e) {
      print('Error deleting workspace: $e');
      return false;
    }
  }

  /// Get all workspace metadata (id, name, description)
  Future<List<WorkspaceMetadata>> getAllWorkspaces() async {
    final prefs = await SharedPreferences.getInstance();
    final listJson = prefs.getString(_workspaceListKey);

    if (listJson == null) {
      return [];
    }

    final List<dynamic> list = jsonDecode(listJson) as List;
    return list
        .map((item) => WorkspaceMetadata.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Update workspace list with new/modified workspace
  Future<void> _updateWorkspaceList(Workspace workspace) async {
    final prefs = await SharedPreferences.getInstance();
    final workspaces = await getAllWorkspaces();

    // Remove existing entry if present
    workspaces.removeWhere((w) => w.id == workspace.id);

    // Add new entry
    workspaces.add(
      WorkspaceMetadata(
        id: workspace.id,
        name: workspace.name,
        description: workspace.description,
        modifiedAt: workspace.modifiedAt,
        statementCount: workspace.statementCount,
      ),
    );

    // Sort by modified date (newest first)
    workspaces.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));

    // Save to preferences
    final listJson = jsonEncode(workspaces.map((w) => w.toJson()).toList());
    await prefs.setString(_workspaceListKey, listJson);
  }

  /// Remove workspace from list
  Future<void> _removeFromWorkspaceList(String workspaceId) async {
    final prefs = await SharedPreferences.getInstance();
    final workspaces = await getAllWorkspaces();

    workspaces.removeWhere((w) => w.id == workspaceId);

    final listJson = jsonEncode(workspaces.map((w) => w.toJson()).toList());
    await prefs.setString(_workspaceListKey, listJson);
  }

  /// Save current workspace ID to cache
  Future<void> setCurrentWorkspace(String workspaceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentWorkspaceKey, workspaceId);
  }

  /// Get current workspace ID from cache
  Future<String?> getCurrentWorkspaceId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentWorkspaceKey);
  }

  /// Load the current workspace (cached)
  Future<Workspace?> loadCurrentWorkspace() async {
    final workspaceId = await getCurrentWorkspaceId();
    if (workspaceId == null) {
      return null;
    }
    return loadWorkspace(workspaceId);
  }

  /// Auto-save the workspace (cache to memory and periodically save to disk)
  Future<void> autoSave(Workspace workspace) async {
    await saveWorkspace(workspace);
    await setCurrentWorkspace(workspace.id);
  }

  /// Export workspace to a file
  Future<String> exportWorkspace(Workspace workspace, String exportPath) async {
    final file = File(exportPath);
    final jsonString = workspace.toJsonString();
    await file.writeAsString(jsonString);
    return exportPath;
  }

  /// Import workspace from a file
  Future<Workspace?> importWorkspace(String importPath) async {
    try {
      final file = File(importPath);
      if (!await file.exists()) {
        return null;
      }

      final jsonString = await file.readAsString();
      final workspace = Workspace.fromJsonString(jsonString);

      // Generate new ID to avoid conflicts
      workspace.id = DateTime.now().millisecondsSinceEpoch.toString();

      // Save the imported workspace
      await saveWorkspace(workspace);

      return workspace;
    } catch (e) {
      print('Error importing workspace: $e');
      return null;
    }
  }

  /// Create a new empty workspace
  Future<Workspace> createNewWorkspace({String? name}) async {
    final workspace = Workspace(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name ?? 'Untitled ${DateTime.now().toString().substring(0, 10)}',
      description: '',
    );

    await saveWorkspace(workspace);
    await setCurrentWorkspace(workspace.id);

    return workspace;
  }

  /// Duplicate a workspace
  Future<Workspace> duplicateWorkspace(Workspace original) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final workspace = original.copy(
      newId: timestamp,
      newName: '${original.name} (Copy)',
    );

    await saveWorkspace(workspace);

    return workspace;
  }

  /// Check if a workspace exists
  Future<bool> workspaceExists(String workspaceId) async {
    final filePath = await getWorkspaceFilePath(workspaceId);
    final file = File(filePath);
    return file.exists();
  }

  /// Get workspace count
  Future<int> getWorkspaceCount() async {
    final workspaces = await getAllWorkspaces();
    return workspaces.length;
  }

  /// Clear all workspaces (for testing/reset)
  Future<void> clearAllWorkspaces() async {
    final dir = await getWorkspaceDirectory();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_workspaceListKey);
    await prefs.remove(_currentWorkspaceKey);
  }
}

/// Lightweight metadata for workspace listing
class WorkspaceMetadata {
  final String id;
  final String name;
  final String description;
  final DateTime modifiedAt;
  final int statementCount;

  WorkspaceMetadata({
    required this.id,
    required this.name,
    required this.description,
    required this.modifiedAt,
    required this.statementCount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'modifiedAt': modifiedAt.toIso8601String(),
      'statementCount': statementCount,
    };
  }

  factory WorkspaceMetadata.fromJson(Map<String, dynamic> json) {
    return WorkspaceMetadata(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      modifiedAt: DateTime.parse(json['modifiedAt'] as String),
      statementCount: json['statementCount'] as int? ?? 0,
    );
  }

  @override
  String toString() => 'WorkspaceMetadata($name, $statementCount stmts)';
}
