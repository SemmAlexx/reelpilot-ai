import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/app_colors.dart';
import '../widgets/gradient_button.dart';
import '../widgets/premium_card.dart';
import '../widgets/premium_page.dart';
import '../widgets/reelpilot_logo.dart';
import 'create_page.dart';
import 'result_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  IconData _nicheIcon(String niche) {
    switch (niche) {
      case 'Beauty':
        return Icons.brush_rounded;
      case 'Fitness':
        return Icons.fitness_center_rounded;
      case 'Business':
        return Icons.business_center_rounded;
      case 'Food':
        return Icons.fastfood_rounded;
      case 'Education':
        return Icons.school_rounded;
      case 'Lifestyle':
        return Icons.spa_rounded;
      case 'Auto':
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  List<GenerationHistoryItem> _fallbackExamples() {
    return [
      GenerationHistoryItem(
        topic: 'Смачний бургер для кафе',
        platform: 'Reels',
        style: 'Premium',
        length: '30 sec',
        niche: 'Food',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Ідеальні губи після процедури',
        platform: 'TikTok',
        style: 'Expert',
        length: '30 sec',
        niche: 'Beauty',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Тренування ніг вдома',
        platform: 'Shorts',
        style: 'Bold',
        length: '15 sec',
        niche: 'Fitness',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Як продати послугу дорожче',
        platform: 'Reels',
        style: 'Expert',
        length: '60 sec',
        niche: 'Business',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: '3 помилки у вивченні англійської',
        platform: 'TikTok',
        style: 'Expert',
        length: '30 sec',
        niche: 'Education',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Ранкова рутина без стресу',
        platform: 'Reels',
        style: 'Premium',
        length: '30 sec',
        niche: 'Lifestyle',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Авторська піца тижня',
        platform: 'TikTok',
        style: 'Funny',
        length: '15 sec',
        niche: 'Food',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Догляд після збільшення губ',
        platform: 'Reels',
        style: 'Expert',
        length: '60 sec',
        niche: 'Beauty',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Як почати бігати з нуля',
        platform: 'Shorts',
        style: 'Bold',
        length: '30 sec',
        niche: 'Fitness',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
      GenerationHistoryItem(
        topic: 'Кавʼярня, в яку хочеться повернутись',
        platform: 'Reels',
        style: 'Premium',
        length: '30 sec',
        niche: 'Food',
        inputLanguage: 'Auto',
        outputLanguage: 'Same as topic',
        createdAt: DateTime(2026),
      ),
    ];
  }

  GenerationHistoryItem _fallbackExample() {
    final items = _fallbackExamples();
    final index = DateTime.now().day % items.length;
    return items[index];
  }

  void _openExample(BuildContext context, GenerationHistoryItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreatePage(
          initialTopic: item.topic,
          initialNiche: item.niche,
          initialPlatform: item.platform,
          initialStyle: item.style,
          initialLength: item.length,
          initialInputLanguage: item.inputLanguage,
          initialOutputLanguage: item.outputLanguage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return PremiumPage(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ReelPilotLogo(),
                Icon(Icons.workspace_premium, color: AppColors.gold),
              ],
            ),
            const SizedBox(height: 34),
            Text(
              t.heroTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                height: 1.05,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              t.heroSubtitle,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 15,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 26),
            GradientButton(
              text: t.newGeneration,
              icon: Icons.auto_awesome,
              onTap: () => openCreateWithNiche(context, 'Auto'),
            ),
            const SizedBox(height: 30),
            Text(
              t.popularNiches,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                NicheCard(
                  icon: Icons.brush_rounded,
                  title: t.beauty,
                  onTap: () => openCreateWithNiche(context, 'Beauty'),
                ),
                NicheCard(
                  icon: Icons.fitness_center_rounded,
                  title: t.fitness,
                  onTap: () => openCreateWithNiche(context, 'Fitness'),
                ),
                NicheCard(
                  icon: Icons.business_center_rounded,
                  title: t.business,
                  onTap: () => openCreateWithNiche(context, 'Business'),
                ),
                NicheCard(
                  icon: Icons.fastfood_rounded,
                  title: t.food,
                  onTap: () => openCreateWithNiche(context, 'Food'),
                ),
                NicheCard(
                  icon: Icons.school_rounded,
                  title: t.education,
                  onTap: () => openCreateWithNiche(context, 'Education'),
                ),
                NicheCard(
                  icon: Icons.spa_rounded,
                  title: t.lifestyle,
                  onTap: () => openCreateWithNiche(context, 'Lifestyle'),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              t.recentExample,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            ValueListenableBuilder<List<GenerationHistoryItem>>(
              valueListenable: HistoryStore.items,
              builder: (context, items, _) {
                final item = items.isNotEmpty
                    ? items.first
                    : _fallbackExample();

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openExample(context, item),
                  child: PremiumCard(
                    child: Row(
                      children: [
                        Icon(
                          _nicheIcon(item.niche),
                          color: AppColors.purple,
                          size: 34,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.topic,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${AppText.of(context).lengthLabel(item.length)} • ${AppText.of(context).nicheLabel(item.niche)}',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.muted),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

void openCreateWithNiche(BuildContext context, String niche) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => CreatePage(initialNiche: niche)));
}

class NicheCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const NicheCard({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: PremiumCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.purple, size: 30),
            const SizedBox(height: 9),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
