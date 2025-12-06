/// Styled Alert Dialog with consistent theming
library;

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StyledAlertDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;

  const StyledAlertDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: DefaultTextStyle(
        style: const TextStyle(color: Colors.black, fontSize: 14),
        child: content,
      ),
      actions: actions,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  /// Styled Text Button for dialog actions
  static Widget cancelButton({
    required VoidCallback onPressed,
    String text = 'Cancel',
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: Colors.black87),
      child: Text(text),
    );
  }

  /// Styled Filled Button for primary actions
  static Widget confirmButton({
    required VoidCallback onPressed,
    required String text,
    Color? backgroundColor,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.primary,
        foregroundColor: Colors.white,
      ),
      child: Text(text),
    );
  }

  /// Styled Filled Button for destructive actions
  static Widget deleteButton({
    required VoidCallback onPressed,
    String text = 'Delete',
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
      ),
      child: Text(text),
    );
  }
}

/// Helper for styled text fields in dialogs
class StyledDialogTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final bool autofocus;
  final int maxLines;

  const StyledDialogTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.autofocus = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(color: Colors.black54),
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
