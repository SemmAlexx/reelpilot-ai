import 'dart:convert';
import 'dart:io';

// Local templates are the default portfolio demo. Backend mode is explicit;
// provider keys belong only in the backend environment.

class GenerationResult {
  final String hook;
  final String script;
  final String caption;
  final String hashtags;
  final bool isDemo;

  const GenerationResult({
    required this.hook,
    required this.script,
    required this.caption,
    required this.hashtags,
    this.isDemo = false,
  });
}

class AiGenerationRequest {
  final String topic;
  final String platform;
  final String style;
  final String length;
  final String selectedNiche;
  final String inputLanguage;
  final String outputLanguage;
  final String appLanguageCode;

  const AiGenerationRequest({
    required this.topic,
    required this.platform,
    required this.style,
    required this.length,
    required this.selectedNiche,
    required this.inputLanguage,
    required this.outputLanguage,
    required this.appLanguageCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'platform': platform,
      'style': style,
      'length': length,
      'selectedNiche': selectedNiche,
      'inputLanguage': inputLanguage,
      'outputLanguage': outputLanguage,
      'appLanguageCode': appLanguageCode,
    };
  }
}

class AiGeneratorService {
  const AiGeneratorService._();

  static const bool useBackendAi = bool.fromEnvironment('USE_BACKEND_AI');

  // Android emulator uses 10.0.2.2 to reach the Mac host machine.
  static const String backendGenerateUrl = String.fromEnvironment(
    'BACKEND_GENERATE_URL',
    defaultValue: 'http://10.0.2.2:8787/generate',
  );

  /*
   * Backend transport contract
   * --------------------------
   *
   * Endpoint:
   * POST /generate
   *
   * Request JSON:
   * {
   *   "topic": "тренування ніг вдома",
   *   "platform": "Reels",
   *   "style": "Bold",
   *   "length": "15 sec",
   *   "selectedNiche": "Fitness",
   *   "inputLanguage": "Ukrainian",
   *   "outputLanguage": "Same as topic",
   *   "appLanguageCode": "uk"
   * }
   *
   * Response JSON:
   * {
   *   "hook": "...",
   *   "script": "...",
   *   "caption": "...",
   *   "hashtags": "..."
   * }
   *
   * Production rule:
   * - Flutter must NOT store the AI API key.
   * - Flutter sends request to our backend.
   * - Backend securely calls the AI provider.
   * - Backend/network/API failures remain visible; no silent template fallback.
   */

  static GenerationResult generate({
    required String topic,
    required String platform,
    required String style,
    required String length,
    required String selectedNiche,
    required String inputLanguage,
    required String outputLanguage,
    required String appLanguageCode,
  }) {
    final request = AiGenerationRequest(
      topic: topic,
      platform: platform,
      style: style,
      length: length,
      selectedNiche: selectedNiche,
      inputLanguage: inputLanguage,
      outputLanguage: outputLanguage,
      appLanguageCode: appLanguageCode,
    );

    // Synchronous local templates; this path never contacts a provider.

    return MockAiGenerator.generate(
      topic: request.topic,
      platform: request.platform,
      style: request.style,
      length: request.length,
      selectedNiche: request.selectedNiche,
      inputLanguage: request.inputLanguage,
      outputLanguage: request.outputLanguage,
      appLanguageCode: request.appLanguageCode,
    );
  }

  static Future<GenerationResult> generateAsync({
    required String topic,
    required String platform,
    required String style,
    required String length,
    required String selectedNiche,
    required String inputLanguage,
    required String outputLanguage,
    required String appLanguageCode,
  }) async {
    final request = AiGenerationRequest(
      topic: topic,
      platform: platform,
      style: style,
      length: length,
      selectedNiche: selectedNiche,
      inputLanguage: inputLanguage,
      outputLanguage: outputLanguage,
      appLanguageCode: appLanguageCode,
    );

    if (!useBackendAi) {
      return generate(
        topic: request.topic,
        platform: request.platform,
        style: request.style,
        length: request.length,
        selectedNiche: request.selectedNiche,
        inputLanguage: request.inputLanguage,
        outputLanguage: request.outputLanguage,
        appLanguageCode: request.appLanguageCode,
      );
    }

    final client = HttpClient();
    try {
      final uri = Uri.parse(backendGenerateUrl);
      client.connectionTimeout = const Duration(seconds: 15);

      final httpRequest = await client.postUrl(uri);
      final encodedBody = utf8.encode(jsonEncode(request.toJson()));
      httpRequest.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      httpRequest.contentLength = encodedBody.length;
      httpRequest.add(encodedBody);

      final httpResponse = await httpRequest.close().timeout(
        const Duration(seconds: 120),
      );
      final body = await utf8.decoder.bind(httpResponse).join();

      if (httpResponse.statusCode < 200 || httpResponse.statusCode >= 300) {
        throw Exception('Backend status ${httpResponse.statusCode}');
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Backend response is not an object');
      }

      final ok = decoded['ok'] == true;
      final result = decoded['result'];

      if (!ok || result is! Map<String, dynamic>) {
        throw Exception('Backend response missing result');
      }

      String readString(String key) {
        final value = result[key];
        if (value is String && value.trim().isNotEmpty) {
          return value;
        }
        throw Exception('Backend result missing $key');
      }

      return GenerationResult(
        hook: readString('hook'),
        script: readString('script'),
        caption: readString('caption'),
        hashtags: readString('hashtags'),
        isDemo: decoded['source'] != 'openai',
      );
    } catch (_) {
      throw Exception(
        'Не вдалося отримати відповідь від AI-сервера. Перевірте з’єднання та спробуйте ще раз.',
      );
    } finally {
      client.close(force: true);
    }
  }
}

class MockAiGenerator {
  static GenerationResult generate({
    required String topic,
    required String platform,
    required String style,
    required String length,
    required String selectedNiche,
    required String inputLanguage,
    required String outputLanguage,
    required String appLanguageCode,
  }) {
    final language = _generationLanguage(
      topic: topic,
      inputLanguage: inputLanguage,
      outputLanguage: outputLanguage,
      appLanguageCode: appLanguageCode,
    );

    final cleanTopic = _cleanTopic(topic, language);
    final niche = _resolveNiche(selectedNiche, cleanTopic);
    final seconds = _secondsFromLength(length);
    final tone = _toneLine(style, language);
    final platformTip = _platformTip(platform, language);
    final angle = _angleFor(niche, language);

    return GenerationResult(
      isDemo: true,
      hook: _hookFor(cleanTopic, style, language, niche),
      script: _scriptFor(
        topic: cleanTopic,
        platform: platform,
        style: style,
        length: length,
        seconds: seconds,
        tone: tone,
        platformTip: platformTip,
        language: language,
        niche: niche,
        angle: angle,
      ),
      caption: _captionFor(cleanTopic, platform, style, language, niche),
      hashtags: _hashtagsFor(platform, language, niche),
    );
  }

  static String resolveNicheForDisplay(String selectedNiche, String topic) {
    final value = selectedNiche.trim();
    if (value.isNotEmpty && value != 'Auto') {
      return value;
    }
    return _detectNiche(topic);
  }

  static String _cleanTopic(String topic, String language) {
    final value = topic.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (value.isNotEmpty) return value;

    if (language == 'uk') return 'ідея для короткого відео';
    if (language == 'ru') return 'идея для короткого видео';
    return 'your next short video idea';
  }

  static int _secondsFromLength(String length) {
    if (length.contains('15')) return 15;
    if (length.contains('60')) return 60;
    return 30;
  }

  static String _generationLanguage({
    required String topic,
    required String inputLanguage,
    required String outputLanguage,
    required String appLanguageCode,
  }) {
    if (outputLanguage == 'Ukrainian') return 'uk';
    if (outputLanguage == 'Russian') return 'ru';
    if (outputLanguage == 'English') return 'en';

    if (outputLanguage == 'Same as topic') {
      final detected = _detectTopicLanguage(topic);
      if (detected != null) return detected;

      if (inputLanguage == 'Ukrainian') return 'uk';
      if (inputLanguage == 'Russian') return 'ru';
      if (inputLanguage == 'English') return 'en';
    }

    if (appLanguageCode == 'uk') return 'uk';
    if (appLanguageCode == 'ru') return 'ru';
    return 'en';
  }

  static String? _detectTopicLanguage(String topic) {
    final text = topic.trim();
    if (text.isEmpty) return null;

    final hasCyrillic = RegExp(r'[А-Яа-яІіЇїЄєҐґ]').hasMatch(text);
    if (!hasCyrillic) return 'en';

    final hasUkrainianLetters = RegExp(r'[ІіЇїЄєҐґ]').hasMatch(text);
    final lower = text.toLowerCase();

    final ukrainianHints = [
      'що',
      'для',
      'після',
      'як',
      'їжа',
      'кава',
      'смач',
      'новий',
      'нова',
      'бургер',
      'кавʼяр',
      'кавяр',
      'відео',
      'тема',
      'порада',
      'збережи',
      'підпис',
      'сьогодні',
      'тренування',
      'вдома',
    ];

    if (hasUkrainianLetters || ukrainianHints.any(lower.contains)) {
      return 'uk';
    }

    return 'ru';
  }

  static String _resolveNiche(String selectedNiche, String topic) {
    final value = selectedNiche.trim();
    if (value.isNotEmpty && value != 'Auto') {
      return value;
    }
    return _detectNiche(topic);
  }

  static String _detectNiche(String topic) {
    final lower = topic.toLowerCase();

    bool hasAny(List<String> words) => words.any(lower.contains);

    if (hasAny([
      'lip',
      'lips',
      'filler',
      'fillers',
      'botox',
      'skin',
      'beauty',
      'makeup',
      'cosmetic',
      'face',
      'hair',
      'nail',
      'brows',
      'lashes',
      'губ',
      'ботокс',
      'шкіра',
      'косметолог',
      'обличчя',
      'волос',
      'бров',
      'ресниц',
      'лиц',
      'крас',
      'макияж',
      'кожа',
    ])) {
      return 'Beauty';
    }

    if (hasAny([
      'gym',
      'fitness',
      'workout',
      'sport',
      'training',
      'muscle',
      'weight',
      'fat',
      'body',
      'calories',
      'зал',
      'спорт',
      'трен',
      'мʼяз',
      'мышц',
      'вага',
      'вес',
      'жир',
      'калор',
      'тіло',
      'тело',
      'ног',
      'legs',
    ])) {
      return 'Fitness';
    }

    if (hasAny([
      'business',
      'sales',
      'marketing',
      'brand',
      'client',
      'money',
      'startup',
      'shop',
      'бізнес',
      'бизнес',
      'продаж',
      'маркет',
      'бренд',
      'клієнт',
      'клиент',
      'гроші',
      'деньги',
      'стартап',
      'послуг',
      'услуг',
    ])) {
      return 'Business';
    }

    if (hasAny([
      'food',
      'coffee',
      'restaurant',
      'cafe',
      'recipe',
      'pizza',
      'dessert',
      'drink',
      'burger',
      'їжа',
      'еда',
      'кава',
      'кофе',
      'кавʼяр',
      'кавяр',
      'ресторан',
      'рецепт',
      'десерт',
      'напій',
      'напиток',
      'бургер',
    ])) {
      return 'Food';
    }

    if (hasAny([
      'learn',
      'study',
      'school',
      'course',
      'lesson',
      'student',
      'teacher',
      'education',
      'навч',
      'учеб',
      'школ',
      'курс',
      'урок',
      'студент',
      'освіт',
      'образован',
      'вчитель',
      'учитель',
    ])) {
      return 'Education';
    }

    if (hasAny([
      'life',
      'lifestyle',
      'routine',
      'travel',
      'home',
      'motivation',
      'habits',
      'style',
      'житт',
      'жизн',
      'лайф',
      'рутин',
      'подорож',
      'путешеств',
      'дім',
      'дом',
      'мотивац',
      'звич',
      'привыч',
      'стиль',
    ])) {
      return 'Lifestyle';
    }

    return 'General';
  }

  static String _angleFor(String niche, String language) {
    if (language == 'uk') {
      switch (niche) {
        case 'Beauty':
          return 'покажи помилку, результат і просту пораду, яка викликає довіру';
        case 'Fitness':
          return 'покажи біль, міні-рішення і відчуття прогресу';
        case 'Business':
          return 'покажи проблему клієнта, конкретну вигоду і простий наступний крок';
        case 'Food':
          return 'покажи смак, атмосферу і причину прийти саме сьогодні';
        case 'Education':
          return 'поясни складне просто і дай одну швидку перемогу';
        case 'Lifestyle':
          return 'покажи бажаний стан і маленьку дію, з якої можна почати';
        default:
          return 'покажи проблему, коротке рішення і чіткий заклик до дії';
      }
    }

    if (language == 'ru') {
      switch (niche) {
        case 'Beauty':
          return 'покажи ошибку, результат и простой совет, который вызывает доверие';
        case 'Fitness':
          return 'покажи боль, мини-решение и ощущение прогресса';
        case 'Business':
          return 'покажи проблему клиента, конкретную выгоду и простой следующий шаг';
        case 'Food':
          return 'покажи вкус, атмосферу и причину прийти именно сегодня';
        case 'Education':
          return 'объясни сложное просто и дай одну быструю победу';
        case 'Lifestyle':
          return 'покажи желаемое состояние и маленькое действие, с которого можно начать';
        default:
          return 'покажи проблему, короткое решение и четкий призыв к действию';
      }
    }

    switch (niche) {
      case 'Beauty':
        return 'show the mistake, the result and one trust-building tip';
      case 'Fitness':
        return 'show the pain, a mini-solution and a feeling of progress';
      case 'Business':
        return 'show the customer problem, a concrete benefit and the next step';
      case 'Food':
        return 'show taste, atmosphere and a reason to visit today';
      case 'Education':
        return 'make the complex idea simple and give one quick win';
      case 'Lifestyle':
        return 'show the desired state and one small action to start with';
      default:
        return 'show the problem, a short solution and a clear call to action';
    }
  }

  static String _toneLine(String style, String language) {
    if (language == 'uk') {
      switch (style) {
        case 'Premium':
          return 'елегантно, впевнено, без дешевих обіцянок';
        case 'Bold':
          return 'сміливо, прямо, з фразою, яка ламає шаблон';
        case 'Funny':
          return 'легко, дотепно, живою мовою';
        case 'Expert':
        default:
          return 'експертно, корисно і зрозуміло';
      }
    }

    if (language == 'ru') {
      switch (style) {
        case 'Premium':
          return 'элегантно, уверенно, без дешевых обещаний';
        case 'Bold':
          return 'смело, прямо, с фразой, которая ломает шаблон';
        case 'Funny':
          return 'легко, остроумно, живым языком';
        case 'Expert':
        default:
          return 'экспертно, полезно и понятно';
      }
    }

    switch (style) {
      case 'Premium':
        return 'elegant, confident and high-value without cheap promises';
      case 'Bold':
        return 'bold, direct and pattern-breaking';
      case 'Funny':
        return 'light, witty and conversational';
      case 'Expert':
      default:
        return 'credible, useful and clear';
    }
  }

  static String _platformTip(String platform, String language) {
    if (language == 'uk') {
      switch (platform) {
        case 'TikTok':
          return 'швидкий монтаж, великий текст на екрані, сильні перші 2 секунди';
        case 'Shorts':
          return 'короткі фрази, зрозуміло навіть без звуку, швидкий темп';
        case 'Reels':
        default:
          return 'естетичні кадри, чистий візуальний хук, порада яку хочеться зберегти';
      }
    }

    if (language == 'ru') {
      switch (platform) {
        case 'TikTok':
          return 'быстрый монтаж, крупный текст на экране, сильные первые 2 секунды';
        case 'Shorts':
          return 'короткие фразы, понятно даже без звука, быстрый темп';
        case 'Reels':
        default:
          return 'эстетичные кадры, чистый визуальный хук, совет который хочется сохранить';
      }
    }

    switch (platform) {
      case 'TikTok':
        return 'fast cuts, big on-screen text and a strong first 2 seconds';
      case 'Shorts':
        return 'short lines, clear without sound and quick pacing';
      case 'Reels':
      default:
        return 'aesthetic shots, a clean visual hook and a save-worthy tip';
    }
  }

  static String _hookFor(
    String topic,
    String style,
    String language,
    String niche,
  ) {
    if (language == 'uk') {
      if (style == 'Bold') {
        switch (niche) {
          case 'Fitness':
            return 'Перестань тренувати “$topic” навмання — ось що реально дає прогрес.';
          case 'Beauty':
            return 'Одна помилка в “$topic” може зіпсувати весь результат.';
          case 'Food':
            return 'Це той самий “$topic”, через який люди повертаються ще раз.';
          case 'Business':
            return 'Якщо “$topic” не продає — проблема не в продукті, а в подачі.';
          default:
            return 'Стоп. “$topic” працює не так, як більшість думає.';
        }
      }

      if (style == 'Funny') {
        switch (niche) {
          case 'Fitness':
            return 'Коли хотів “$topic”, а отримав біль у всіх місцях — роби так.';
          case 'Food':
            return '“$topic” виглядає так, ніби дієта сьогодні скасована.';
          case 'Beauty':
            return '“$topic” — це коли хочеш красиво, але без сюрпризів після.';
          default:
            return 'Як пояснити “$topic” так, щоб навіть друг не перемотав.';
        }
      }

      if (style == 'Premium') {
        switch (niche) {
          case 'Beauty':
            return 'Акуратний результат у “$topic” починається не з процедури, а з підходу.';
          case 'Food':
            return '“$topic” — це не просто смак, а маленький ритуал для себе.';
          case 'Business':
            return 'Сильна подача “$topic” робить пропозицію дорожчою в очах клієнта.';
          default:
            return '“$topic” може виглядати дорожче, якщо правильно подати перші секунди.';
        }
      }

      switch (niche) {
        case 'Fitness':
          return 'Як зробити “$topic” вдома правильно і не втрачати прогрес.';
        case 'Beauty':
          return 'Що треба знати про “$topic”, щоб результат виглядав природно.';
        case 'Food':
          return 'Чому “$topic” хочеться спробувати вже після першого кадру.';
        case 'Business':
          return 'Як подати “$topic”, щоб клієнт одразу зрозумів вигоду.';
        case 'Education':
          return 'Пояснюю “$topic” просто, коротко і без зайвої теорії.';
        default:
          return 'Ось як зробити відео про “$topic” зрозумілим і цікавим.';
      }
    }

    if (language == 'ru') {
      if (style == 'Bold') {
        switch (niche) {
          case 'Fitness':
            return 'Хватит тренировать “$topic” наугад — вот что реально дает прогресс.';
          case 'Beauty':
            return 'Одна ошибка в “$topic” может испортить весь результат.';
          case 'Food':
            return 'Это тот самый “$topic”, из-за которого люди возвращаются снова.';
          case 'Business':
            return 'Если “$topic” не продает — проблема не в продукте, а в подаче.';
          default:
            return 'Стоп. “$topic” работает не так, как большинство думает.';
        }
      }

      switch (niche) {
        case 'Fitness':
          return 'Как делать “$topic” дома правильно и не терять прогресс.';
        case 'Beauty':
          return 'Что нужно знать про “$topic”, чтобы результат выглядел естественно.';
        case 'Food':
          return 'Почему “$topic” хочется попробовать уже после первого кадра.';
        case 'Business':
          return 'Как подать “$topic”, чтобы клиент сразу понял выгоду.';
        case 'Education':
          return 'Объясняю “$topic” просто, коротко и без лишней теории.';
        default:
          return 'Вот как сделать видео про “$topic” понятным и интересным.';
      }
    }

    if (style == 'Bold') {
      switch (niche) {
        case 'Fitness':
          return 'Stop training $topic randomly — this is what actually moves progress.';
        case 'Beauty':
          return 'One mistake with $topic can ruin the whole result.';
        case 'Food':
          return 'This is the kind of $topic people come back for.';
        case 'Business':
          return 'If $topic does not sell, the problem may be the angle — not the offer.';
        default:
          return 'Stop scrolling. $topic works differently than most people think.';
      }
    }

    switch (niche) {
      case 'Fitness':
        return 'How to do $topic at home without wasting your effort.';
      case 'Beauty':
        return 'What to know about $topic before expecting a natural-looking result.';
      case 'Food':
        return 'Why $topic becomes desirable from the very first shot.';
      case 'Business':
        return 'How to present $topic so the customer understands the value fast.';
      case 'Education':
        return '$topic explained clearly without unnecessary theory.';
      default:
        return 'Here is how to make $topic clear, useful and worth watching.';
    }
  }

  static String _scriptFor({
    required String topic,
    required String platform,
    required String style,
    required String length,
    required int seconds,
    required String tone,
    required String platformTip,
    required String language,
    required String niche,
    required String angle,
  }) {
    if (language == 'uk') {
      final proof = niche == 'Fitness'
          ? 'покажи техніку, помилку і правильний варіант'
          : niche == 'Beauty'
          ? 'покажи до/після, процес або деталь безпеки'
          : niche == 'Food'
          ? 'покажи текстуру, крупний план і реакцію'
          : niche == 'Business'
          ? 'покажи проблему клієнта, рішення і вигоду'
          : 'покажи приклад, результат або просте порівняння';

      if (seconds <= 15) {
        return '0–1с: Кадр-хук. Найсильніший момент по темі “$topic”.\n'
            'Текст на екрані: “Не роби це навмання”.\n\n'
            '1–4с: Назви біль або бажання глядача однією фразою.\n\n'
            '4–10с: Дай 1 конкретну дію: $angle.\n'
            'Візуально: $proof.\n\n'
            '10–15с: CTA: “Збережи і повтори сьогодні.”\n\n'
            'Подача: $tone.\n'
            'Платформа: $platformTip.';
      }

      if (seconds >= 60) {
        return '0–3с: Сильний хук по темі “$topic”. Почни з контрасту: як роблять зазвичай vs як треба.\n\n'
            '3–8с: Покажи проблему. Глядач має впізнати себе або свою помилку.\n\n'
            '8–18с: Крок 1. Дай найпростіше рішення і покажи його в кадрі.\n\n'
            '18–30с: Крок 2. Додай деталь, яка робить результат кращим: $angle.\n\n'
            '30–42с: Крок 3. Покажи доказ: $proof.\n\n'
            '42–52с: Підсумок. Одна коротка фраза: “Ось чому це працює”.\n\n'
            '52–60с: CTA: “Напиши «приклад», якщо хочеш сценарій під свою тему.”\n\n'
            'Подача: $tone.\n'
            'Платформа: $platformTip.';
      }

      return '0–2с: Почни з кадру, який одразу пояснює “$topic”.\n'
          'Текст на екрані: “Ось що більшість пропускає”.\n\n'
          '2–6с: Назви головну помилку або бажання глядача.\n\n'
          '6–14с: Дай 2 конкретні дії. Перша — проста, друга — підсилює результат.\n'
          'Основа: $angle.\n\n'
          '14–22с: Покажи доказ у кадрі: $proof.\n\n'
          '22–27с: Поясни вигоду: чому глядачу варто це повторити.\n\n'
          '27–30с: CTA: “Збережи, щоб використати в наступному відео.”\n\n'
          'Подача: $tone.\n'
          'Платформа: $platformTip.';
    }

    if (language == 'ru') {
      final proof = niche == 'Fitness'
          ? 'покажи технику, ошибку и правильный вариант'
          : niche == 'Beauty'
          ? 'покажи до/после, процесс или деталь безопасности'
          : niche == 'Food'
          ? 'покажи текстуру, крупный план и реакцию'
          : niche == 'Business'
          ? 'покажи проблему клиента, решение и выгоду'
          : 'покажи пример, результат или простое сравнение';

      if (seconds <= 15) {
        return '0–1с: Кадр-хук. Самый сильный момент по теме “$topic”.\n'
            'Текст на экране: “Не делай это наугад”.\n\n'
            '1–4с: Назови боль или желание зрителя одной фразой.\n\n'
            '4–10с: Дай 1 конкретное действие: $angle.\n'
            'Визуально: $proof.\n\n'
            '10–15с: CTA: “Сохрани и повтори сегодня.”\n\n'
            'Подача: $tone.\n'
            'Платформа: $platformTip.';
      }

      if (seconds >= 60) {
        return '0–3с: Сильный хук по теме “$topic”. Начни с контраста: как делают обычно vs как нужно.\n\n'
            '3–8с: Покажи проблему. Зритель должен узнать себя или свою ошибку.\n\n'
            '8–18с: Шаг 1. Дай самое простое решение и покажи его в кадре.\n\n'
            '18–30с: Шаг 2. Добавь деталь, которая усиливает результат: $angle.\n\n'
            '30–42с: Шаг 3. Покажи доказательство: $proof.\n\n'
            '42–52с: Итог. Одна короткая фраза: “Вот почему это работает”.\n\n'
            '52–60с: CTA: “Напиши «пример», если хочешь сценарий под свою тему.”\n\n'
            'Подача: $tone.\n'
            'Платформа: $platformTip.';
      }

      return '0–2с: Начни с кадра, который сразу объясняет “$topic”.\n'
          'Текст на экране: “Вот что большинство пропускает”.\n\n'
          '2–6с: Назови главную ошибку или желание зрителя.\n\n'
          '6–14с: Дай 2 конкретных действия. Первое — простое, второе — усиливает результат.\n'
          'Основа: $angle.\n\n'
          '14–22с: Покажи доказательство в кадре: $proof.\n\n'
          '22–27с: Объясни выгоду: почему зрителю стоит это повторить.\n\n'
          '27–30с: CTA: “Сохрани, чтобы использовать в следующем видео.”\n\n'
          'Подача: $tone.\n'
          'Платформа: $platformTip.';
    }

    final proof = niche == 'Fitness'
        ? 'show the technique, the mistake and the correct version'
        : niche == 'Beauty'
        ? 'show before/after, process or one safety detail'
        : niche == 'Food'
        ? 'show texture, close-up and reaction'
        : niche == 'Business'
        ? 'show the customer problem, solution and benefit'
        : 'show an example, result or simple comparison';

    if (seconds <= 15) {
      return '0–1s: Hook shot. The strongest visual around “$topic”.\n'
          'On-screen text: “Do not do this randomly.”\n\n'
          '1–4s: Name one pain point or desire the viewer already has.\n\n'
          '4–10s: Give one concrete action: $angle.\n'
          'Visual: $proof.\n\n'
          '10–15s: CTA: “Save this and try it today.”\n\n'
          'Tone: $tone.\n'
          'Platform note: $platformTip.';
    }

    if (seconds >= 60) {
      return '0–3s: Strong hook about “$topic”. Start with contrast: how people usually do it vs what works better.\n\n'
          '3–8s: Show the problem. The viewer should recognize themselves or their mistake.\n\n'
          '8–18s: Step 1. Give the simplest fix and show it on screen.\n\n'
          '18–30s: Step 2. Add the detail that improves the result: $angle.\n\n'
          '30–42s: Step 3. Add proof: $proof.\n\n'
          '42–52s: Recap the key lesson in one clean line.\n\n'
          '52–60s: CTA: “Comment ‘example’ if you want a script for your topic.”\n\n'
          'Tone: $tone.\n'
          'Platform note: $platformTip.';
    }

    return '0–2s: Start with a shot that instantly explains “$topic”.\n'
        'On-screen text: “Here is what most people miss.”\n\n'
        '2–6s: Name the main mistake or desire.\n\n'
        '6–14s: Give 2 concrete actions. First: simple. Second: makes the result stronger.\n'
        'Base angle: $angle.\n\n'
        '14–22s: Show proof on screen: $proof.\n\n'
        '22–27s: Explain the benefit: why the viewer should repeat this.\n\n'
        '27–30s: CTA: “Save this for your next video.”\n\n'
        'Tone: $tone.\n'
        'Platform note: $platformTip.';
  }

  static String _captionFor(
    String topic,
    String platform,
    String style,
    String language,
    String niche,
  ) {
    if (language == 'uk') {
      final cta = platform == 'TikTok'
          ? 'Напиши “хочу”, якщо зробити ще 3 ідеї.'
          : platform == 'Shorts'
          ? 'Збережи, щоб швидко повторити структуру.'
          : 'Збережи в ідеї для наступного Reels.';

      switch (niche) {
        case 'Fitness':
          return '“$topic” не має бути складним. Покажи помилку, правильний варіант і маленький прогрес — такий контент хочеться зберегти. $cta';
        case 'Beauty':
          return 'У темі “$topic” важливо показати не тільки красу, а й довіру: процес, деталь, результат. $cta';
        case 'Food':
          return '“$topic” продається через апетитний кадр, атмосферу і причину прийти саме сьогодні. $cta';
        case 'Business':
          return 'Контент про “$topic” має одразу відповідати на питання клієнта: що я отримаю і чому саме зараз. $cta';
        case 'Education':
          return 'Поясни “$topic” просто: одна проблема, один приклад, один висновок. $cta';
        default:
          return 'Готова структура для “$topic”: сильний хук, коротка користь, доказ і CTA. $cta';
      }
    }

    if (language == 'ru') {
      final cta = platform == 'TikTok'
          ? 'Напиши “хочу”, если сделать еще 3 идеи.'
          : platform == 'Shorts'
          ? 'Сохрани, чтобы быстро повторить структуру.'
          : 'Сохрани в идеи для следующего Reels.';

      switch (niche) {
        case 'Fitness':
          return '“$topic” не должен быть сложным. Покажи ошибку, правильный вариант и маленький прогресс — такой контент хочется сохранить. $cta';
        case 'Beauty':
          return 'В теме “$topic” важно показать не только красоту, но и доверие: процесс, деталь, результат. $cta';
        case 'Food':
          return '“$topic” продается через аппетитный кадр, атмосферу и причину прийти именно сегодня. $cta';
        case 'Business':
          return 'Контент про “$topic” должен сразу отвечать на вопрос клиента: что я получу и почему сейчас. $cta';
        case 'Education':
          return 'Объясни “$topic” просто: одна проблема, один пример, один вывод. $cta';
        default:
          return 'Готовая структура для “$topic”: сильный хук, короткая польза, доказательство и CTA. $cta';
      }
    }

    final cta = platform == 'TikTok'
        ? 'Comment “want” if you want 3 more ideas.'
        : platform == 'Shorts'
        ? 'Save this so you can reuse the structure fast.'
        : 'Save this for your next Reels idea.';

    switch (niche) {
      case 'Fitness':
        return '$topic does not need to feel complicated. Show the mistake, the correct version and a small progress moment. $cta';
      case 'Beauty':
        return 'For $topic, show more than beauty: show trust, process, detail and result. $cta';
      case 'Food':
        return '$topic sells through appetite, atmosphere and a reason to visit today. $cta';
      case 'Business':
        return '$topic content should answer the customer fast: what do I get and why now? $cta';
      case 'Education':
        return 'Explain $topic simply: one problem, one example, one takeaway. $cta';
      default:
        return 'A ready structure for $topic: strong hook, quick value, proof and CTA. $cta';
    }
  }

  static String _hashtagsFor(String platform, String language, String niche) {
    final platformTag = platform == 'TikTok'
        ? '#TikTok'
        : platform == 'Shorts'
        ? '#YouTubeShorts'
        : '#Reels';

    if (language == 'uk') {
      switch (niche) {
        case 'Beauty':
          return '$platformTag #краса #косметолог #догляд #губи #естетика #бьютіконтент #експертність #відеоідея';
        case 'Fitness':
          return '$platformTag #фітнес #тренування #спорт #вдома #прогрес #здороветiло #мотивація #контент';
        case 'Business':
          return '$platformTag #бізнес #маркетинг #продажі #клієнти #особистийбренд #реклама #контентплан #просування';
        case 'Food':
          return '$platformTag #їжа #кава #кавярня #десерт #смак #заклад #foodcontent #ідеядлявідео';
        case 'Education':
          return '$platformTag #навчання #освіта #поради #курс #знання #пояснююпросто #контент';
        case 'Lifestyle':
          return '$platformTag #лайфстайл #рутина #звички #мотивація #саморозвиток #життя #контент';
        default:
          return '$platformTag #контент #ідеядлявідео #reelsукраїна #shorts #просування #контентплан';
      }
    }

    if (language == 'ru') {
      switch (niche) {
        case 'Beauty':
          return '$platformTag #красота #косметолог #уход #губы #эстетика #бьютиконтент #экспертность #идеядлявидео';
        case 'Fitness':
          return '$platformTag #фитнес #тренировка #спорт #дома #прогресс #здоровоетело #мотивация #контент';
        case 'Business':
          return '$platformTag #бизнес #маркетинг #продажи #клиенты #личныйбренд #реклама #контентплан #продвижение';
        case 'Food':
          return '$platformTag #еда #кофе #кофейня #десерт #вкус #заведение #foodcontent #идеядлявидео';
        case 'Education':
          return '$platformTag #обучение #образование #советы #курс #знания #объясняюпросто #контент';
        case 'Lifestyle':
          return '$platformTag #лайфстайл #рутина #привычки #мотивация #саморазвитие #жизнь #контент';
        default:
          return '$platformTag #контент #идеядлявидео #reels #shorts #продвижение #контентплан';
      }
    }

    switch (niche) {
      case 'Beauty':
        return '$platformTag #beauty #skincare #cosmetology #aesthetics #beautycontent #contentideas #expertcontent';
      case 'Fitness':
        return '$platformTag #fitness #workout #homeworkout #trainingtips #progress #gymmotivation #contentideas';
      case 'Business':
        return '$platformTag #business #marketing #sales #personalbrand #contentstrategy #clientattraction #contentideas';
      case 'Food':
        return '$platformTag #food #coffee #cafe #dessert #foodcontent #restaurantmarketing #contentideas';
      case 'Education':
        return '$platformTag #education #learning #studytips #coursecreator #teachonline #contentideas';
      case 'Lifestyle':
        return '$platformTag #lifestyle #routine #habits #motivation #selfdevelopment #contentideas';
      default:
        return '$platformTag #contentideas #shortformvideo #reelsideas #shorts #contentstrategy';
    }
  }
}
