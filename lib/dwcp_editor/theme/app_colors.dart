/// Modern color theme for DWCP Editor
///
/// A cohesive, eye-friendly color palette inspired by modern design trends
/// Uses softer tones and gradients to reduce eye strain while maintaining clarity
library;

import 'package:flutter/material.dart';

/// Application color palette
class AppColors {
  AppColors._();

  // ============================================================================
  // PRIMARY COLORS - Soft Purple/Blue Gradient
  // ============================================================================

  /// Primary color - Deep Purple (softer than indigo)
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primarySurface = Color(0xFFEEF2FF);
  static const Color primaryBorder = Color(0xFFC7D2FE);

  // ============================================================================
  // SECONDARY COLORS - Teal/Cyan Accents
  // ============================================================================

  static const Color secondary = Color(0xFF14B8A6);
  static const Color secondaryLight = Color(0xFF2DD4BF);
  static const Color secondaryDark = Color(0xFF0D9488);
  static const Color secondarySurface = Color(0xFFCCFBF1);
  static const Color secondaryBorder = Color(0xFF99F6E4);

  // ============================================================================
  // SEMANTIC COLORS - Status & Feedback
  // ============================================================================

  /// Success states
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color successDark = Color(0xFF059669);
  static const Color successSurface = Color(0xFFD1FAE5);
  static const Color successBorder = Color(0xFFA7F3D0);

  /// Error states
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFDC2626);
  static const Color errorSurface = Color(0xFFFEE2E2);
  static const Color errorBorder = Color(0xFFFECACA);

  /// Warning states
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningDark = Color(0xFFD97706);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color warningBorder = Color(0xFFFDE68A);

  /// Info states
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFF60A5FA);
  static const Color infoDark = Color(0xFF2563EB);
  static const Color infoSurface = Color(0xFFDCEEFB);
  static const Color infoBorder = Color(0xFFBFDBFE);

  // ============================================================================
  // NEUTRAL COLORS - Warm Greys
  // ============================================================================

  /// Background colors (clean and bright)
  static const Color background = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFFF1F5F9);
  static const Color backgroundDarker = Color(0xFFE2E8F0);

  /// Surface colors (cards, panels)
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceHover = Color(0xFFF8FAFC);
  static const Color surfacePressed = Color(0xFFF1F5F9);

  /// Border colors (visible and clean)
  static const Color border = Color(0xFFCBD5E1);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFF94A3B8);
  static const Color borderFocus = Color(0xFF818CF8);

  /// Text colors (high contrast, vibrant and readable)
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF334155);
  static const Color textTertiary = Color(0xFF475569);
  static const Color textDisabled = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  /// Icon colors (vibrant and highly visible)
  static const Color iconPrimary = Color(0xFF6366F1); // Bright purple
  static const Color iconSecondary = Color(0xFF8B5CF6); // Vivid violet
  static const Color iconTertiary = Color(0xFF06B6D4); // Bright cyan
  static const Color iconAccent = Color(0xFFEC4899); // Hot pink

  // ============================================================================
  // NODE TYPE COLORS - Semantic Color Coding
  // ============================================================================

  /// Variable declarations
  static const Color nodeVariable = Color(0xFF8B5CF6);
  static const Color nodeVariableSurface = Color(0xFFF3E8FF);

  /// Input/Output operations
  static const Color nodeIO = Color(0xFF06B6D4);
  static const Color nodeIOSurface = Color(0xFFCFFAFE);

  /// Control flow (if/loops)
  static const Color nodeControl = Color(0xFFEC4899);
  static const Color nodeControlSurface = Color(0xFFFCE7F3);

  /// Functions
  static const Color nodeFunction = Color(0xFFF97316);
  static const Color nodeFunctionSurface = Color(0xFFFFEDD5);

  /// Comments and documentation
  static const Color nodeComment = Color(0xFF84CC16);
  static const Color nodeCommentSurface = Color(0xFFECFCCB);

  /// Test cases
  static const Color nodeTest = Color(0xFF0EA5E9);
  static const Color nodeTestSurface = Color(0xFFE0F2FE);

  // ============================================================================
  // GRADIENT COLORS - For visual interest
  // ============================================================================

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============================================================================
  // SHADOW COLORS
  // ============================================================================

  static Color shadowLight = const Color(0xFF000000).withOpacity(0.05);
  static Color shadowMedium = const Color(0xFF000000).withOpacity(0.1);
  static Color shadowDark = const Color(0xFF000000).withOpacity(0.15);

  // ============================================================================
  // OVERLAY COLORS
  // ============================================================================

  static Color overlayLight = const Color(0xFF000000).withOpacity(0.02);
  static Color overlayMedium = const Color(0xFF000000).withOpacity(0.05);
  static Color overlayDark = const Color(0xFF000000).withOpacity(0.1);

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get color for node type
  static Color getNodeColor(String nodeType) {
    switch (nodeType.toLowerCase()) {
      case 'variable':
      case 'variabledeclaration':
        return nodeVariable;
      case 'input':
      case 'output':
      case 'inputstatement':
      case 'outputstatement':
        return nodeIO;
      case 'if':
      case 'while':
      case 'for':
      case 'foreach':
      case 'ifstatement':
      case 'whilestatement':
      case 'forstatement':
      case 'foreachstatement':
        return nodeControl;
      case 'function':
      case 'functiondeclaration':
        return nodeFunction;
      case 'comment':
      case 'commentstatement':
        return nodeComment;
      case 'test':
      case 'testcase':
      case 'testcasestatement':
        return nodeTest;
      default:
        return primary;
    }
  }

  /// Get surface color for node type
  static Color getNodeSurfaceColor(String nodeType) {
    switch (nodeType.toLowerCase()) {
      case 'variable':
      case 'variabledeclaration':
        return nodeVariableSurface;
      case 'input':
      case 'output':
      case 'inputstatement':
      case 'outputstatement':
        return nodeIOSurface;
      case 'if':
      case 'while':
      case 'for':
      case 'foreach':
      case 'ifstatement':
      case 'whilestatement':
      case 'forstatement':
      case 'foreachstatement':
        return nodeControlSurface;
      case 'function':
      case 'functiondeclaration':
        return nodeFunctionSurface;
      case 'comment':
      case 'commentstatement':
        return nodeCommentSurface;
      case 'test':
      case 'testcase':
      case 'testcasestatement':
        return nodeTestSurface;
      default:
        return primarySurface;
    }
  }
}

/// Pre-configured box shadows
class AppShadows {
  AppShadows._();

  static List<BoxShadow> get sm => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> get md => [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get lg => [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get xl => [
    BoxShadow(
      color: AppColors.shadowDark,
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}

/// Pre-configured border radius values
class AppRadius {
  AppRadius._();

  static const BorderRadius sm = BorderRadius.all(Radius.circular(6));
  static const BorderRadius md = BorderRadius.all(Radius.circular(8));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(12));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(16));
  static const BorderRadius xxl = BorderRadius.all(Radius.circular(24));

  static const double smValue = 6;
  static const double mdValue = 8;
  static const double lgValue = 12;
  static const double xlValue = 16;
  static const double xxlValue = 24;
}
