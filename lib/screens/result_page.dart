import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/app.dart';
import '../app/app_colors.dart';
import '../widgets/premium_card.dart';
import '../widgets/premium_page.dart';
import '../widgets/reelpilot_logo.dart';
import 'create_page.dart';
import '../services/ai_generator_service.dart';

class ResultPage extends StatefulWidget {
  final String topic;
  final String platform;
  final String style;
  final String length;
  final String niche;
  final String inputLanguage;
  final String outputLanguage;

  const ResultPage({
    super.key,
    required this.topic,
    required this.platform,
    required this.style,
    required this.length,
    this.niche = 'Auto',
    this.inputLanguage = 'Auto',
    this.outputLanguage = 'Same as topic',
  });

  static Widget resultTab(
    BuildContext context,
    String label,
    String content, {
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.purple,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: TextStyle(
                color: Colors.white,
                fontSize: fontSize,
                height: 1.48,
                fontWeight: fontWeight,
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: content));

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppText.of(context).copiedToClipboard),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.card2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
              },
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.purple.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    AppText.of(context).copy,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  Future<GenerationResult>? _resultFuture;
  Timer? _loadingTimer;
  int _loadingStep = 0;

  static const List<String> _loadingSteps = [
    'Analyzing your topic',
    'Building the hook',
    'Writing the script',
    'Selecting hashtags',
    'Final quality review',
  ];

  @override
  void initState() {
    super.initState();

    _loadingTimer = Timer.periodic(const Duration(milliseconds: 1150), (_) {
      if (!mounted) return;

      setState(() {
        _loadingStep = (_loadingStep + 1) % _loadingSteps.length;
      });
    });
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _resultFuture ??= AiGeneratorService.generateAsync(
      topic: widget.topic,
      platform: widget.platform,
      style: widget.style,
      length: widget.length,
      selectedNiche: widget.niche,
      inputLanguage: widget.inputLanguage,
      outputLanguage: widget.outputLanguage,
      appLanguageCode: AppText.of(context).code,
    ).whenComplete(() => _loadingTimer?.cancel());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return PremiumPage(
      child: DefaultTabController(
        length: 4,
        child: FutureBuilder<GenerationResult>(
          future: _resultFuture,
          builder: (context, snapshot) {
            final result = snapshot.data;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: topBar(context, t.generationResult),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: PremiumCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: AppColors.purple,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${widget.platform} • ${AppText.of(context).styleLabel(widget.style)} • ${AppText.of(context).lengthLabel(widget.length)} • ${AppText.of(context).nicheLabel(widget.niche)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (snapshot.hasError) ...[
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: PremiumCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Generation unavailable',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No AI result was returned. Check your local backend and try again.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => Navigator.maybePop(context),
                                child: const Text('Back to editor'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else if (result == null) ...[
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: PremiumCard(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 270,
                                height: 200,
                                child: TweenAnimationBuilder<double>(
                                  key: ValueKey(_loadingStep),
                                  tween: Tween<double>(begin: 0, end: 1),
                                  duration: const Duration(milliseconds: 1050),
                                  curve: Curves.easeInOutCubic,
                                  builder: (context, value, child) {
                                    final floatingOffset = 9 * (1 - value);

                                    return Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Positioned(
                                          top: 8 + floatingOffset,
                                          left: 8,
                                          child: _GenerationChip(
                                            icon: Icons.bolt_rounded,
                                            label: 'Hook',
                                            opacity: value,
                                          ),
                                        ),
                                        Positioned(
                                          top: 24 - floatingOffset,
                                          right: 0,
                                          child: _GenerationChip(
                                            icon:
                                                Icons.format_align_left_rounded,
                                            label: 'Script',
                                            opacity: value,
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 18 - floatingOffset,
                                          left: 0,
                                          child: _GenerationChip(
                                            icon: Icons.subtitles_rounded,
                                            label: 'Caption',
                                            opacity: value,
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 2 + floatingOffset,
                                          right: 0,
                                          child: _GenerationChip(
                                            icon: Icons.tag_rounded,
                                            label: 'Hashtags',
                                            opacity: value,
                                          ),
                                        ),
                                        Transform.rotate(
                                          angle: (value - 0.5) * 0.06,
                                          child: Transform.scale(
                                            scale: 0.94 + (value * 0.06),
                                            child: const ReelPilotLogo(
                                              size: 88,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Creating your content',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 11),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.18),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  _loadingSteps[_loadingStep],
                                  key: ValueKey(_loadingStep),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.purple,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'ReelPilot is shaping your hook, script, caption and hashtag strategy.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  if (result.isDemo && AiGeneratorService.useBackendAi)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Text('Demo response · not an AI-generated result'),
                    ),
                  TabBar(
                    isScrollable: true,
                    indicatorColor: AppColors.purple,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.muted,
                    tabs: [
                      Tab(text: t.hook),
                      Tab(text: t.script),
                      Tab(text: t.caption),
                      Tab(text: t.hashtags),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        ResultPage.resultTab(
                          context,
                          t.viralHook,
                          result.hook,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                        ResultPage.resultTab(
                          context,
                          '${t.script.toUpperCase()} · ${widget.length}',
                          result.script,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                        ResultPage.resultTab(
                          context,
                          t.caption.toUpperCase(),
                          result.caption,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                        ResultPage.resultTab(
                          context,
                          t.hashtags.toUpperCase(),
                          result.hashtags,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GenerationChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final double opacity;

  const _GenerationChip({
    required this.icon,
    required this.label,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.card2.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.purple.withValues(alpha: 0.34)),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.purple, size: 14),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GenerationHistoryItem {
  final String topic;
  final String platform;
  final String style;
  final String length;
  final String niche;
  final String inputLanguage;
  final String outputLanguage;
  final DateTime createdAt;

  const GenerationHistoryItem({
    required this.topic,
    required this.platform,
    required this.style,
    required this.length,
    this.niche = 'Auto',
    this.inputLanguage = 'Auto',
    this.outputLanguage = 'Same as topic',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'platform': platform,
      'style': style,
      'length': length,
      'niche': niche,
      'inputLanguage': inputLanguage,
      'outputLanguage': outputLanguage,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory GenerationHistoryItem.fromJson(Map<String, dynamic> json) {
    return GenerationHistoryItem(
      topic: (json['topic'] as String?)?.trim().isNotEmpty == true
          ? json['topic'] as String
          : 'Short video idea',
      platform: json['platform'] as String? ?? 'Reels',
      style: json['style'] as String? ?? 'Expert',
      length: json['length'] as String? ?? '30 sec',
      niche: json['niche'] as String? ?? 'Auto',
      inputLanguage: json['inputLanguage'] as String? ?? 'Auto',
      outputLanguage: json['outputLanguage'] as String? ?? 'Same as topic',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class HistoryStore {
  static const _storageKey = 'generation_history_items_v1';
  static final ValueNotifier<List<GenerationHistoryItem>> items =
      ValueNotifier<List<GenerationHistoryItem>>([]);

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    _loaded = true;

    if (raw == null || raw.trim().isEmpty) {
      items.value = [];
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        items.value = [];
        return;
      }

      items.value = decoded
          .whereType<Map>()
          .map(
            (item) =>
                GenerationHistoryItem.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (_) {
      items.value = [];
    }
  }

  static Future<void> add(GenerationHistoryItem item) async {
    items.value = [item, ...items.value].take(50).toList();
    await _save();
  }

  static Future<void> clear() async {
    items.value = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  static Future<void> remove(GenerationHistoryItem item) async {
    items.value = items.value.where((existing) {
      return !(existing.topic == item.topic &&
          existing.platform == item.platform &&
          existing.style == item.style &&
          existing.length == item.length &&
          existing.inputLanguage == item.inputLanguage &&
          existing.outputLanguage == item.outputLanguage &&
          existing.createdAt == item.createdAt);
    }).toList();

    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      items.value.map((item) => item.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }
}
