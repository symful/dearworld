/// Error panel widget for DWCP Editor
///
/// Displays validation errors and warnings for the current workspace
library;

import 'package:flutter/material.dart';
import '../../dwcp/dwcp.dart';
import '../theme/app_colors.dart';

class ErrorPanel extends StatelessWidget {
  final List<Statement> statements;
  final Function(Statement)? onErrorTap;

  const ErrorPanel({super.key, required this.statements, this.onErrorTap});

  @override
  Widget build(BuildContext context) {
    final errors = _collectErrors();
    final errorCount = errors
        .where((e) => e.severity == ValidationSeverity.error)
        .length;
    final warningCount = errors
        .where((e) => e.severity == ValidationSeverity.warning)
        .length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
              boxShadow: AppShadows.sm,
            ),
            child: Row(
              children: [
                Icon(
                  errorCount > 0 ? Icons.error : Icons.check_circle_outline,
                  size: 22,
                  color: errorCount > 0 ? AppColors.error : AppColors.success,
                ),
                const SizedBox(width: 8),
                Text(
                  'Problems',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                if (errorCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorSurface,
                      borderRadius: AppRadius.sm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error, size: 16, color: AppColors.error),
                        const SizedBox(width: 4),
                        Text(
                          errorCount.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (errorCount > 0 && warningCount > 0)
                  const SizedBox(width: 8),
                if (warningCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warningSurface,
                      borderRadius: AppRadius.sm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning, size: 16, color: AppColors.warning),
                        const SizedBox(width: 4),
                        Text(
                          warningCount.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Error list
          Expanded(
            child: errors.isEmpty
                ? _buildNoErrors()
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: errors.length,
                    itemBuilder: (context, index) {
                      return _buildErrorItem(errors[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoErrors() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, size: 64, color: AppColors.success),
          const SizedBox(height: 12),
          Text(
            'No problems found',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'All nodes are valid',
            style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorItem(ValidationError error) {
    final isError = error.severity == ValidationSeverity.error;
    final color = isError ? AppColors.error : AppColors.warning;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.sm,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: () {
          // Find the statement with this nodeId and call onErrorTap
          final statement = _findStatementById(error.nodeId);
          if (statement != null && onErrorTap != null) {
            onErrorTap!(statement);
          }
        },
        borderRadius: AppRadius.sm,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 3)),
            borderRadius: AppRadius.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isError ? Icons.error : Icons.warning_amber,
                size: 20,
                color: color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      error.message,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      error.severity.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        color: isError ? AppColors.error : AppColors.warning,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.iconPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<ValidationError> _collectErrors() {
    final errors = <ValidationError>[];
    for (final statement in statements) {
      errors.addAll(statement.validate());
    }
    return errors;
  }

  Statement? _findStatementById(String nodeId) {
    for (final statement in statements) {
      final found = _searchStatement(statement, nodeId);
      if (found != null) return found;
    }
    return null;
  }

  Statement? _searchStatement(Statement statement, String nodeId) {
    final stmtId = statement.id ?? statement.hashCode.toString();
    if (stmtId == nodeId) return statement;

    // Search in child statements
    if (statement is Block) {
      for (final child in statement.statements) {
        final found = _searchStatement(child, nodeId);
        if (found != null) return found;
      }
    } else if (statement is IfStatement) {
      final found = _searchStatement(statement.thenBranch, nodeId);
      if (found != null) return found;
      if (statement.elseBranch != null) {
        final found2 = _searchStatement(statement.elseBranch!, nodeId);
        if (found2 != null) return found2;
      }
    } else if (statement is WhileStatement) {
      return _searchStatement(statement.body, nodeId);
    } else if (statement is ForStatement) {
      return _searchStatement(statement.body, nodeId);
    } else if (statement is ForEachStatement) {
      return _searchStatement(statement.body, nodeId);
    } else if (statement is TestCaseStatement) {
      return _searchStatement(statement.body, nodeId);
    } else if (statement is FunctionDeclaration) {
      return _searchStatement(statement.body, nodeId);
    }

    return null;
  }
}

/// Compact error indicator for toolbar
class ErrorIndicator extends StatelessWidget {
  final List<Statement> statements;
  final VoidCallback? onTap;

  const ErrorIndicator({super.key, required this.statements, this.onTap});

  @override
  Widget build(BuildContext context) {
    final errors = _collectErrors();
    final errorCount = errors
        .where((e) => e.severity == ValidationSeverity.error)
        .length;
    final warningCount = errors
        .where((e) => e.severity == ValidationSeverity.warning)
        .length;

    if (errors.isEmpty) {
      return InkWell(
        onTap: onTap,
        borderRadius: AppRadius.md,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.successSurface,
            borderRadius: AppRadius.md,
            border: Border.all(color: AppColors.successBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, size: 18, color: AppColors.success),
              const SizedBox(width: 6),
              Text(
                'No errors',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.md,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: errorCount > 0
              ? AppColors.errorSurface
              : AppColors.warningSurface,
          borderRadius: AppRadius.md,
          border: Border.all(
            color: errorCount > 0
                ? AppColors.errorBorder
                : AppColors.warningBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (errorCount > 0) ...[
              Icon(Icons.error, size: 18, color: AppColors.error),
              const SizedBox(width: 4),
              Text(
                errorCount.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
            ],
            if (errorCount > 0 && warningCount > 0) const SizedBox(width: 8),
            if (warningCount > 0) ...[
              Icon(Icons.warning_amber, size: 18, color: AppColors.warning),
              const SizedBox(width: 4),
              Text(
                warningCount.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<ValidationError> _collectErrors() {
    final errors = <ValidationError>[];
    for (final statement in statements) {
      errors.addAll(statement.validate());
    }
    return errors;
  }
}
