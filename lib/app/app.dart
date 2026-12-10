import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/create_page.dart';
import '../screens/history_page.dart';
import '../screens/home_page.dart';
import '../screens/profile_page.dart';
import 'app_colors.dart';
import '../services/ai_generator_service.dart';

class ReelPilotApp extends StatelessWidget {
  const ReelPilotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLanguageStore.selected,
      builder: (context, language, child) {
        return MaterialApp(
          title: 'ReelPilot AI',
          debugShowCheckedModeBanner: false,
          builder: (context, child) => Column(
            children: [
              if (!AiGeneratorService.useBackendAi)
                Material(
                  color: const Color(0xFF21182F),
                  child: SafeArea(
                    bottom: false,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: const Text(
                        'Portfolio demo · local templates, no AI calls',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          ),
          scrollBehavior: const AppScrollBehavior(),
          theme: ThemeData(
            fontFamily: 'ReelPilotSans',
            brightness: Brightness.dark,
            scaffoldBackgroundColor: AppColors.bg,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.purple,
              brightness: Brightness.dark,
            ),
          ),
          home: const AppShell(),
        );
      },
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int currentIndex = 0;

  final pages = const [HomePage(), CreatePage(), HistoryPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0B0F18),
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          height: 72,
          backgroundColor: Colors.transparent,
          indicatorColor: AppColors.purple.withValues(alpha: 0.20),
          selectedIndex: currentIndex,
          onDestinationSelected: (value) =>
              setState(() => currentIndex = value),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: t.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.add_circle_outline),
              selectedIcon: const Icon(Icons.add_circle),
              label: t.create,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_rounded),
              label: t.history,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: t.profile,
            ),
          ],
        ),
      ),
    );
  }
}

class AppLanguageStore {
  static const _storageKey = 'app_language_v1';
  static final ValueNotifier<String> selected = ValueNotifier<String>('System');

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    selected.value = prefs.getString(_storageKey) ?? 'System';
  }

  static Future<void> setLanguage(String language) async {
    selected.value = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, language);
  }

  static String deviceLanguageCode() {
    return WidgetsBinding.instance.platformDispatcher.locale.languageCode
        .toLowerCase();
  }

  static String resolvedLanguageCode() {
    final value = selected.value;

    if (value == 'English') return 'en';
    if (value == 'Українська') return 'uk';
    if (value == 'Русский') return 'ru';

    final deviceCode = deviceLanguageCode();
    if (deviceCode == 'uk') return 'uk';
    if (deviceCode == 'ru') return 'ru';
    return 'en';
  }
}

class AppText {
  final String code;

  const AppText(this.code);

  static AppText of(BuildContext context) {
    return AppText(AppLanguageStore.resolvedLanguageCode());
  }

  bool get _uk => code == 'uk';
  bool get _ru => code == 'ru';

  String get home => _uk
      ? 'Головна'
      : _ru
      ? 'Главная'
      : 'Home';
  String get create => _uk
      ? 'Створити'
      : _ru
      ? 'Создать'
      : 'Create';
  String get history => _uk
      ? 'Історія'
      : _ru
      ? 'История'
      : 'History';
  String get profile => _uk
      ? 'Профіль'
      : _ru
      ? 'Профиль'
      : 'Profile';

  String get heroTitle => _uk
      ? 'Створюй відео,\nякі зупиняють скрол'
      : _ru
      ? 'Создавай видео,\nкоторые стопят скролл'
      : 'Create scroll-stopping\nshort videos with AI';

  String get heroSubtitle => _uk
      ? 'Генеруй вірусні хуки, сценарії, описи, хештеги та ідеї для відео за секунди.'
      : _ru
      ? 'Генерируй вирусные хуки, сценарии, описания, хештеги и идеи для видео за секунды.'
      : 'Generate viral hooks, scripts, captions, hashtags and video ideas in seconds.';

  String get newGeneration => _uk
      ? 'Нова генерація'
      : _ru
      ? 'Новая генерация'
      : 'New Generation';
  String get popularNiches => _uk
      ? 'Популярні ніші'
      : _ru
      ? 'Популярные ниши'
      : 'Popular niches';
  String get recentExample => _uk
      ? 'Останній приклад'
      : _ru
      ? 'Последний пример'
      : 'Recent example';

  String get beauty => _uk
      ? 'Краса'
      : _ru
      ? 'Красота'
      : 'Beauty';
  String get fitness => _uk
      ? 'Фітнес'
      : _ru
      ? 'Фитнес'
      : 'Fitness';
  String get business => _uk
      ? 'Бізнес'
      : _ru
      ? 'Бизнес'
      : 'Business';
  String get food => _uk
      ? 'Їжа'
      : _ru
      ? 'Еда'
      : 'Food';
  String get education => _uk
      ? 'Освіта'
      : _ru
      ? 'Образование'
      : 'Education';
  String get lifestyle => _uk
      ? 'Лайфстайл'
      : _ru
      ? 'Лайфстайл'
      : 'Lifestyle';

  String get lipExampleTitle => _uk
      ? '3 помилки після збільшення губ'
      : _ru
      ? '3 ошибки после увеличения губ'
      : '3 mistakes after lip fillers';
  String get lipExampleMeta => _uk
      ? 'Краса • Reels • 30 сек'
      : _ru
      ? 'Красота • Reels • 30 сек'
      : 'Beauty • Reels • 30 sec';

  String get whatVideoAbout => _uk
      ? 'Про що твоє відео?'
      : _ru
      ? 'О чем твое видео?'
      : 'What is your video about?';
  String get topicHint => _uk
      ? 'Приклад: догляд після губ, мотивація для залу, реклама кавʼярні...'
      : _ru
      ? 'Пример: уход после губ, мотивация для зала, реклама кофейни...'
      : 'Example: lip fillers, gym motivation, coffee shop promo...';

  String get platform => _uk
      ? 'Платформа'
      : _ru
      ? 'Платформа'
      : 'Platform';
  String get style => _uk
      ? 'Стиль'
      : _ru
      ? 'Стиль'
      : 'Style';
  String get length => _uk
      ? 'Тривалість'
      : _ru
      ? 'Длительность'
      : 'Length';
  String get languages => _uk
      ? 'Мови'
      : _ru
      ? 'Языки'
      : 'Languages';
  String get topicLanguage => _uk
      ? 'Мова теми'
      : _ru
      ? 'Язык темы'
      : 'Topic language';
  String get outputLanguage => _uk
      ? 'Мова результату'
      : _ru
      ? 'Язык результата'
      : 'Output language';

  String get detected => _uk
      ? 'Визначено'
      : _ru
      ? 'Определено'
      : 'Detected';
  String get input => _uk
      ? 'Ввід'
      : _ru
      ? 'Ввод'
      : 'Input';
  String get output => _uk
      ? 'Результат'
      : _ru
      ? 'Результат'
      : 'Output';

  String get generateScript => _uk
      ? 'Згенерувати сценарій'
      : _ru
      ? 'Сгенерировать сценарий'
      : 'Generate Script';
  String get topicNeedsMoreDetail => _uk
      ? 'Темі потрібно більше деталей'
      : _ru
      ? 'Теме нужно больше деталей'
      : 'Topic needs more detail';

  String get enterClearTopic => _uk
      ? 'Спочатку введи зрозумілу тему відео'
      : _ru
      ? 'Сначала введи понятную тему видео'
      : 'Enter a clear video topic first';
  String get removeRandomLetters => _uk
      ? 'Прибери випадкові літери. Приклад: догляд після збільшення губ'
      : _ru
      ? 'Убери случайные буквы. Пример: уход после увеличения губ'
      : 'Remove random letters. Example: beautiful lips care tips';

  String get addClearerTopic => _uk
      ? 'Додай зрозумілішу тему, наприклад: реклама кавʼярні'
      : _ru
      ? 'Добавь более понятную тему, например: реклама кофейни'
      : 'Add a clearer topic, for example: coffee shop promo';

  String get duplicateGeneration => _uk
      ? 'Така генерація вже є в історії'
      : _ru
      ? 'Такая генерация уже есть в истории'
      : 'This generation already exists in History';

  String get generationResult => _uk
      ? 'Результат генерації'
      : _ru
      ? 'Результат генерации'
      : 'Generation Result';
  String get hook => _uk
      ? 'Хук'
      : _ru
      ? 'Хук'
      : 'Hook';
  String get script => _uk
      ? 'Сценарій'
      : _ru
      ? 'Сценарий'
      : 'Script';
  String get caption => _uk
      ? 'Опис'
      : _ru
      ? 'Описание'
      : 'Caption';
  String get hashtags => _uk
      ? 'Хештеги'
      : _ru
      ? 'Хештеги'
      : 'Hashtags';
  String get viralHook => _uk
      ? 'ВІРУСНИЙ ХУК'
      : _ru
      ? 'ВИРУСНЫЙ ХУК'
      : 'VIRAL HOOK';

  String get copiedToClipboard => _uk
      ? 'Скопійовано'
      : _ru
      ? 'Скопировано'
      : 'Copied to clipboard';
  String get copy => _uk
      ? 'Скопіювати'
      : _ru
      ? 'Скопировать'
      : 'Copy';

  String get historySubtitle => _uk
      ? 'Тут будуть твої згенеровані хуки, сценарії та описи.'
      : _ru
      ? 'Здесь будут твои сгенерированные хуки, сценарии и описания.'
      : 'Your generated hooks, scripts and captions will appear here.';

  String get clear => _uk
      ? 'Очистити'
      : _ru
      ? 'Очистить'
      : 'Clear';
  String get deleteGeneration => _uk
      ? 'Видалити генерацію'
      : _ru
      ? 'Удалить генерацию'
      : 'Delete generation';

  String get createAccount => _uk
      ? 'Створи акаунт'
      : _ru
      ? 'Создай аккаунт'
      : 'Create your account';
  String get profileSubtitle => _uk
      ? 'Зберігай генерації, синхронізуй історію та відкривай Pro-функції.'
      : _ru
      ? 'Сохраняй генерации, синхронизируй историю и открывай Pro-функции.'
      : 'Save generations, sync history and unlock Pro features.';

  String get continueGoogle => _uk
      ? 'Продовжити з Google'
      : _ru
      ? 'Продолжить с Google'
      : 'Continue with Google';
  String get continueApple => _uk
      ? 'Продовжити з Apple'
      : _ru
      ? 'Продолжить с Apple'
      : 'Continue with Apple';
  String get signUpEmail => _uk
      ? 'Зареєструватися через Email'
      : _ru
      ? 'Зарегистрироваться через Email'
      : 'Sign up with Email';

  String get proText => _uk
      ? 'Pro відкриє безлімітні генерації, повну історію та преміальні шаблони.'
      : _ru
      ? 'Pro откроет безлимитные генерации, полную историю и премиальные шаблоны.'
      : 'Pro will unlock unlimited generations, full history and premium templates.';

  String get appLanguage => _uk
      ? 'Мова застосунку'
      : _ru
      ? 'Язык приложения'
      : 'App language';
  String get system => _uk
      ? 'Системна'
      : _ru
      ? 'Системная'
      : 'System';

  String platformLabel(String value) {
    return value;
  }

  String styleLabel(String value) {
    if (_uk) {
      switch (value) {
        case 'Expert':
          return 'Експертно';
        case 'Premium':
          return 'Преміум';
        case 'Bold':
          return 'Сміливо';
        case 'Funny':
          return 'З гумором';
      }
    }

    if (_ru) {
      switch (value) {
        case 'Expert':
          return 'Экспертно';
        case 'Premium':
          return 'Премиум';
        case 'Bold':
          return 'Смело';
        case 'Funny':
          return 'С юмором';
      }
    }

    return value;
  }

  String lengthLabel(String value) {
    if (value == '15 sec') return code == 'en' ? '15 sec' : '15 сек';
    if (value == '30 sec') return code == 'en' ? '30 sec' : '30 сек';
    if (value == '60 sec') return code == 'en' ? '60 sec' : '60 сек';
    return value;
  }

  String languageLabel(String value) {
    if (_uk) {
      switch (value) {
        case 'Auto':
          return 'Авто';
        case 'Same as topic':
          return 'Як тема';
        case 'Ukrainian':
          return 'Українська';
        case 'Russian':
          return 'Російська';
        case 'English':
          return 'Англійська';
        case 'Spanish':
          return 'Іспанська';
        case 'Portuguese':
          return 'Португальська';
        case 'German':
          return 'Німецька';
        case 'French':
          return 'Французька';
        case 'Italian':
          return 'Італійська';
        case 'Polish':
          return 'Польська';
        case 'Turkish':
          return 'Турецька';
        case 'Arabic':
          return 'Арабська';
        case 'Hindi':
          return 'Гінді';
        case 'Indonesian':
          return 'Індонезійська';
        case 'Japanese':
          return 'Японська';
        case 'Korean':
          return 'Корейська';
      }
    }

    if (_ru) {
      switch (value) {
        case 'Auto':
          return 'Авто';
        case 'Same as topic':
          return 'Как тема';
        case 'Ukrainian':
          return 'Украинский';
        case 'Russian':
          return 'Русский';
        case 'English':
          return 'Английский';
        case 'Spanish':
          return 'Испанский';
        case 'Portuguese':
          return 'Португальский';
        case 'German':
          return 'Немецкий';
        case 'French':
          return 'Французский';
        case 'Italian':
          return 'Итальянский';
        case 'Polish':
          return 'Польский';
        case 'Turkish':
          return 'Турецкий';
        case 'Arabic':
          return 'Арабский';
        case 'Hindi':
          return 'Хинди';
        case 'Indonesian':
          return 'Индонезийский';
        case 'Japanese':
          return 'Японский';
        case 'Korean':
          return 'Корейский';
      }
    }

    return value;
  }

  String nicheLabel(String value) {
    switch (value) {
      case 'Beauty':
        return beauty;
      case 'Fitness':
        return fitness;
      case 'Business':
        return business;
      case 'Food':
        return food;
      case 'Education':
        return education;
      case 'Lifestyle':
        return lifestyle;
      case 'Auto':
        return code == 'en' ? 'Auto' : 'Авто';
      default:
        return value;
    }
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
