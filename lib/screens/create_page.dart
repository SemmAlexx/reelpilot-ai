import 'package:flutter/material.dart';

import '../app/app.dart';
import '../app/app_colors.dart';
import '../widgets/gradient_button.dart';
import '../widgets/premium_page.dart';
import 'result_page.dart';

class CreatePage extends StatefulWidget {
  final String initialTopic;
  final String initialNiche;
  final String initialPlatform;
  final String initialStyle;
  final String initialLength;
  final String initialInputLanguage;
  final String initialOutputLanguage;

  const CreatePage({
    super.key,
    this.initialTopic = '',
    this.initialNiche = 'Auto',
    this.initialPlatform = 'Reels',
    this.initialStyle = 'Expert',
    this.initialLength = '30 sec',
    this.initialInputLanguage = 'Auto',
    this.initialOutputLanguage = 'Same as topic',
  });

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  final topicController = TextEditingController();

  String niche = 'Auto';
  String platform = 'Reels';
  String style = 'Expert';
  String length = '30 sec';
  String inputLanguage = 'Auto';

  @override
  void initState() {
    super.initState();
    topicController.text = widget.initialTopic;
    niche = widget.initialNiche;
    platform = widget.initialPlatform;
    style = widget.initialStyle;
    length = widget.initialLength;
    inputLanguage = widget.initialInputLanguage;
    outputLanguage = widget.initialOutputLanguage;
  }
  String outputLanguage = 'Same as topic';
  String? topicError;

  @override
  void dispose() {
    topicController.dispose();
    super.dispose();
  }

  String _defaultLanguageFromDevice() {
    final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode.toLowerCase();

    switch (code) {
      case 'uk':
        return 'Ukrainian';
      case 'ru':
        return 'Russian';
      case 'es':
        return 'Spanish';
      case 'pt':
        return 'Portuguese';
      case 'de':
        return 'German';
      case 'fr':
        return 'French';
      case 'it':
        return 'Italian';
      case 'pl':
        return 'Polish';
      case 'tr':
        return 'Turkish';
      case 'ar':
        return 'Arabic';
      case 'hi':
        return 'Hindi';
      case 'id':
        return 'Indonesian';
      case 'ja':
        return 'Japanese';
      case 'ko':
        return 'Korean';
      default:
        return 'English';
    }
  }

  List<String> get _inputLanguageOptions => [
        'Auto',
        'English',
        'Ukrainian',
        'Russian',
        'Spanish',
        'Portuguese',
        'German',
        'French',
        'Italian',
        'Polish',
        'Turkish',
        'Arabic',
        'Hindi',
        'Indonesian',
        'Japanese',
        'Korean',
      ];

  List<String> get _outputLanguageOptions => [
        'Same as topic',
        'Auto',
        'English',
        'Ukrainian',
        'Russian',
        'Spanish',
        'Portuguese',
        'German',
        'French',
        'Italian',
        'Polish',
        'Turkish',
        'Arabic',
        'Hindi',
        'Indonesian',
        'Japanese',
        'Korean',
      ];

  String _resolvedInputLanguage() {
    return inputLanguage == 'Auto' ? _defaultLanguageFromDevice() : inputLanguage;
  }

  String _resolvedOutputLanguage() {
    if (outputLanguage == 'Auto') return _defaultLanguageFromDevice();
    if (outputLanguage == 'Same as topic') return 'Same as topic';
    return outputLanguage;
  }

  List<String> get _nicheOptions => [
        'Auto',
        'Beauty',
        'Fitness',
        'Business',
        'Food',
        'Education',
        'Lifestyle',
      ];

  String _localizedNicheTitle() {
    final t = AppText.of(context);
    if (t.code == 'uk') return 'Ніша';
    if (t.code == 'ru') return 'Ниша';
    return 'Niche';
  }

  String _localizedNicheLabel(String value) {
    final t = AppText.of(context);

    switch (value) {
      case 'Beauty':
        return t.beauty;
      case 'Fitness':
        return t.fitness;
      case 'Business':
        return t.business;
      case 'Food':
        return t.food;
      case 'Education':
        return t.education;
      case 'Lifestyle':
        return t.lifestyle;
      case 'Auto':
      default:
        return 'Auto';
    }
  }






  String _localizedTopicHint() {
    final t = AppText.of(context);

    if (t.code == 'uk') {
      switch (niche) {
        case 'Beauty':
          return 'Наприклад: догляд після губ, помилки після філерів, як підготуватись до процедури...';
        case 'Fitness':
          return 'Наприклад: тренування ніг, мотивація для залу, як схуднути без зривів...';
        case 'Business':
          return 'Наприклад: реклама послуги, як залучити клієнтів, офер для малого бізнесу...';
        case 'Food':
          return 'Наприклад: реклама кавʼярні, новий десерт, сніданки в закладі...';
        case 'Education':
          return 'Наприклад: користь курсу, порада для студентів, пояснення складної теми...';
        case 'Lifestyle':
          return 'Наприклад: ранкова рутина, звички для продуктивності, ідея для влогу...';
        case 'Auto':
        default:
          return t.topicHint;
      }
    }

    if (t.code == 'ru') {
      switch (niche) {
        case 'Beauty':
          return 'Например: уход после губ, ошибки после филлеров, как подготовиться к процедуре...';
        case 'Fitness':
          return 'Например: тренировка ног, мотивация для зала, как похудеть без срывов...';
        case 'Business':
          return 'Например: реклама услуги, как привлечь клиентов, оффер для малого бизнеса...';
        case 'Food':
          return 'Например: реклама кофейни, новый десерт, завтраки в заведении...';
        case 'Education':
          return 'Например: польза курса, совет для студентов, объяснение сложной темы...';
        case 'Lifestyle':
          return 'Например: утренняя рутина, привычки для продуктивности, идея для влога...';
        case 'Auto':
        default:
          return t.topicHint;
      }
    }

    switch (niche) {
      case 'Beauty':
        return 'Example: lip filler aftercare, filler mistakes, how to prepare for a procedure...';
      case 'Fitness':
        return 'Example: leg workout, gym motivation, how to lose weight without quitting...';
      case 'Business':
        return 'Example: service promo, how to attract clients, offer for a small business...';
      case 'Food':
        return 'Example: coffee shop promo, new dessert, breakfast offer for a cafe...';
      case 'Education':
        return 'Example: course benefits, student advice, explaining a difficult topic...';
      case 'Lifestyle':
        return 'Example: morning routine, productivity habits, vlog idea...';
      case 'Auto':
      default:
        return t.topicHint;
    }
  }

  String _nicheValidationMessage() {
    final t = AppText.of(context);
    final label = _localizedNicheLabel(niche);

    if (t.code == 'uk') {
      return 'Тема не схожа на нішу “$label”. Обери Auto або правильну нішу.';
    }

    if (t.code == 'ru') {
      return 'Тема не похожа на нишу “$label”. Выбери Auto или правильную нишу.';
    }

    return 'This topic does not look related to $label. Choose Auto or select the right niche.';
  }

  String _normalizeTopicForNiche(String value) {
    return value
        .toLowerCase()
        .replaceAll('ё', 'е')
        .replaceAll('ї', 'і')
        .replaceAll('є', 'е')
        .replaceAll('ґ', 'г')
        .replaceAll('ʼ', '')
        .replaceAll("'", '')
        .replaceAll(RegExp(r'[^a-zа-яі0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Map<String, List<String>> get _nicheKeywords => {
        'Beauty': [
          'lip', 'lips', 'filler', 'fillers', 'botox', 'skin', 'beauty', 'makeup',
          'cosmetic', 'cosmetology', 'face', 'hair', 'nail', 'nails', 'brows',
          'eyebrow', 'lashes', 'eyelash', 'salon', 'procedure', 'care', 'skincare',
          'aesthetic', 'massage', 'spa', 'laser', 'cleaning', 'peeling',
          'губ', 'філер', 'филер', 'ботокс', 'шкір', 'кож', 'косметолог',
          'космет', 'облич', 'лиц', 'волос', 'бров', 'вії', 'ресниц',
          'нігт', 'ногт', 'манікюр', 'маникюр', 'макіяж', 'макияж',
          'догляд', 'уход', 'процедур', 'салон', 'краса', 'красот',
          'естет', 'эстет', 'масаж', 'массаж', 'спа', 'лазер',
          'чистка', 'пілінг', 'пилинг',
        ],
        'Fitness': [
          'gym', 'fitness', 'workout', 'sport', 'training', 'muscle', 'weight',
          'fat', 'body', 'cardio', 'legs', 'arms', 'abs', 'calories', 'nutrition',
          'diet', 'protein', 'coach', 'exercise', 'stretching', 'run', 'running',
          'yoga', 'pilates', 'crossfit',
          'зал', 'спорт', 'фітнес', 'фитнес', 'трен', 'мяз', 'мышц',
          'вага', 'вес', 'схуд', 'похуд', 'жир', 'тіло', 'тело',
          'кардіо', 'кардио', 'ног', 'рук', 'прес', 'калор', 'харч',
          'питан', 'дієт', 'диет', 'білок', 'белок', 'тренер',
          'вправа', 'упражнен', 'розтяж', 'растяж', 'біг', 'бег',
          'йога', 'пілатес', 'пилатес', 'кросфіт', 'кроссфит',
        ],
        'Business': [
          'business', 'marketing', 'sales', 'sell', 'client', 'customer', 'offer',
          'service', 'advertising', 'ads', 'brand', 'startup', 'money', 'shop',
          'product', 'conversion', 'lead', 'profit', 'price', 'agency',
          'entrepreneur', 'launch', 'strategy', 'promotion', 'marketplace',
          'бізнес', 'бизнес', 'маркет', 'продаж', 'продажі', 'продажи',
          'клієнт', 'клиент', 'покуп', 'офер', 'послуг', 'услуг',
          'реклам', 'бренд', 'стартап', 'грош', 'деньг', 'магазин',
          'товар', 'продукт', 'конверс', 'лід', 'лид', 'прибут',
          'прибыл', 'ціна', 'цена', 'агенц', 'підприем', 'предприним',
          'запуск', 'стратег', 'просуван', 'продвиж', 'маркетплейс',
        ],
        'Food': [
          'food', 'coffee', 'cafe', 'restaurant', 'dessert', 'burger', 'burgers',
          'pizza', 'sushi', 'shawarma', 'sandwich', 'steak', 'breakfast', 'menu',
          'dish', 'drink', 'recipe', 'bakery', 'cake', 'bar', 'kitchen', 'lunch',
          'dinner', 'tea', 'latte', 'espresso', 'baklava', 'salad', 'soup',
          'pasta', 'meat', 'chicken', 'fish', 'vegan', 'grill',
          'їжа', 'іжа', 'еда', 'кава', 'кофе', 'кавяр', 'кофейн',
          'кафе', 'ресторан', 'десерт', 'бургер', 'бургери', 'бургерн',
          'піца', 'пицца', 'суші', 'суши', 'шаурм', 'сендвіч', 'сендвич',
          'стейк', 'снідан', 'завтрак', 'меню', 'страва', 'страви',
          'блюдо', 'блюда', 'напій', 'напиток', 'рецепт', 'пекар',
          'випіч', 'выпеч', 'торт', 'кухн', 'обід', 'обед', 'вечер',
          'вечеря', 'чай', 'лате', 'латте', 'еспресо', 'эспрессо',
          'салат', 'суп', 'паста', 'мяс', 'мʼяс', 'курк', 'рыб', 'риб',
          'гриль', 'веган',
        ],
        'Education': [
          'course', 'learning', 'learn', 'school', 'lesson', 'student', 'teacher',
          'exam', 'language', 'tutorial', 'knowledge', 'education', 'study',
          'university', 'homework', 'lecture', 'webinar', 'mentor', 'class',
          'guide', 'book', 'reading', 'english', 'math',
          'курс', 'навч', 'обуч', 'школ', 'урок', 'студент', 'вчител',
          'учител', 'екзам', 'экзам', 'іспит', 'язык', 'мова', 'тутор',
          'знан', 'освіт', 'образован', 'універ', 'универ', 'домаш',
          'лекц', 'вебінар', 'вебинар', 'ментор', 'клас', 'класс',
          'гайд', 'книг', 'читан', 'чтение', 'англ', 'матем',
        ],
        'Lifestyle': [
          'lifestyle', 'life', 'routine', 'habits', 'motivation', 'travel',
          'home', 'family', 'morning', 'productivity', 'vlog', 'style', 'day',
          'mindset', 'selfcare', 'cleaning', 'room', 'city', 'outfit', 'shopping',
          'date', 'relationship', 'friends', 'weekend',
          'лайфстайл', 'житт', 'жизн', 'рутин', 'звич', 'привыч',
          'мотивац', 'подорож', 'путешеств', 'дім', 'дом', 'сім',
          'сем', 'ранок', 'утро', 'продуктив', 'влог', 'стиль',
          'день', 'мислен', 'мышлен', 'саморозвит', 'саморазвит',
          'прибиран', 'уборк', 'кімнат', 'комнат', 'місто', 'город',
          'образ', 'шопінг', 'шопинг', 'побач', 'свидан', 'стосунк',
          'отношен', 'друз', 'вихідн', 'выходн',
        ],
      };

  bool _topicMatchesNiche(String topic, String targetNiche) {
    if (targetNiche == 'Auto') return true;

    final normalized = _normalizeTopicForNiche(topic);
    if (normalized.isEmpty) return false;

    final keywords = _nicheKeywords[targetNiche] ?? const <String>[];
    return keywords.any((keyword) {
      final normalizedKeyword = _normalizeTopicForNiche(keyword);
      return normalizedKeyword.isNotEmpty && normalized.contains(normalizedKeyword);
    });
  }

  String? _strongMatchedNiche(String topic) {
    final normalized = _normalizeTopicForNiche(topic);
    if (normalized.isEmpty) return null;

    String? bestNiche;
    var bestScore = 0;

    _nicheKeywords.forEach((nicheName, keywords) {
      final score = keywords.where((keyword) {
        final normalizedKeyword = _normalizeTopicForNiche(keyword);
        return normalizedKeyword.isNotEmpty && normalized.contains(normalizedKeyword);
      }).length;

      if (score > bestScore) {
        bestScore = score;
        bestNiche = nicheName;
      }
    });

    return bestScore > 0 ? bestNiche : null;
  }

  bool _topicLooksRelatedToNiche(String topic) {
    if (niche == 'Auto') return true;
    if (_topicMatchesNiche(topic, niche)) return true;

    final matchedNiche = _strongMatchedNiche(topic);

    // Якщо тема не схожа явно ні на одну нішу — не блокуємо.
    // Це важливо для коротких або креативних тем.
    if (matchedNiche == null) return true;

    // Блокуємо тільки якщо тема явно схожа на іншу нішу.
    return matchedNiche == niche;
  }

  String _normalizedTopic() {
    return topicController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String? _topicValidationError(String topic) {
    final words = topic
        .split(RegExp(r'\s+'))
        .map((word) => word.replaceAll(RegExp(r'[^A-Za-zА-Яа-яІіЇїЄєҐґ0-9]'), ''))
        .where((word) => word.isNotEmpty)
        .toList();

    bool isRandomWord(String word) {
      final lower = word.toLowerCase();

      if (lower.length < 4) return false;
      if (!RegExp(r'^[A-Za-zА-Яа-яІіЇїЄєҐґ]+$').hasMatch(lower)) return false;

      final hasVowel = RegExp(
        r'[aeiouyаеєиіїоуюя]',
        caseSensitive: false,
      ).hasMatch(lower);

      final repeatedCharacters = RegExp(r'^(.)\1{2,}$').hasMatch(lower);

      final longConsonantRun = RegExp(
        r'[bcdfghjklmnpqrstvwxyzбвгґджзйклмнпрстфхцчшщ]{4,}',
        caseSensitive: false,
      ).hasMatch(lower);

      final sameLetterCount = lower.split('').fold<Map<String, int>>(
        {},
        (map, char) => map..update(char, (value) => value + 1, ifAbsent: () => 1),
      );

      final mostRepeatedLetter = sameLetterCount.values.fold<int>(
        0,
        (max, value) => value > max ? value : max,
      );

      final repeatedLetterShare = mostRepeatedLetter / lower.length;

      return !hasVowel ||
          repeatedCharacters ||
          longConsonantRun ||
          repeatedLetterShare >= 0.72;
    }

    final hasRandomLetters = words.any(isRandomWord);

    final meaningfulWords = words.where((word) {
      final lower = word.toLowerCase();
      final hasEnoughLength = lower.length >= 3;
      final hasVowel = RegExp(
        r'[aeiouyаеєиіїоуюя]',
        caseSensitive: false,
      ).hasMatch(lower);

      return hasEnoughLength && hasVowel && !isRandomWord(lower);
    }).toList();

    final lettersOnly = topic.replaceAll(RegExp(r'[^A-Za-zА-Яа-яІіЇїЄєҐґ]'), '');

    if (topic.isEmpty) {
      return AppText.of(context).enterClearTopic;
    }

    if (hasRandomLetters) {
      return AppText.of(context).removeRandomLetters;
    }

    if (topic.length < 8 || meaningfulWords.length < 2 || lettersOnly.length < 6) {
      return AppText.of(context).addClearerTopic;
    }

    if (!_topicLooksRelatedToNiche(topic)) {
      return _nicheValidationMessage();
    }

    return null;
  }


  bool _hasDuplicateGeneration(String topic) {
    String normalize(String value) {
      return value
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-zа-яіїєґ0-9\s]'), '')
          .replaceAll(RegExp(r'\s+'), ' ');
    }

    final currentTopic = normalize(topic);

    return HistoryStore.items.value.any((item) {
      return normalize(item.topic) == currentTopic &&
          item.platform == platform &&
          item.style == style &&
          item.length == length &&
          item.inputLanguage == _resolvedInputLanguage() &&
          item.outputLanguage == _resolvedOutputLanguage();
    });
  }

  void _showValidationError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card2,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.pink.withValues(alpha: 0.45)),
            boxShadow: [
              BoxShadow(
                color: AppColors.pink.withValues(alpha: 0.20),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: AppColors.pink.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.error_outline_rounded, color: AppColors.pink, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppText.of(context).topicNeedsMoreDetail,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return PremiumPage(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            topBar(context, t.newGeneration),
            const SizedBox(height: 28),
            Text(
              t.whatVideoAbout,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: topicController,
              maxLines: 4,
              maxLength: 120,
              onChanged: (_) {
                if (topicError != null) {
                  setState(() => topicError = null);
                }
              },
              decoration: inputDecoration(_localizedTopicHint()),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: topicError == null
                  ? const SizedBox.shrink()
                  : Container(
                      key: ValueKey(topicError),
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.pink.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.pink.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline_rounded, color: AppColors.pink, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              topicError!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                height: 1.35,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            selector(_localizedNicheTitle(), niche, _nicheOptions, (v) => setState(() => niche = v), labelBuilder: _localizedNicheLabel),
            const SizedBox(height: 20),
            selector(
                t.platform,
                platform,
                ['TikTok', 'Reels', 'Shorts'],
                (v) => setState(() => platform = v),
                labelBuilder: AppText.of(context).platformLabel,
              ),
            const SizedBox(height: 20),
            selector(
                t.style,
                style,
                ['Expert', 'Premium', 'Bold', 'Funny'],
                (v) => setState(() => style = v),
                labelBuilder: AppText.of(context).styleLabel,
              ),
            const SizedBox(height: 20),
            selector(
                t.length,
                length,
                ['15 sec', '30 sec', '60 sec'],
                (v) => setState(() => length = v),
                labelBuilder: AppText.of(context).lengthLabel,
              ),
            const SizedBox(height: 30),
            GradientButton(
              text: t.generateScript,
              icon: Icons.bolt_rounded,
              onTap: () async {
                final finalTopic = _normalizedTopic();
                final validationError = _topicValidationError(finalTopic);

                if (validationError != null) {
                  setState(() => topicError = validationError);
                  _showValidationError(context, validationError);
                  return;
                }

                if (_hasDuplicateGeneration(finalTopic)) {
                  final duplicateMessage = t.duplicateGeneration;
                  setState(() => topicError = duplicateMessage);
                  _showValidationError(context, duplicateMessage);
                  return;
                }

                setState(() => topicError = null);

                await HistoryStore.add(
                  GenerationHistoryItem(
                    topic: finalTopic,
                    platform: platform,
                    style: style,
                    length: length,
                    niche: niche,
                    inputLanguage: _resolvedInputLanguage(),
                    outputLanguage: _resolvedOutputLanguage(),
                    createdAt: DateTime.now(),
                  ),
                );

                if (!context.mounted) return;

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ResultPage(
                      topic: finalTopic,
                      platform: platform,
                      style: style,
                      length: length,
                      niche: niche,
                      inputLanguage: _resolvedInputLanguage(),
                      outputLanguage: _resolvedOutputLanguage(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            Text(
              t.languages,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  languageSelector(
                    title: t.topicLanguage,
                    selected: inputLanguage,
                    values: _inputLanguageOptions,
                    onTap: (v) => setState(() => inputLanguage = v),
                    labelBuilder: AppText.of(context).languageLabel,
                  ),
                  const SizedBox(height: 18),
                  languageSelector(
                    title: t.outputLanguage,
                    selected: outputLanguage,
                    values: _outputLanguageOptions,
                    onTap: (v) => setState(() => outputLanguage = v),
                    labelBuilder: AppText.of(context).languageLabel,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${t.detected}: ${_defaultLanguageFromDevice()} • ${t.input}: ${_resolvedInputLanguage()} • ${t.output}: ${_resolvedOutputLanguage()}',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.muted),
      counterStyle: const TextStyle(color: AppColors.muted),
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.purple),
      ),
    );
  }

  Widget selector(
    String title,
    String selected,
    List<String> values,
    ValueChanged<String> onTap, {
    String Function(String value)? labelBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: values.map((value) {
            final isSelected = value == selected;
            return GestureDetector(
              onTap: () => onTap(value),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.purple.withValues(alpha: 0.24) : AppColors.card,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: isSelected ? AppColors.purple : AppColors.border),
                ),
                child: Text(
                  labelBuilder?.call(value) ?? value,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.muted,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
  Widget languageSelector({
    required String title,
    required String selected,
    required List<String> values,
    required ValueChanged<String> onTap,
    String Function(String value)? labelBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: values.map((value) {
            final isSelected = value == selected;
            return GestureDetector(
              onTap: () => onTap(value),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.pink.withValues(alpha: 0.20) : AppColors.card2,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: isSelected ? AppColors.pink : AppColors.border),
                ),
                child: Text(
                    value,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

}

Widget topBar(BuildContext context, String title) {
  return Row(
    children: [
      GestureDetector(
        onTap: () => Navigator.of(context).maybePop(),
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      const SizedBox(width: 18),
      Expanded(
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
        ),
      ),
      const SizedBox(width: 42),
    ],
  );
}
