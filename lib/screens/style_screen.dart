import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/app_category.dart';
import '../models/style_option.dart';
import '../providers/workflow_providers.dart';
import '../widgets/style_choice_card.dart';

class StyleScreen extends ConsumerStatefulWidget {
  const StyleScreen({super.key});

  @override
  ConsumerState<StyleScreen> createState() => _StyleScreenState();
}

class _StyleScreenState extends ConsumerState<StyleScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final category = ref.read(selectedCategoryProvider);
      if (category != null &&
          ref.read(selectedStyleProvider) == null &&
          category.styles.isNotEmpty) {
        ref.read(selectedStyleProvider.notifier).state = category.styles.first;
      }
      _controller.text = ref.read(customStyleProvider);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = ref.watch(selectedCategoryProvider);
    final List<StyleOption> styles = category?.styles ?? const <StyleOption>[];
    final selectedStyle = ref.watch(selectedStyleProvider);
    final customStyle = ref.watch(customStyleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Style')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: category == null
              ? _MissingCategoryState(onGoHome: () => context.goNamed('home'))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CategoryHeader(category: category),
                    const SizedBox(height: 18),
                    Text(
                      'Preset styles',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 178,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          final option = styles[index];
                          return StyleChoiceCard(
                            option: option,
                            selected: selectedStyle?.id == option.id,
                            onTap: () {
                              ref.read(selectedStyleProvider.notifier).state =
                                  option;
                              _controller.clear();
                              ref.read(customStyleProvider.notifier).state = '';
                            },
                          );
                        },
                        separatorBuilder: (context, separatorIndex) =>
                            const SizedBox(width: 12),
                        itemCount: styles.length,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Custom style description',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText:
                            'Example: bright neutral interior with walnut furniture and soft daylight',
                      ),
                      onChanged: (value) {
                        ref.read(customStyleProvider.notifier).state = value;
                        if (value.trim().isNotEmpty) {
                          ref.read(selectedStyleProvider.notifier).state = null;
                        }
                      },
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: _canGenerate(selectedStyle, customStyle)
                          ? () => context.goNamed('loading')
                          : null,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Generate'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  bool _canGenerate(StyleOption? selectedStyle, String customStyle) {
    return selectedStyle != null || customStyle.trim().isNotEmpty;
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.category});

  final AppCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: category.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(category.icon, color: category.accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  category.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            category.subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingCategoryState extends StatelessWidget {
  const _MissingCategoryState({required this.onGoHome});

  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.warning_amber_rounded, size: 56),
          const SizedBox(height: 12),
          Text(
            'No category selected',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onGoHome, child: const Text('Back to Home')),
        ],
      ),
    );
  }
}
