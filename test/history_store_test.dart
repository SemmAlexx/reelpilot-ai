import 'package:flutter_test/flutter_test.dart';
import 'package:reelpilot_ai/screens/result_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('saved history preserves the niche and generation settings', () async {
    SharedPreferences.setMockInitialValues({});
    await HistoryStore.clear();
    final item = GenerationHistoryItem(
      topic: 'coffee shop promo', platform: 'Reels', style: 'Expert',
      length: '30 sec', niche: 'Food', inputLanguage: 'English',
      outputLanguage: 'English', createdAt: DateTime.utc(2026, 1, 1),
    );
    await HistoryStore.add(item);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('generation_history_items_v1'), contains('"niche":"Food"'));
    final restored = GenerationHistoryItem.fromJson(item.toJson());
    expect(restored.niche, 'Food');
    expect(restored.createdAt, item.createdAt);
    await HistoryStore.remove(item);
    expect(HistoryStore.items.value, isEmpty);
  });
}
