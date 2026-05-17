import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Kinds of declarative / phase-safe notice the foundation surfaces.
///
/// These notices exist only to make the Phase 1 contract explicit — they
/// never gate or trigger behaviour.
enum PhaseNoticeKind {
  /// The screen/section only manages metadata, never real data.
  metadataOnly,

  /// The action is declarative and safe — no real execution happens.
  noRealExecution,

  /// Foundation/Phase 1 scope — broader runtime is a future phase.
  phaseSafe,

  /// Capability is planned for a future phase.
  futurePhase,

  /// Data shown is fictitious/demo seed data.
  demoData,

  /// Capability is gated by a pending ADR decision.
  adrGated,
}

class _NoticeMapping {
  const _NoticeMapping({
    required this.icon,
    required this.label,
    required this.message,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String message;
  final String tone;
}

const _noticeMap = <PhaseNoticeKind, _NoticeMapping>{
  PhaseNoticeKind.metadataOnly: _NoticeMapping(
    icon: Icons.data_object_outlined,
    label: 'Metadata-only',
    message: 'Esta área gerencia apenas definições declarativas. '
        'Nenhum dado real é acessado.',
    tone: 'info',
  ),
  PhaseNoticeKind.noRealExecution: _NoticeMapping(
    icon: Icons.shield_outlined,
    label: 'Sem execução real',
    message: 'Ações são declarativas e seguras. Nenhuma execução, query ou '
        'connector real é disparado.',
    tone: 'info',
  ),
  PhaseNoticeKind.phaseSafe: _NoticeMapping(
    icon: Icons.foundation_outlined,
    label: 'Fase 1 — Foundation',
    message: 'Funcionalidade da fase de fundação. Runtime completo pertence '
        'a fases futuras.',
    tone: 'info',
  ),
  PhaseNoticeKind.futurePhase: _NoticeMapping(
    icon: Icons.upcoming_outlined,
    label: 'Planejado',
    message: 'Capacidade prevista para uma fase futura. Ainda não disponível.',
    tone: 'neutral',
  ),
  PhaseNoticeKind.demoData: _NoticeMapping(
    icon: Icons.science_outlined,
    label: 'Dados de demonstração',
    message: 'Os dados exibidos são fictícios, usados apenas para '
        'demonstração da fundação.',
    tone: 'warning',
  ),
  PhaseNoticeKind.adrGated: _NoticeMapping(
    icon: Icons.gavel_outlined,
    label: 'Aguardando decisão (ADR)',
    message: 'Capacidade condicionada a uma decisão de arquitetura ainda '
        'em aberto.',
    tone: 'warning',
  ),
};

/// Compact, contextual notice that makes the declarative / phase-safe nature
/// of a screen explicit without alarming the user.
class PhaseSafeNotice extends StatelessWidget {
  const PhaseSafeNotice({
    required this.kind,
    this.message,
    this.compact = false,
    super.key,
  });

  final PhaseNoticeKind kind;

  /// Optional override for the default message of [kind].
  final String? message;

  final bool compact;

  static String labelFor(PhaseNoticeKind kind) => _noticeMap[kind]!.label;

  static Color _foreground(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      'warning' => dark ? DelfosColors.warningDark : DelfosColors.warning,
      'info' => dark ? DelfosColors.infoDark : DelfosColors.info,
      _ => dark ? DelfosColors.darkMutedText : DelfosColors.lightMutedText,
    };
  }

  static Color _background(String tone, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (tone) {
      'warning' =>
        dark ? DelfosColors.warningSurfaceDark : DelfosColors.warningSurface,
      'info' => dark ? DelfosColors.infoSurfaceDark : DelfosColors.infoSurface,
      _ =>
        dark ? DelfosColors.darkSurfaceMuted : DelfosColors.lightSurfaceMuted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final mapping = _noticeMap[kind]!;
    final brightness = Theme.of(context).brightness;
    final fg = _foreground(mapping.tone, brightness);
    final bg = _background(mapping.tone, brightness);
    final dark = brightness == Brightness.dark;
    final textColor = dark ? DelfosColors.darkText : DelfosColors.lightText;
    final effectiveMessage = message ?? mapping.message;
    final padding = compact ? DelfosSpacing.xs : DelfosSpacing.sm;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DelfosRadius.md),
        border: Border(left: BorderSide(color: fg, width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            mapping.icon,
            size: compact ? DelfosIconSizes.sm : DelfosIconSizes.md,
            color: fg,
          ),
          const SizedBox(width: DelfosSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  mapping.label,
                  style: TextStyle(
                    color: fg,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 2),
                  Text(
                    effectiveMessage,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
