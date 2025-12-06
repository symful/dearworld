/// Code preview widget for DWCP Editor
///
/// Displays the generated C++ code from the AST
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../dwcp/dwcp.dart';
import '../theme/app_colors.dart';

class CodePreview extends StatelessWidget {
  final List<Statement> statements;

  const CodePreview({super.key, required this.statements});

  @override
  Widget build(BuildContext context) {
    final code = _generateCode();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
              boxShadow: AppShadows.sm,
            ),
            child: Row(
              children: [
                Icon(Icons.code, color: AppColors.iconAccent, size: 24),
                const SizedBox(width: 12),
                const Text(
                  'Generated C++ Code',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.copy, color: AppColors.success, size: 22),
                  onPressed: () => _copyToClipboard(context, code),
                  tooltip: 'Copy to Clipboard',
                ),
                IconButton(
                  icon: Icon(
                    Icons.refresh,
                    color: AppColors.secondary,
                    size: 22,
                  ),
                  onPressed: () {
                    // Force rebuild
                    (context as Element).markNeedsBuild();
                  },
                  tooltip: 'Refresh',
                ),
              ],
            ),
          ),

          // Code display
          Expanded(
            child: statements.isEmpty
                ? _buildEmptyState()
                : Container(
                    color: AppColors.background,
                    child: SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: SelectableText(
                            code,
                            style: const TextStyle(
                              fontFamily: 'Courier',
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              height: 1.6,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),

          // Footer with stats
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
              boxShadow: AppShadows.sm,
            ),
            child: Row(
              children: [
                _buildStat(
                  icon: Icons.description,
                  label: 'Lines',
                  value: code.split('\n').length.toString(),
                ),
                const SizedBox(width: 20),
                _buildStat(
                  icon: Icons.account_tree,
                  label: 'Nodes',
                  value: statements.length.toString(),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: AppRadius.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppColors.textOnPrimary,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Valid',
                        style: TextStyle(
                          color: AppColors.textOnPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.code_off, size: 80, color: AppColors.secondary),
          const SizedBox(height: 16),
          Text(
            'No code to generate',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add nodes to see generated code',
            style: TextStyle(fontSize: 14, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.iconPrimary),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _generateCode() {
    if (statements.isEmpty) {
      return '// No code yet';
    }

    try {
      final transformer = CppTransformer();
      return transformer.transformProgram(statements);
    } catch (e) {
      return '// Error generating code:\n// $e';
    }
  }

  void _copyToClipboard(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.textOnPrimary, size: 20),
            const SizedBox(width: 12),
            const Text('Code copied to clipboard!'),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
      ),
    );
  }
}

/// Syntax highlighting for C++ code (basic)
class CppSyntaxHighlighter {
  static const keywords = [
    'int',
    'long',
    'float',
    'double',
    'bool',
    'char',
    'void',
    'return',
    'if',
    'else',
    'while',
    'for',
    'break',
    'continue',
    'vector',
    'string',
    'auto',
    'const',
    'using',
    'namespace',
    'std',
    'typedef',
    'pair',
    'include',
  ];

  static TextSpan highlight(String code) {
    final lines = code.split('\n');
    final spans = <TextSpan>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      spans.add(
        TextSpan(
          text: line,
          style: const TextStyle(color: Colors.white),
        ),
      );
      if (i < lines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return TextSpan(children: spans);
  }
}
