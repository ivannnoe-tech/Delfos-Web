import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import 'package:delfos_web/shared/widgets/semantic/governance_status_badge.dart';
import 'package:delfos_web/shared/widgets/semantic/ownership_badge.dart';
import 'package:delfos_web/shared/widgets/semantic/certification_badge.dart';
import 'package:delfos_web/shared/widgets/semantic/semantic_quality_indicator.dart';
import 'package:delfos_web/shared/widgets/semantic/semantic_warning_card.dart';
import 'package:delfos_web/shared/widgets/semantic/semantic_lineage_view.dart';
import 'package:delfos_web/shared/widgets/semantic/semantic_type_badge.dart';

/// Composite governance panel that assembles multiple semantic indicators
/// for an entity. Designed for detail panels, drawers, and side sheets.
///
/// Only renders sections that have data — `null` or empty values are skipped
/// automatically.
class SemanticSummaryPanel extends StatelessWidget {
  const SemanticSummaryPanel({
    this.title = 'Governança Semântica',
    this.status,
    this.owner,
    this.certificationStatus,
    this.qualityCriteria,
    this.warnings,
    this.lineageSteps,
    this.semanticTypes,
    super.key,
  });

  /// Panel heading.
  final String title;

  /// Governance lifecycle status (e.g. `'draft'`, `'verified'`).
  final String? status;

  /// Owner name from `createdBy`.
  final String? owner;

  /// `true` = certified, `false` = not certified, `null` = not applicable.
  final bool? certificationStatus;

  /// Quality criteria for [SemanticQualityIndicator].
  final List<QualityCriterion>? qualityCriteria;

  /// Pre-built warning cards.
  final List<SemanticWarningCard>? warnings;

  /// Lineage steps for [SemanticLineageView].
  final List<LineageStep>? lineageSteps;

  /// Semantic types found in the entity.
  final List<String>? semanticTypes;

  // ---------------------------------------------------------------------------
  // Section helpers
  // ---------------------------------------------------------------------------

  bool get _hasStatusSection =>
      status != null || owner != null || certificationStatus != null;

  bool get _hasSemanticTypes =>
      semanticTypes != null && semanticTypes!.isNotEmpty;

  bool get _hasQuality => qualityCriteria != null;

  bool get _hasLineage => lineageSteps != null && lineageSteps!.isNotEmpty;

  bool get _hasWarnings => warnings != null && warnings!.isNotEmpty;

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final primaryColor = isDark ? DelfosColors.primaryDark : DelfosColors.primary;
    final surfaceColor =
        isDark ? DelfosColors.darkSurface : DelfosColors.lightSurface;
    final borderColor =
        isDark ? DelfosColors.darkBorder : DelfosColors.lightBorder;
    final mutedColor =
        isDark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText;
    final textColor = isDark ? DelfosColors.darkText : DelfosColors.lightText;

    final sections = <Widget>[];

    // 1 — Header
    sections.add(_buildHeader(primaryColor, borderColor, textColor));

    // 2 — Status + Ownership + Certification
    if (_hasStatusSection) {
      sections.add(const SizedBox(height: DelfosSpacing.md));
      sections.add(_buildStatusSection());
    }

    // 3 — Semantic types
    if (_hasSemanticTypes) {
      sections.add(const SizedBox(height: DelfosSpacing.md));
      sections.add(_buildSectionLabel('Tipos semânticos', mutedColor));
      sections.add(const SizedBox(height: DelfosSpacing.xs));
      sections.add(_buildSemanticTypes());
    }

    // 4 — Quality
    if (_hasQuality) {
      sections.add(const SizedBox(height: DelfosSpacing.md));
      sections.add(
        SemanticQualityIndicator(
          criteria: qualityCriteria!,
          showChecklist: true,
        ),
      );
    }

    // 5 — Lineage
    if (_hasLineage) {
      sections.add(const SizedBox(height: DelfosSpacing.md));
      sections.add(_buildSectionLabel('Linhagem declarativa', mutedColor));
      sections.add(const SizedBox(height: DelfosSpacing.xs));
      sections.add(
        SemanticLineageView(steps: lineageSteps!, compact: true),
      );
    }

    // 6 — Warnings
    if (_hasWarnings) {
      sections.add(const SizedBox(height: DelfosSpacing.md));
      sections.add(_buildSectionLabel('Avisos semânticos', mutedColor));
      sections.add(const SizedBox(height: DelfosSpacing.xs));
      sections.add(_buildWarnings());
    }

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(DelfosRadius.lg),
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: sections,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section builders
  // ---------------------------------------------------------------------------

  Widget _buildHeader(Color primary, Color border, Color text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.shield, size: DelfosIconSizes.md, color: primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: text,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DelfosSpacing.xs),
        Divider(height: 1, thickness: 1, color: border),
      ],
    );
  }

  Widget _buildStatusSection() {
    final children = <Widget>[];

    if (status != null) {
      children.add(GovernanceStatusBadge(status: status!));
    }
    // OwnershipBadge handles null ownerName (shows "not defined" state)
    if (owner != null) {
      children.add(OwnershipBadge(ownerName: owner));
    }
    if (certificationStatus != null) {
      children.add(CertificationBadge(isCertified: certificationStatus!));
    }

    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xs,
      children: children,
    );
  }

  Widget _buildSectionLabel(String label, Color muted) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
    );
  }

  Widget _buildSemanticTypes() {
    return Wrap(
      spacing: DelfosSpacing.xs,
      runSpacing: DelfosSpacing.xs,
      children: [
        for (final type in semanticTypes!)
          SemanticTypeBadge(semanticType: type, compact: true),
      ],
    );
  }

  Widget _buildWarnings() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < warnings!.length; i++) ...[
          warnings![i],
          if (i < warnings!.length - 1)
            const SizedBox(height: DelfosSpacing.xs),
        ],
      ],
    );
  }
}
