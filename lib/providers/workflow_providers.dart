import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_category.dart';
import '../models/generation_record.dart';
import '../models/generation_state.dart';
import '../models/style_option.dart';
import '../services/api_service.dart';
import '../services/history_storage.dart';

final selectedCategoryProvider = StateProvider<AppCategory?>((ref) => null);
final selectedImageProvider = StateProvider<File?>((ref) => null);
final selectedStyleProvider = StateProvider<StyleOption?>((ref) => null);
final customStyleProvider = StateProvider<String>((ref) => '');

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());
final historyStorageProvider = Provider<HistoryStorage>(
  (ref) => HistoryStorage(),
);

final generationControllerProvider =
    NotifierProvider<GenerationController, GenerationState>(
      GenerationController.new,
    );
final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<GenerationRecord>>(
      HistoryController.new,
    );

class GenerationController extends Notifier<GenerationState> {
  @override
  GenerationState build() => GenerationState.idle();

  Future<void> generate() async {
    final category = ref.read(selectedCategoryProvider);
    final image = ref.read(selectedImageProvider);
    final presetStyle = ref.read(selectedStyleProvider);
    final customStyle = ref.read(customStyleProvider).trim();

    if (category == null) {
      state = GenerationState.error('Choose a category before generating.');
      return;
    }

    if (image == null) {
      state = GenerationState.error(
        'Pick a photo from your camera or gallery first.',
      );
      return;
    }

    final styleLabel = customStyle.isNotEmpty
        ? customStyle
        : presetStyle?.label;
    if (styleLabel == null || styleLabel.isEmpty) {
      state = GenerationState.error(
        'Choose a style or describe a custom look.',
      );
      return;
    }

    state = GenerationState.loading();

    try {
      final afterImageUrl = await ref
          .read(apiServiceProvider)
          .generateImage(
            image: image,
            category: category.title,
            style: styleLabel,
          );

      final record = GenerationRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        categoryId: category.id,
        categoryLabel: category.title,
        styleLabel: styleLabel,
        beforeImagePath: image.path,
        afterImageUrl: afterImageUrl,
        createdAt: DateTime.now(),
        customStyle: customStyle.isNotEmpty ? customStyle : null,
      );

      state = GenerationState.success(record);
      await ref.read(historyControllerProvider.notifier).addRecord(record);
    } catch (error) {
      state = GenerationState.error(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void clearResult() {
    state = GenerationState.idle();
  }
}

class HistoryController extends AsyncNotifier<List<GenerationRecord>> {
  @override
  Future<List<GenerationRecord>> build() async {
    return ref.read(historyStorageProvider).load();
  }

  Future<void> addRecord(GenerationRecord record) async {
    final current = [
      record,
      ...(state.valueOrNull ?? const <GenerationRecord>[]),
    ];
    state = AsyncValue.data(current);
    await ref.read(historyStorageProvider).save(current);
  }

  Future<void> clearAll() async {
    state = const AsyncValue.data(<GenerationRecord>[]);
    await ref.read(historyStorageProvider).save(const <GenerationRecord>[]);
  }
}

String buildStyleSummary(StyleOption? presetStyle, String customStyle) {
  final text = customStyle.trim();
  if (text.isNotEmpty) {
    return text;
  }
  return presetStyle?.label ?? '';
}

String historySeedForRecord(GenerationRecord record) {
  final payload = jsonEncode({
    'id': record.id,
    'category': record.categoryId,
    'style': record.styleLabel,
  });
  return payload.hashCode.abs().toString();
}
