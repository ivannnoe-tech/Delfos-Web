import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/api_status_repository.dart';
import '../domain/api_health_status.dart';

final apiHealthStatusProvider = FutureProvider<ApiHealthStatus>((ref) {
  return ref.watch(apiStatusRepositoryProvider).fetchHealth();
});
