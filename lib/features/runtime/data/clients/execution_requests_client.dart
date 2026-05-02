import '../../../../core/network/api_client.dart';
import '../../../data_catalog/data/dto/list_response_dto.dart';
import '../dto/execution_request_demo_execute_dto.dart';
import '../dto/execution_request_dry_run_dto.dart';
import '../dto/execution_request_dto.dart';
import '../dto/execution_request_event_dto.dart';

class ExecutionRequestsClient {
  const ExecutionRequestsClient(this._apiClient);

  final ApiClient _apiClient;

  Future<ListResponseDto<ExecutionRequestDto>> fetchExecutionRequests({
    required String tenantId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/runtime/execution-requests',
      queryParameters: {'tenantId': tenantId},
    );

    return ListResponseDto.fromJson(
      response.data,
      ExecutionRequestDto.fromJson,
    );
  }

  Future<ExecutionRequestDto> fetchExecutionRequestById({
    required String tenantId,
    required String executionRequestId,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/runtime/execution-requests/$executionRequestId',
      queryParameters: {'tenantId': tenantId},
    );

    return ExecutionRequestDto.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  Future<ExecutionRequestDto> createExecutionRequest({
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/runtime/execution-requests',
      data: data,
    );

    return ExecutionRequestDto.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  Future<ListResponseDto<ExecutionRequestEventDto>> listExecutionRequestEvents({
    required String tenantId,
    required String executionRequestId,
    String? eventType,
  }) async {
    final response = await _apiClient.get(
      '/api/v1/runtime/execution-requests/$executionRequestId/events',
      queryParameters: {
        'tenantId': tenantId,
        if (eventType != null && eventType.trim().isNotEmpty)
          'eventType': eventType.trim(),
      },
    );

    return ListResponseDto.fromJson(
      response.data,
      ExecutionRequestEventDto.fromJson,
    );
  }

  Future<ExecutionRequestEventDto> createExecutionRequestEvent({
    required String executionRequestId,
    required Map<String, Object?> data,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/runtime/execution-requests/$executionRequestId/events',
      data: data,
    );

    return ExecutionRequestEventDto.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  Future<ExecutionRequestDryRunDto> dryRunExecutionRequest({
    required String tenantId,
    required String executionRequestId,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/runtime/execution-requests/$executionRequestId/dry-run',
      queryParameters: {'tenantId': tenantId},
    );

    return ExecutionRequestDryRunDto.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  Future<ExecutionRequestDemoExecuteDto> demoExecuteExecutionRequest({
    required String tenantId,
    required String executionRequestId,
  }) async {
    final response = await _apiClient.post(
      '/api/v1/runtime/execution-requests/$executionRequestId/demo-execute',
      queryParameters: {'tenantId': tenantId},
    );

    return ExecutionRequestDemoExecuteDto.fromJson(
      response.data as Map<String, Object?>,
    );
  }
}
