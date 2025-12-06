/// Property editor for output statements
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';
import 'common_widgets.dart';

class OutputEditor {
  OutputEditor._();

  static List<Widget> buildProperties(
    OutputStatement node,
    VoidCallback updateNode,
    BuildContext context,
    void Function(VoidCallback) setState,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Output Value'),
      const SizedBox(height: 8),
      CommonWidgets.buildInfoBox(
        'Value: ${CommonWidgets.describeExpression(node.value)}',
        icon: Icons.info_outline,
        color: AppColors.info,
      ),
      const SizedBox(height: 20),
      CommonWidgets.buildSectionHeader('Output Options'),
      const SizedBox(height: 8),
      CommonWidgets.buildCheckbox(
        label: 'Add Newline',
        value: node.newline,
        onChanged: (value) {
          setState(() {
            node.newline = value;
            updateNode();
          });
        },
        helpText: 'Add a newline character after the output',
      ),
      const SizedBox(height: 16),
      _buildFormatSelector(node, updateNode, setState),
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Edit the output expression inline in the tree view. '
        'The expression can be any valid expression that produces a value.',
      ),
    ];
  }

  static Widget _buildFormatSelector(
    OutputStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Output Format',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<OutputFormat>(
          value: node.format,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          items: OutputFormat.values.map((format) {
            return DropdownMenuItem(
              value: format,
              child: Text(_getFormatDisplayName(format)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                node.format = value;
                updateNode();
              });
            }
          },
        ),
        const SizedBox(height: 8),
        Text(
          _getFormatDescription(node.format),
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  static String _getFormatDisplayName(OutputFormat format) {
    switch (format) {
      case OutputFormat.normal:
        return 'Normal';
      case OutputFormat.spaced:
        return 'Space-Separated';
      case OutputFormat.lined:
        return 'Line-Separated';
      case OutputFormat.custom:
        return 'Custom';
    }
  }

  static String _getFormatDescription(OutputFormat format) {
    switch (format) {
      case OutputFormat.normal:
        return 'Standard output format';
      case OutputFormat.spaced:
        return 'Elements separated by spaces';
      case OutputFormat.lined:
        return 'Elements separated by newlines';
      case OutputFormat.custom:
        return 'Custom format (defined by language)';
    }
  }
}
