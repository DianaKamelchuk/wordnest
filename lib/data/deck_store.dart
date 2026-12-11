import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/deck.dart';
import 'sample_data.dart';

class DeckStore {
  static String _key(String user) => 'decks_v3_$user';

  static Future<List<Deck>> load(String user) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(user));
    if (raw == null) return _defaults();

    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Deck.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> save(String user, List<Deck> decks) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(decks.map((d) => d.toJson()).toList());
    await prefs.setString(_key(user), raw);
  }

  static List<Deck> _defaults() {
    const emojis = {'Подорожі': '✈️', 'Їжа': '🍓', 'Робота': '💼'};
    return sampleCards.entries
        .map(
          (e) => Deck(
        name: e.key,
        emoji: emojis[e.key] ?? '📚',
        cards: List.of(e.value),
      ),
    )
        .toList();
  }
}