import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/app_colors.dart';
import '../widgets/premium_card.dart';
import '../widgets/premium_page.dart';
import 'result_page.dart';
import 'shared/empty_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return ValueListenableBuilder<List<GenerationHistoryItem>>(
      valueListenable: HistoryStore.items,
      builder: (context, items, _) {
        if (items.isEmpty) {
          return EmptyPage(
            icon: Icons.history_rounded,
            title: t.history,
            subtitle: t.historySubtitle,
          );
        }

        return PremiumPage(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            itemCount: items.length + 1,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.history,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        await HistoryStore.clear();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          t.clear,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              final item = items[index - 1];

              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ResultPage(
                        topic: item.topic,
                        platform: item.platform,
                        style: item.style,
                        length: item.length,
                        niche: item.niche,
                        inputLanguage: item.inputLanguage,
                        outputLanguage: item.outputLanguage,
                      ),
                    ),
                  );
                },
                child: PremiumCard(
                  child: Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: AppColors.purple.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: AppColors.purple),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.topic,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${AppText.of(context).lengthLabel(item.length)} • ${AppText.of(context).nicheLabel(item.niche)}',
                              style: const TextStyle(color: AppColors.muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: t.deleteGeneration,
                        onPressed: () async {
                          await HistoryStore.remove(item);
                        },
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.muted),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
