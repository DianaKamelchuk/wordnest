import 'word_card.dart';

class Deck {
  final String name;
  final String emoji;
  final List<WordCard> cards;

  Deck({
    required this.name,
    required this.emoji,
    List<WordCard>? cards,
  }) : cards = cards ?? [];

  int get wordsCount => cards.length;
  int get knownCount => cards.where((c) => c.known).length;
  double get progress => cards.isEmpty ? 0 : knownCount / cards.length;

  Map<String, dynamic> toJson() => {
    'name': name,
    'emoji': emoji,
    'cards': cards.map((c) => c.toJson()).toList(),
  };

  factory Deck.fromJson(Map<String, dynamic> j) => Deck(
    name: j['name'] as String,
    emoji: j['emoji'] as String,
    cards: ((j['cards'] ?? []) as List)
        .map((c) => WordCard.fromJson(c as Map<String, dynamic>))
        .toList(),
  );
}