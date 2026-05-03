import 'package:flutter/material.dart';

import '../../../../core/security/sensitive_values.dart';
import '../../../../shared/widgets/delfos_widgets.dart';

String executionRequestKindLabel(String kind) {
  return switch (kind) {
    'query' => 'Query declarativa',
    'dashboard' => 'Dashboard declarativo',
    'report' => 'Relatorio declarativo',
    _ => kind,
  };
}

String executionRequestStatusLabel(String status) {
  return switch (status) {
    'queued' => 'Pendente',
    'accepted' => 'Aceita',
    'blocked' => 'Bloqueada',
    'failed' => 'Falhou',
    'completed_demo' => 'Demo concluida',
    'not_supported' => 'Nao suportada',
    _ => status,
  };
}

String executionRequestStatusDescription(String status) {
  return switch (status) {
    'queued' =>
      'Solicitacao criada e aguardando validacao administrativa da foundation.',
    'accepted' => 'Aceita pela foundation. Nenhuma execucao real foi iniciada.',
    'blocked' =>
      'Ha pendencias declarativas. Revise blockers antes de tentar a demo.',
    'failed' =>
      'Falha administrativa registrada com mensagem segura para suporte.',
    'completed_demo' =>
      'Demo concluida com resultado ficticio. Nenhuma fonte de cliente foi acessada.',
    'not_supported' => 'Fluxo ainda nao suportado pela foundation atual.',
    _ => 'Status informado pela API foundation.',
  };
}

String executionRequestModeLabel(String mode) {
  return switch (mode) {
    'dry_run' => 'Dry-run declarativo',
    'demo' => 'Demo ficticia',
    'future_runtime' => 'Runtime futuro',
    _ => mode,
  };
}

String executionRequestModeDescription(String mode) {
  return switch (mode) {
    'dry_run' =>
      'Valida readiness declarativa sem executar query, conector ou export.',
    'demo' =>
      'Gera apenas resposta ficticia e controlada para demonstrar o fluxo.',
    'future_runtime' =>
      'Representa uma solicitacao para execucao real futura, ainda nao implementada.',
    _ => 'Modo informado pela API foundation.',
  };
}

String executionRequestEventLabel(String eventType) {
  return switch (eventType) {
    'requested' => 'Solicitada',
    'accepted' => 'Aceita',
    'status_changed' => 'Status alterado',
    'blocked' => 'Bloqueada',
    'failed' => 'Falhou',
    'completed_demo' => 'Demo concluida',
    'not_supported' => 'Nao suportada',
    'note_added' => 'Nota administrativa',
    _ => eventType,
  };
}

String executionRequestReasonLabel(String? reason) {
  return switch (reason) {
    'runtime_foundation_only' => 'Foundation administrativa',
    'dry_run_readiness_checked' => 'Readiness declarativa verificada',
    'demo_runtime_executor_foundation' => 'Executor demo foundation',
    null || '' => 'Sem reason informado',
    _ => _safeCopy(reason),
  };
}

IconData executionRequestStatusIcon(String status) {
  return switch (status) {
    'queued' => Icons.schedule_outlined,
    'accepted' => Icons.check_circle_outline,
    'blocked' => Icons.report_problem_outlined,
    'failed' => Icons.error_outline,
    'completed_demo' => Icons.task_alt_outlined,
    'not_supported' => Icons.block_outlined,
    _ => Icons.info_outline,
  };
}

String _safeCopy(String value) {
  final sanitized = sanitizeDeclarativeText(value);
  return sanitized == sensitiveValuePlaceholder ? '-' : sanitized;
}

CatalogBadgeTone readinessTone({
  required int blockers,
  required int warnings,
}) {
  if (blockers > 0) {
    return CatalogBadgeTone.danger;
  }
  if (warnings > 0) {
    return CatalogBadgeTone.warning;
  }
  return CatalogBadgeTone.success;
}
