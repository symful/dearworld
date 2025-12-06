/// Property editor for InputStatement nodes with full InputFormat support
library;

import 'package:flutter/material.dart';
import '../../../dwcp/dwcp.dart';
import '../../theme/app_colors.dart';
import 'common_widgets.dart';

class InputEditor {
  InputEditor._();

  static List<Widget> buildProperties(
    BuildContext context,
    InputStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Input Configuration'),
      CommonWidgets.buildTextField(
        label: 'Variable Name',
        controller: TextEditingController(text: node.variableName),
        onChanged: (value) {
          node.variableName = value;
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
      const SizedBox(height: 20),
      CommonWidgets.buildSectionHeader('Input Format Specification'),
      const SizedBox(height: 12),
      if (node.inputSpec != null) ...[
        _buildInputFormatDisplay(node.inputSpec!),
        const SizedBox(height: 12),
        _buildInputFormatEditor(context, node, updateNode, setState),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              node.inputSpec = null;
              updateNode();
            });
          },
          icon: const Icon(Icons.clear),
          label: const Text('Clear Input Format'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
        ),
      ] else ...[
        CommonWidgets.buildInfoBox(
          'No input format specified - using default single value input',
          icon: Icons.info_outline,
          color: AppColors.warning,
        ),
        const SizedBox(height: 12),
        _buildFormatQuickButtons(context, node, updateNode, setState),
      ],
    ];
  }

  static Widget _buildInputFormatDisplay(InputFormat format) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.successSurface,
        borderRadius: AppRadius.md,
        border: Border.all(color: AppColors.success),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.settings_input_composite,
                color: AppColors.success,
              ),
              const SizedBox(width: 8),
              const Text(
                'Input Format Active',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            format.description,
            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  static Widget _buildInputFormatEditor(
    BuildContext context,
    InputStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    final spec = node.inputSpec!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFormatTypeSelector(node, updateNode, setState),
        const SizedBox(height: 12),
        if (spec is ArrayInputFormat)
          _buildArrayFormatEditor(node, spec, updateNode, setState),
        if (spec is MatrixInputFormat)
          _buildMatrixFormatEditor(node, spec, updateNode, setState),
        if (spec is GraphInputFormat)
          _buildGraphFormatEditor(node, spec, updateNode, setState),
      ],
    );
  }

  static Widget _buildFormatTypeSelector(
    InputStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    final types = ['Single Value', 'Array', 'Matrix', 'Graph'];
    String currentType = 'Single Value';

    if (node.inputSpec is ArrayInputFormat) currentType = 'Array';
    if (node.inputSpec is MatrixInputFormat) currentType = 'Matrix';
    if (node.inputSpec is GraphInputFormat) currentType = 'Graph';

    return CommonWidgets.buildDropdown<String>(
      label: 'Input Format Type',
      value: currentType,
      items: types,
      onChanged: (value) {
        setState(() {
          switch (value) {
            case 'Single Value':
              node.inputSpec = SingleInput(node.type);
              break;
            case 'Array':
              node.inputSpec = ArrayInputFormat(
                elementType: DWTypes.int32,
                size: const FixedSize(10),
              );
              break;
            case 'Matrix':
              node.inputSpec = MatrixInputFormat(
                elementType: DWTypes.int32,
                rows: const FixedSize(3),
                cols: const FixedSize(3),
              );
              break;
            case 'Graph':
              node.inputSpec = GraphInputFormat(
                graphType: GraphInputType.undirected,
                nodeCount: const FixedSize(5),
                edgeCount: const FixedSize(4),
              );
              break;
          }
          updateNode();
        });
      },
    );
  }

  static Widget _buildArrayFormatEditor(
    InputStatement node,
    ArrayInputFormat spec,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonWidgets.buildTypeSelector(
          label: 'Element Type',
          currentType: spec.elementType,
          onChanged: (type) {
            setState(() {
              node.inputSpec = ArrayInputFormat(
                elementType: type,
                size: spec.size,
                separator: spec.separator,
              );
              updateNode();
            });
          },
        ),
        const SizedBox(height: 12),
        _buildInputSizeEditor('Array Size', spec.size, (newSize) {
          setState(() {
            node.inputSpec = ArrayInputFormat(
              elementType: spec.elementType,
              size: newSize,
              separator: spec.separator,
            );
            updateNode();
          });
        }),
        const SizedBox(height: 12),
        _buildSeparatorSelector(spec.separator, (separator) {
          setState(() {
            node.inputSpec = ArrayInputFormat(
              elementType: spec.elementType,
              size: spec.size,
              separator: separator,
            );
            updateNode();
          });
        }),
      ],
    );
  }

  static Widget _buildMatrixFormatEditor(
    InputStatement node,
    MatrixInputFormat spec,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonWidgets.buildTypeSelector(
          label: 'Element Type',
          currentType: spec.elementType,
          onChanged: (type) {
            setState(() {
              node.inputSpec = MatrixInputFormat(
                elementType: type,
                rows: spec.rows,
                cols: spec.cols,
                separator: spec.separator,
                rowByRow: spec.rowByRow,
              );
              updateNode();
            });
          },
        ),
        const SizedBox(height: 12),
        _buildInputSizeEditor('Rows', spec.rows, (newSize) {
          setState(() {
            node.inputSpec = MatrixInputFormat(
              elementType: spec.elementType,
              rows: newSize,
              cols: spec.cols,
              separator: spec.separator,
              rowByRow: spec.rowByRow,
            );
            updateNode();
          });
        }),
        const SizedBox(height: 12),
        _buildInputSizeEditor('Columns', spec.cols, (newSize) {
          setState(() {
            node.inputSpec = MatrixInputFormat(
              elementType: spec.elementType,
              rows: spec.rows,
              cols: newSize,
              separator: spec.separator,
              rowByRow: spec.rowByRow,
            );
            updateNode();
          });
        }),
        const SizedBox(height: 12),
        CommonWidgets.buildCheckbox(
          label: 'Read Row by Row',
          value: spec.rowByRow,
          onChanged: (value) {
            setState(() {
              node.inputSpec = MatrixInputFormat(
                elementType: spec.elementType,
                rows: spec.rows,
                cols: spec.cols,
                separator: spec.separator,
                rowByRow: value,
              );
              updateNode();
            });
          },
        ),
      ],
    );
  }

  static Widget _buildGraphFormatEditor(
    InputStatement node,
    GraphInputFormat spec,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonWidgets.buildDropdown<GraphInputType>(
          label: 'Graph Type',
          value: spec.graphType,
          items: GraphInputType.values,
          itemLabel: (type) => type.name,
          onChanged: (type) {
            setState(() {
              node.inputSpec = GraphInputFormat(
                graphType: type,
                nodeCount: spec.nodeCount,
                edgeCount: spec.edgeCount,
                hasWeights: spec.hasWeights,
                weightType: spec.weightType,
              );
              updateNode();
            });
          },
        ),
        const SizedBox(height: 12),
        _buildInputSizeEditor('Node Count', spec.nodeCount, (newSize) {
          setState(() {
            node.inputSpec = GraphInputFormat(
              graphType: spec.graphType,
              nodeCount: newSize,
              edgeCount: spec.edgeCount,
              hasWeights: spec.hasWeights,
              weightType: spec.weightType,
            );
            updateNode();
          });
        }),
        const SizedBox(height: 12),
        _buildInputSizeEditor('Edge Count', spec.edgeCount, (newSize) {
          setState(() {
            node.inputSpec = GraphInputFormat(
              graphType: spec.graphType,
              nodeCount: spec.nodeCount,
              edgeCount: newSize,
              hasWeights: spec.hasWeights,
              weightType: spec.weightType,
            );
            updateNode();
          });
        }),
        const SizedBox(height: 12),
        CommonWidgets.buildCheckbox(
          label: 'Has Weights',
          value: spec.hasWeights,
          onChanged: (value) {
            setState(() {
              node.inputSpec = GraphInputFormat(
                graphType: spec.graphType,
                nodeCount: spec.nodeCount,
                edgeCount: spec.edgeCount,
                hasWeights: value,
                weightType: value ? DWTypes.int32 : null,
              );
              updateNode();
            });
          },
        ),
      ],
    );
  }

  static Widget _buildInputSizeEditor(
    String label,
    InputSize size,
    Function(InputSize) onChanged,
  ) {
    final sizeTypes = ['Fixed', 'Variable', 'Unknown'];
    String currentType = 'Fixed';
    if (size is VariableSize) currentType = 'Variable';
    if (size is UnknownSize) currentType = 'Unknown';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonWidgets.buildDropdown<String>(
          label: '$label Type',
          value: currentType,
          items: sizeTypes,
          onChanged: (value) {
            switch (value) {
              case 'Fixed':
                onChanged(const FixedSize(10));
                break;
              case 'Variable':
                onChanged(const VariableSize('n'));
                break;
              case 'Unknown':
                onChanged(const UnknownSize());
                break;
            }
          },
        ),
        const SizedBox(height: 8),
        if (size is FixedSize)
          CommonWidgets.buildTextField(
            label: '$label Value',
            controller: TextEditingController(text: size.value.toString()),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final intValue = int.tryParse(value);
              if (intValue != null) {
                onChanged(FixedSize(intValue));
              }
            },
          ),
        if (size is VariableSize)
          CommonWidgets.buildTextField(
            label: 'Variable Name',
            controller: TextEditingController(text: size.variableName),
            onChanged: (value) {
              onChanged(VariableSize(value));
            },
          ),
      ],
    );
  }

  static Widget _buildSeparatorSelector(
    InputSeparator separator,
    Function(InputSeparator) onChanged,
  ) {
    return CommonWidgets.buildDropdown<InputSeparator>(
      label: 'Separator',
      value: separator,
      items: InputSeparator.values,
      itemLabel: (sep) => sep.name,
      onChanged: onChanged,
    );
  }

  static Widget _buildFormatQuickButtons(
    BuildContext context,
    InputStatement node,
    VoidCallback updateNode,
    void Function(VoidCallback) setState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Input Formats:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFormatButton('Single Value', Icons.looks_one, () {
              setState(() {
                node.inputSpec = SingleInput(node.type);
                updateNode();
              });
            }),
            if (node.type is ArrayType)
              _buildFormatButton('Array (n elements)', Icons.view_list, () {
                setState(() {
                  node.inputSpec = ArrayInputFormat(
                    elementType: (node.type as ArrayType).elementType,
                    size: const VariableSize('n'),
                    separator: InputSeparator.space,
                  );
                  updateNode();
                });
              }),
            if (node.type is MatrixType)
              _buildFormatButton('Matrix (n×m)', Icons.grid_on, () {
                setState(() {
                  node.inputSpec = MatrixInputFormat(
                    elementType: (node.type as MatrixType).elementType,
                    rows: const VariableSize('n'),
                    cols: const VariableSize('m'),
                    separator: InputSeparator.space,
                  );
                  updateNode();
                });
              }),
            _buildFormatButton('Graph', Icons.account_tree, () {
              setState(() {
                node.inputSpec = GraphInputFormat(
                  graphType: GraphInputType.undirected,
                  nodeCount: const VariableSize('n'),
                  edgeCount: const VariableSize('m'),
                );
                updateNode();
              });
            }),
          ],
        ),
      ],
    );
  }

  static Widget _buildFormatButton(
    String label,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}
