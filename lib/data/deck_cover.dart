import 'package:flutter/material.dart';

class DeckCover {
  final String key;
  final String emoji;
  final List<Color> colors;
  final List<String> keywords;

  const DeckCover(this.key, this.emoji, this.colors, this.keywords);

  String get photoPath => 'assets/images/$key.png';
}

class CoverResolver {
  static const _themes = <DeckCover>[
    DeckCover(
      'travel',
      '✈️',
      [Color(0xFF8EC5E8), Color(0xFF4F8FC0)],
      ['подорож', 'travel', 'trip', 'мандр', 'відпустк', 'аеропорт', 'vacation'],
    ),
    DeckCover(
      'food',
      '🍓',
      [Color(0xFFF4A6A6), Color(0xFFE46F6F)],
      ['їж', 'food', 'кухн', 'cooking', 'рецепт', 'страв', 'ресторан', 'фрукт', 'овоч', 'fruit'],
    ),
    DeckCover(
      'work',
      '💼',
      [Color(0xFFC9A27E), Color(0xFF8D6240)],
      ['робот', 'work', 'office', 'офіс', 'бізнес', 'business', 'career'],
    ),
    DeckCover(
      'animals',
      '🐾',
      [Color(0xFFF2C879), Color(0xFFD99A3D)],
      ['тварин', 'animal', 'pets', 'pet ', 'кішк', 'собак', 'dog ', 'dogs', 'птах', 'bird', 'зоо', 'zoo'],
    ),
    DeckCover(
      'sport',
      '⚽',
      [Color(0xFF9BD8A3), Color(0xFF4FA866)],
      ['спорт', 'sport', 'фітнес', 'fitness', 'gym', 'футбол', 'тренуван'],
    ),
    DeckCover(
      'music',
      '🎵',
      [Color(0xFFC3A6F0), Color(0xFF8460CF)],
      ['музик', 'music', 'пісн', 'song', 'гітар', 'співа'],
    ),
    DeckCover(
      'home',
      '🏠',
      [Color(0xFFF0B98F), Color(0xFFD98A56)],
      ['дім', 'home', 'house', 'кімнат', 'меблі', 'квартир', 'family', 'родин'],
    ),
    DeckCover(
      'school',
      '🎓',
      [Color(0xFF9DB4F0), Color(0xFF5F7ED6)],
      ['школ', 'school', 'навчан', 'study', 'універ', 'college', 'урок', 'студент', 'екзамен'],
    ),
    DeckCover(
      'tech',
      '💻',
      [Color(0xFF9AD7D4), Color(0xFF4FA3A0)],
      ['технолог', 'tech', 'комп', 'computer', 'програм', 'coding', 'інтернет', 'телефон', 'гаджет', 'gadget'],
    ),
    DeckCover(
      'nature',
      '🌿',
      [Color(0xFFA8DDA0), Color(0xFF5DA55A)],
      ['природ', 'nature', 'ліс', 'forest', 'гори', 'mountain', 'квіт', 'flower', 'рослин', 'plant', 'море', 'sea '],
    ),
    DeckCover(
      'health',
      '💊',
      [Color(0xFFF3A9C0), Color(0xFFD9688A)],
      ['здоров', 'health', 'лікар', 'doctor', 'медиц', 'medic', 'тіло', 'body'],
    ),
    DeckCover(
      'clothes',
      '👗',
      [Color(0xFFF0A6D8), Color(0xFFC76AAE)],
      ['одяг', 'clothes', 'fashion', 'мода', 'взутт', 'shoes'],
    ),
    DeckCover(
      'city',
      '🏙️',
      [Color(0xFFB6BFD1), Color(0xFF7B88A6)],
      ['місто', 'міст ', 'city', 'транспорт', 'transport', 'вулиц', 'street', 'магазин', 'shop'],
    ),
    DeckCover(
      'weather',
      '⛅',
      [Color(0xFFA9D2F0), Color(0xFF6BA6D6)],
      ['погод', 'weather', 'сезон', 'season', 'дощ', 'сніг'],
    ),
    DeckCover(
      'movies',
      '🎬',
      [Color(0xFFB0A0C8), Color(0xFF6C5A8F)],
      ['кіно', 'film', 'movie', 'серіал', 'series', 'театр'],
    ),
  ];

  static const _palettes = <List<Color>>[
    [Color(0xFFB7D49A), Color(0xFF7FA95F)],
    [Color(0xFFF2C879), Color(0xFFD99A3D)],
    [Color(0xFF9DB4F0), Color(0xFF5F7ED6)],
    [Color(0xFFF0A6D8), Color(0xFFC76AAE)],
    [Color(0xFF9AD7D4), Color(0xFF4FA3A0)],
    [Color(0xFFC3A6F0), Color(0xFF8460CF)],
  ];

  static DeckCover forName(String name) {
    final n = '${name.toLowerCase().trim()} ';
    for (final t in _themes) {
      for (final k in t.keywords) {
        if (n.contains(k)) return t;
      }
    }
    final i = name.codeUnits.fold<int>(0, (a, b) => a + b) % _palettes.length;
    return DeckCover('default', '📚', _palettes[i], const []);
  }
}