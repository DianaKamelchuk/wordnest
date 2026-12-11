class WordCard {
  final String word;
  final String transcription;
  final String translation;
  final String example;
  final String emoji;
  bool known;

  WordCard({
    required this.word,
    required this.translation,
    this.transcription = '',
    this.example = '',
    this.emoji = '📝',
    this.known = false,
  });

  Map<String, dynamic> toJson() => {
    'word': word,
    'transcription': transcription,
    'translation': translation,
    'example': example,
    'emoji': emoji,
    'known': known,
  };

  factory WordCard.fromJson(Map<String, dynamic> j) => WordCard(
    word: j['word'] as String,
    translation: j['translation'] as String,
    transcription: (j['transcription'] ?? '') as String,
    example: (j['example'] ?? '') as String,
    emoji: (j['emoji'] ?? '📝') as String,
    known: (j['known'] ?? false) as bool,
  );
}