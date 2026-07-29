import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/app_category.dart';
import '../models/generation_record.dart';
import '../providers/workflow_providers.dart';
import '../services/media_service.dart';
import '../widgets/before_after_slider.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, this.record});

  final GenerationRecord? record;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  final MediaService _mediaService = MediaService();
  bool _hydrated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hydrated || widget.record == null) {
      return;
    }

    _hydrated = true;
    final record = widget.record!;
    final category = AppCategory.byId(record.categoryId);
    if (category != null) {
      ref.read(selectedCategoryProvider.notifier).state = category;
    }

    final beforeFile = File(record.beforeImagePath);
    if (beforeFile.existsSync()) {
      ref.read(selectedImageProvider.notifier).state = beforeFile;
    }

    ref.read(customStyleProvider.notifier).state = record.customStyle ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final generationRecord =
        widget.record ?? ref.watch(generationControllerProvider).record;

    if (generationRecord == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.image_not_supported_outlined, size: 64),
                const SizedBox(height: 12),
                Text(
                  'No result available',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.goNamed('home'),
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        actions: [
          IconButton(
            onPressed: () => context.goNamed('home'),
            icon: const Icon(Icons.home_rounded),
            tooltip: 'Back to home',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ResultHero(record: generationRecord),
              const SizedBox(height: 14),
              BeforeAfterSlider(
                beforeImagePath: generationRecord.beforeImagePath,
                afterImageUrl: generationRecord.afterImageUrl,
              ),
              const SizedBox(height: 14),
              _DetailCard(record: generationRecord),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width >= 600
                        ? 220
                        : double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _saveToGallery(context, generationRecord),
                      icon: const Icon(Icons.save_alt_rounded),
                      label: const Text('Save to Gallery'),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width >= 600
                        ? 160
                        : double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _shareResult(context, generationRecord),
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('Share'),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width >= 600
                        ? 180
                        : double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        ref.read(customStyleProvider.notifier).state = '';
                        ref.read(selectedStyleProvider.notifier).state = null;
                        context.goNamed('style');
                      },
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Try Another Style'),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width >= 600
                        ? 160
                        : double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        ref.read(selectedCategoryProvider.notifier).state =
                            null;
                        ref.read(selectedImageProvider.notifier).state = null;
                        ref.read(selectedStyleProvider.notifier).state = null;
                        ref.read(customStyleProvider.notifier).state = '';
                        ref
                            .read(generationControllerProvider.notifier)
                            .clearResult();
                        context.goNamed('home');
                      },
                      icon: const Icon(Icons.home_rounded),
                      label: const Text('Back to Home'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveToGallery(
    BuildContext context,
    GenerationRecord record,
  ) async {
    try {
      await _mediaService.saveUrlToGallery(
        url: record.afterImageUrl,
        fileName: 'before_after_${record.id}',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Saved to gallery')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }

  Future<void> _shareResult(
    BuildContext context,
    GenerationRecord record,
  ) async {
    try {
      await _mediaService.shareUrl(
        url: record.afterImageUrl,
        fileName: 'before_after_${record.id}',
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
      }
    }
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.record});

  final GenerationRecord record;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final dateLabel = localizations.formatMediumDate(record.createdAt);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            record.categoryLabel,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            record.customStyle == null || record.customStyle!.isEmpty
                ? record.styleLabel
                : 'Custom style: ${record.customStyle}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$dateLabel · ${TimeOfDay.fromDateTime(record.createdAt).format(context)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultHero extends StatelessWidget {
  const _ResultHero({required this.record});

  final GenerationRecord record;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.categoryLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  record.customStyle == null || record.customStyle!.isEmpty
                      ? record.styleLabel
                      : record.customStyle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
