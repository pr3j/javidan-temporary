import 'package:flutter/material.dart';
import '../../core/design_system/tokens/app_colors.dart';

/// Evidence / provenance classification (§11, §54).
///
/// Javidan never presents historical claims with uniform confidence. Every
/// person, festival, and Shahnameh association carries one of these, and
/// the UI must render it honestly rather than hide it.
enum EvidenceStatus {
  attested,
  probable,
  traditional,
  reconstructed,
  disputed,
  unknown;

  static EvidenceStatus fromKey(String? key) {
    switch (key) {
      case 'attested':
        return EvidenceStatus.attested;
      case 'probable':
        return EvidenceStatus.probable;
      case 'traditional':
        return EvidenceStatus.traditional;
      case 'reconstructed':
        return EvidenceStatus.reconstructed;
      case 'disputed':
        return EvidenceStatus.disputed;
      default:
        return EvidenceStatus.unknown;
    }
  }

  String get key => name;

  Color color(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (this) {
      case EvidenceStatus.attested:
        return AppColors.evidenceAttested;
      case EvidenceStatus.probable:
        return AppColors.evidenceProbable;
      case EvidenceStatus.traditional:
        return isDark ? AppColors.nightGold : AppColors.evidenceTraditional;
      case EvidenceStatus.reconstructed:
        return AppColors.evidenceReconstructed;
      case EvidenceStatus.disputed:
        return AppColors.evidenceDisputed;
      case EvidenceStatus.unknown:
        return isDark ? AppColors.nightStone : AppColors.evidenceUnknown;
    }
  }

  /// Short label. Real UI strings live in the localization ARB files —
  /// these English fallbacks are used only if a locale lookup fails.
  String fallbackLabel() {
    switch (this) {
      case EvidenceStatus.attested:
        return 'Attested';
      case EvidenceStatus.probable:
        return 'Probable';
      case EvidenceStatus.traditional:
        return 'Traditional';
      case EvidenceStatus.reconstructed:
        return 'Reconstructed';
      case EvidenceStatus.disputed:
        return 'Disputed';
      case EvidenceStatus.unknown:
        return 'Unknown';
    }
  }

  String fallbackDescription() {
    switch (this) {
      case EvidenceStatus.attested:
        return 'Directly supported by primary historical or textual sources.';
      case EvidenceStatus.probable:
        return 'Well supported, though not conclusively attested.';
      case EvidenceStatus.traditional:
        return 'Passed down through cultural or oral tradition rather than documentary record.';
      case EvidenceStatus.reconstructed:
        return 'Inferred by scholars from indirect or fragmentary evidence.';
      case EvidenceStatus.disputed:
        return 'Sources disagree, or the claim is actively contested by scholars.';
      case EvidenceStatus.unknown:
        return 'Not established. Shown for completeness rather than certainty.';
    }
  }
}
