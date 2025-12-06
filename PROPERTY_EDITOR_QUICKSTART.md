# Property Editor Quick Start Guide

## Overview

This guide helps developers quickly understand and work with the new modular property editor system in DWCP Editor.

## Architecture at a Glance

```
PropertyEditor (main orchestrator)
    ├── CommonWidgets (reusable UI components)
    ├── VariableEditor
    ├── InputEditor (most complex - full InputFormat support)
    ├── OutputEditor
    ├── ControlFlowEditor (If/While/For/ForEach)
    ├── FunctionEditor
    └── MiscEditor (TestCase/Comment/Block/Expression/Return/Break/Continue/Assert)
```

## Quick Examples

### 1. Using the Property Editor

```dart
import 'package:dearworld/dwcp_editor/widgets/property_editor.dart';

// In your widget tree:
PropertyEditor(
  selectedNode: myStatement,
  onNodeUpdated: (node) {
    setState(() {
      // Handle node update
    });
  },
)
```

### 2. Adding Support for a New Node Type

**Step 1:** Choose or create an editor module:
- Variables → `variable_editor.dart`
- I/O → `input_editor.dart` or `output_editor.dart`
- Control flow → `control_flow_editor.dart`
- Functions → `function_editor.dart`
- Everything else → `misc_editor.dart`

**Step 2:** Add a static method:

```dart
// In your_editor.dart
class YourEditor {
  static List<Widget> buildMyNodeProperties(
    MyNode node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
  ) {
    return [
      CommonWidgets.buildSectionHeader('My Node Configuration'),
      CommonWidgets.buildTextField(
        label: 'Property Name',
        controller: getController('my_key', node.property),
        onChanged: (value) {
          node.property = value;
          updateNode();
        },
      ),
      // Add more widgets...
    ];
  }
}
```

**Step 3:** Add case in `property_editor.dart`:

```dart
// In _buildProperties method:
} else if (node is MyNode) {
  properties.addAll(
    YourEditor.buildMyNodeProperties(node, getController, updateNode),
  );
}
```

### 3. Using Common Widgets

#### Text Field
```dart
CommonWidgets.buildTextField(
  label: 'Field Name',
  controller: getController('key', initialValue),
  onChanged: (value) { /* update node */ },
  helpText: 'Optional help text',
  maxLines: 1, // or 3 for multiline
)
```

#### Type Selector
```dart
CommonWidgets.buildTypeSelector(
  label: 'Type',
  currentType: node.type,
  onChanged: (type) {
    node.type = type;
    updateNode();
  },
  helpText: 'Optional help text',
)
```

#### Checkbox
```dart
CommonWidgets.buildCheckbox(
  label: 'Enable Feature',
  value: node.enabled,
  onChanged: (value) {
    node.enabled = value;
    updateNode();
  },
  helpText: 'Optional explanation',
)
```

#### Info Box
```dart
CommonWidgets.buildInfoBox(
  'This is important information',
  icon: Icons.info,
  color: AppColors.info, // or success/warning/error
)
```

#### Help Text
```dart
CommonWidgets.buildHelpText(
  'This explains how to use this feature in detail.',
)
```

#### Dropdown
```dart
CommonWidgets.buildDropdown<MyEnum>(
  label: 'Select Option',
  value: node.option,
  items: MyEnum.values,
  itemLabel: (item) => item.name,
  onChanged: (value) {
    node.option = value;
    updateNode();
  },
)
```

#### Section Header
```dart
CommonWidgets.buildSectionHeader('Section Title')
```

### 4. Working with setState

When you need to rebuild the UI (e.g., toggling visibility):

```dart
static List<Widget> buildProperties(
  MyNode node,
  VoidCallback updateNode,
  void Function(VoidCallback) setState, // Pass setState
) {
  return [
    CommonWidgets.buildCheckbox(
      label: 'Show Advanced',
      value: node.showAdvanced,
      onChanged: (value) {
        setState(() { // Use setState to rebuild
          node.showAdvanced = value;
          updateNode();
        });
      },
    ),
    if (node.showAdvanced) ...[
      // Advanced options only shown when enabled
    ],
  ];
}
```

## Common Patterns

### Pattern 1: Simple Property Editor

```dart
class SimpleEditor {
  SimpleEditor._();

  static List<Widget> buildProperties(
    SimpleNode node,
    TextEditingController Function(String, String) getController,
    VoidCallback updateNode,
  ) {
    return [
      CommonWidgets.buildSectionHeader('Configuration'),
      CommonWidgets.buildTextField(
        label: 'Name',
        controller: getController('name', node.name),
        onChanged: (value) {
          node.name = value;
          updateNode();
        },
      ),
    ];
  }
}
```

### Pattern 2: Editor with Toggleable Features

```dart
static List<Widget> buildProperties(
  ToggleNode node,
  VoidCallback updateNode,
  void Function(VoidCallback) setState,
) {
  return [
    CommonWidgets.buildCheckbox(
      label: 'Enable Feature',
      value: node.featureEnabled,
      onChanged: (value) {
        setState(() {
          node.featureEnabled = value;
          if (!value) {
            node.featureConfig = null; // Clean up
          }
          updateNode();
        });
      },
    ),
    if (node.featureEnabled) ...[
      // Feature configuration UI
    ],
  ];
}
```

### Pattern 3: Editor with Status Display

```dart
static List<Widget> buildProperties(StatusNode node) {
  return [
    CommonWidgets.buildInfoBox(
      'Status: ${node.isReady ? "Ready" : "Not Ready"}',
      icon: node.isReady ? Icons.check_circle : Icons.warning,
      color: node.isReady ? AppColors.success : AppColors.warning,
    ),
  ];
}
```

## Best Practices

### 1. Use Consistent Patterns
- Always use `CommonWidgets` for UI components
- Follow the same structure in all editors
- Use color-coded info boxes consistently

### 2. Provide Help Text
- Add help text to complex fields
- Explain validation rules
- Guide users on proper usage

### 3. Show Status Information
- Display computed/derived values
- Show relationship information (like type matching)
- Use colored info boxes for important states

### 4. Handle Edge Cases
- Check for null values
- Show warnings for invalid configurations
- Provide default values

### 5. Keep Editors Focused
- One editor per logical group
- Don't make editors too large
- Split complex editors into helper methods

## Debugging Tips

### Issue: Widget not updating
```dart
// Make sure to call updateNode():
onChanged: (value) {
  node.property = value;
  updateNode(); // Don't forget this!
}
```

### Issue: UI not rebuilding
```dart
// Use setState when structure changes:
setState(() {
  node.condition = value;
  updateNode();
});
```

### Issue: Controller not showing value
```dart
// Make sure key is unique:
controller: getController('unique_key', node.value)
// NOT:
controller: getController('generic_key', node.value)
```

## Testing Your Editor

### Manual Test Checklist
- [ ] Select node in tree
- [ ] Property editor shows correct fields
- [ ] All fields are editable
- [ ] Changes update the node
- [ ] Help text is clear and helpful
- [ ] Info boxes show correct states
- [ ] Colors are appropriate
- [ ] No compilation errors

### Integration Test
```dart
testWidgets('MyNode property editor', (tester) async {
  final node = MyNode(property: 'initial');
  
  await tester.pumpWidget(
    MaterialApp(
      home: PropertyEditor(
        selectedNode: node,
        onNodeUpdated: (_) {},
      ),
    ),
  );
  
  // Verify field is shown
  expect(find.text('Property Name'), findsOneWidget);
  
  // Test editing
  await tester.enterText(find.byType(TextField), 'new value');
  expect(node.property, equals('new value'));
});
```

## Common Mistakes to Avoid

❌ **Don't** create UI directly in property_editor.dart
✅ **Do** use the appropriate editor module

❌ **Don't** forget to call updateNode()
✅ **Do** call it after every change

❌ **Don't** use hardcoded colors
✅ **Do** use AppColors constants

❌ **Don't** duplicate UI code
✅ **Do** use CommonWidgets helpers

❌ **Don't** ignore null safety
✅ **Do** check for null values

## Real-World Examples

### Example 1: ForEach Editor (Complex)
See `control_flow_editor.dart` → `buildForEachProperties()`
- Shows iterable expression
- Validates type matching
- Provides type inference suggestions
- Uses multiple info boxes

### Example 2: Input Editor (Very Complex)
See `input_editor.dart` → `buildProperties()`
- Multiple format types
- Dynamic UI based on format
- Size editor with type switching
- Quick action buttons

### Example 3: Comment Editor (Simple)
See `misc_editor.dart` → `buildCommentProperties()`
- Simple text field
- Single checkbox
- Minimal but complete

## Need Help?

1. **Look at similar editors** - Find an editor for a similar node type
2. **Check CommonWidgets** - See what components are available
3. **Read the improvements doc** - PROPERTY_EDITOR_IMPROVEMENTS.md
4. **Check the file list** - FILES_CREATED.md

## Quick Reference

### Most Used Components
```dart
// Section header
CommonWidgets.buildSectionHeader('Title')

// Text input
CommonWidgets.buildTextField(label, controller, onChanged)

// Type selector
CommonWidgets.buildTypeSelector(label, currentType, onChanged)

// Checkbox
CommonWidgets.buildCheckbox(label, value, onChanged)

// Info box
CommonWidgets.buildInfoBox(text, icon: icon, color: color)

// Help text
CommonWidgets.buildHelpText(text)

// Dropdown
CommonWidgets.buildDropdown(label, value, items, onChanged)
```

### Colors
```dart
AppColors.success  // Green - positive states
AppColors.info     // Blue - neutral information
AppColors.warning  // Yellow - warnings
AppColors.error    // Red - errors
AppColors.primary  // Purple - primary actions
AppColors.secondary // Teal - secondary elements
```

## Summary

The modular property editor system is designed to be:
- **Easy to use** - Common patterns for common tasks
- **Extensible** - Add new editors without touching others
- **Consistent** - Same look and feel everywhere
- **Maintainable** - Small, focused modules
- **Type-safe** - Full type safety throughout

Start by copying an existing editor, modify it for your needs, and follow the patterns shown here!

---

**Happy Coding!** 🚀