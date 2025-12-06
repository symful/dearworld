/// DWCP Editor - Visual Editor for Competitive Programming
///
/// Main entry file for the DWCP visual editor application

library;

// Models
export 'models/workspace.dart';
export 'models/node_types.dart';

// Services
export 'services/workspace_service.dart';

// Widgets
export 'widgets/node_palette.dart';
export 'widgets/ast_tree_view.dart';
export 'widgets/property_editor.dart';
export 'widgets/code_preview.dart';

// Screens
export 'screens/editor_screen.dart';
export 'screens/workspace_selector.dart';

// Theme
export 'theme/app_colors.dart';
export 'theme/app_theme.dart';

// Re-export DWCP core
export '../dwcp/dwcp.dart';

import 'package:flutter/material.dart';
import 'screens/workspace_selector.dart';
import 'theme/app_theme.dart';

/// Main DWCP Editor Application
class DWCPEditorApp extends StatelessWidget {
  const DWCPEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DWCP Editor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WorkspaceSelectorScreen(),
    );
  }
}
