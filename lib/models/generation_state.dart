import 'generation_record.dart';

enum GenerationStatus { idle, loading, success, error }

class GenerationState {
  const GenerationState({required this.status, this.record, this.errorMessage});

  factory GenerationState.idle() =>
      const GenerationState(status: GenerationStatus.idle);
  factory GenerationState.loading() =>
      const GenerationState(status: GenerationStatus.loading);
  factory GenerationState.success(GenerationRecord record) =>
      GenerationState(status: GenerationStatus.success, record: record);
  factory GenerationState.error(String message) =>
      GenerationState(status: GenerationStatus.error, errorMessage: message);

  final GenerationStatus status;
  final GenerationRecord? record;
  final String? errorMessage;

  GenerationState copyWith({
    GenerationStatus? status,
    GenerationRecord? record,
    String? errorMessage,
  }) {
    return GenerationState(
      status: status ?? this.status,
      record: record ?? this.record,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
