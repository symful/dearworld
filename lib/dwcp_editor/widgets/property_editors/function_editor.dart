/// Property editor for FunctionDeclaration nodes
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';
import 'common_widgets.dart';

class FunctionEditor {
  FunctionEditor._();

  static List<Widget> buildProperties(
    FunctionDeclaration node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Function Information'),
      CommonWidgets.buildTextField(
        label: 'Function Name',
        controller: getController('func_name', node.name),
        onChanged: (value) {
          node.name = value;
          updateNode();
        },
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildTypeSelector(
        label: 'Return Type',
        currentType: node.returnType,
        onChanged: (type) {
          node.returnType = type;
          updateNode();
        },
      ),
      const SizedBox(height: 20),
      CommonWidgets.buildSectionHeader('Parameters'),
      const SizedBox(height: 8),
      CommonWidgets.buildInfoBox(
        'Parameter count: ${node.parameters.length}',
        icon: Icons.list,
        color: AppColors.info,
      ),
      const SizedBox(height: 8),
      if (node.parameters.isEmpty)
        CommonWidgets.buildInfoBox(
          'No parameters defined',
          icon: Icons.info_outline,
          color: AppColors.warning,
        )
      else
        ...node.parameters.map(
          (param) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildParameterDisplay(param),
          ),
        ),
      const SizedBox(height: 16),
      CommonWidgets.buildHelpText(
        'Function body is edited in the tree view. Parameters need to be managed programmatically.',
      ),
    ];
  }

  static Widget _buildParameterDisplay(Parameter param) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.sm,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.label, size: 16, color: AppColors.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${param.name}: ${param.type.name}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
