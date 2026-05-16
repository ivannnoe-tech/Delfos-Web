import 'dart:async';

import 'package:delfos_web/core/error/app_error.dart';
import 'package:delfos_web/features/api_status/application/api_status_provider.dart';
import 'package:delfos_web/features/api_status/domain/api_health_status.dart';
import 'package:delfos_web/features/api_status/presentation/api_status_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the loading state while the health check is pending',
      (tester) async {
    final completer = Completer<ApiHealthStatus>();

    await tester.pumpWidget(
      _TestApp(
        overrides: [
          apiHealthStatusProvider.overrideWith((ref) => completer.future),
        ],
      ),
    );

    expect(find.text('Consultando API'), findsOneWidget);
  });

  testWidgets('shows a healthy status with service and version details',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          apiHealthStatusProvider.overrideWith(
            (ref) async => const ApiHealthStatus(
              isHealthy: true,
              message: 'API operacional.',
              service: 'delfos-api',
              version: '0.1.0',
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Disponível'), findsOneWidget);
    expect(find.text('API operacional.'), findsOneWidget);
    expect(find.text('delfos-api'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
  });

  testWidgets('shows an unavailable badge when the API is not healthy',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          apiHealthStatusProvider.overrideWith(
            (ref) async => const ApiHealthStatus(
              isHealthy: false,
              message: 'API indisponível no momento.',
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Indisponível'), findsOneWidget);
  });

  testWidgets('shows a safe error state with request identifiers',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          apiHealthStatusProvider.overrideWith((ref) {
            throw const AppError(
              type: AppErrorType.unavailable,
              message: 'Falha ao consultar a API.',
              requestId: 'req-9',
              correlationId: 'corr-9',
            );
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Não foi possível consultar a API'), findsOneWidget);
    expect(find.textContaining('req-9'), findsOneWidget);
    expect(find.textContaining('corr-9'), findsOneWidget);
  });

  testWidgets('never renders raw non-AppError details in the error state',
      (tester) async {
    await tester.pumpWidget(
      _TestApp(
        overrides: [
          apiHealthStatusProvider.overrideWith((ref) {
            throw Exception('x-delfos-admin-key=must-not-leak-secret');
          }),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Verifique se a API está rodando'), findsOneWidget);
    expect(find.textContaining('must-not-leak-secret'), findsNothing);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.overrides});

  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: const MaterialApp(
        home: Scaffold(
          body: ApiStatusPage(),
        ),
      ),
    );
  }
}
