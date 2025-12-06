import 'package:flutter/material.dart';
import 'dwcp_editor/dwcp_editor.dart';
import 'dwcp/dwcp.dart';

void main() {
  // Initialize builtin methods registry for type checking
  BuiltinMethodRegistry.initialize();

  runApp(const DWCPEditorApp());
}
