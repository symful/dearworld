/// Property editor for VariableDeclaration nodes
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';
import 'common_widgets.dart';

class VariableEditor {
  VariableEditor._();

  static List<Widget> buildProperties(
    VariableDeclaration node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Variable Information'),
      CommonWidgets.buildTextField(
        label: 'Variable Name',
        controller: getController('var_name', node.name),
        onChanged: (value) {
          node.name = value;
          updateNode();
        },
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildTypeSelector(
        label: 'Type',
        currentType: node.type,
        onChanged: (type) {
          node.type = type;
          updateNode();
        },
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildCheckbox(
        label: 'Constant (const)',
        value: node.isConst,
        onChanged: (value) {
          node.isConst = value;
          updateNode();
        },
        helpText: 'Value cannot be changed after initialization',
      ),
      const SizedBox(height: 12),
      CommonWidgets.buildCheckbox(
        label: 'Mutable (can be modified)',
        value: node.isMutable,
        onChanged: (value) {
          node.isMutable = value;
          updateNode();
        },
      ),
      const SizedBox(height: 16),
      CommonWidgets.buildInfoBox(
        'Initializer: ${node.initializer != null ? "Set" : "Not set"}',
        icon: node.initializer != null ? Icons.check_circle : Icons.cancel,
        color: node.initializer != null ? AppColors.success : AppColors.warning,
      ),
      const SizedBox(height: 12),
      CommonWidgets.buildHelpText(
        'The initializer expression can be edited in the expression editor. '
        'Variables without initializers will have default values.',
      ),
    ];
  }
}
