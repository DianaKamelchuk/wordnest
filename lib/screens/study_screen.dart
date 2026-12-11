import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import '../data/deck_controller.dart';
import '../data/speech_service.dart';
import '../models/deck.dart';
import '../models/word_card.dart';
import '../theme/app_theme.dart';

class StudyScreen extends StatefulWidget {
  final Deck deck;
  final DeckController controller;

  const StudyScreen({
    super.key,
    required this.deck,
    required this.controller,
  });

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _index = 0;
  GlobalKey<FlipCardState> _flipKey = GlobalKey<FlipCardState>();

  List<WordCard> get cards => widget.deck.cards;

  @override
  void dispose() {
    SpeechService.instance.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    final ok = await SpeechService.instance.speak(text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Озвучення недоступне на цьому пристрої'),
        ),
      );
    }
  }

  void _go(int i) {
    if (i < 0 || i >= cards.length) return;
    SpeechService.instance.stop();
    setState(() {
      _index = i;
      _flipKey = GlobalKey<FlipCardState>();
    });
  }

  void _mark(bool known) {
    cards[_index].known = known;
    widget.controller.save();
    if (_index < cards.length - 1) {
      _go(_index + 1);
    } else {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Колоду пройдено! 🎉')),
      );
    }
  }

  Future<void> _addWord() async {
    final wordCtrl = TextEditingController();
    final trCtrl = TextEditingController();
    final transCtrl = TextEditingController();
    final exCtrl = TextEditingController();
    final emojiCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Нове слово'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: wordCtrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Слово (English) *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: transCtrl,
                decoration: const InputDecoration(labelText: 'Переклад *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: trCtrl,
                decoration: const InputDecoration(labelText: 'Транскрипція'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: exCtrl,
                decoration: const InputDecoration(labelText: 'Приклад речення'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emojiCtrl,
                decoration: const InputDecoration(labelText: 'Емодзі'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Додати'),
          ),
        ],
      ),
    );

    final w = wordCtrl.text.trim();
    final t = transCtrl.text.trim();
    if (ok != true || w.isEmpty || t.isEmpty || !mounted) return;

    final emoji = emojiCtrl.text.trim();
    cards.add(
      WordCard(
        word: w,
        transcription: trCtrl.text.trim(),
        translation: t,
        example: exCtrl.text.trim(),
        emoji: emoji.isEmpty ? '📝' : emoji,
      ),
    );
    widget.controller.save();
    _go(cards.length - 1);
  }

  Future<void> _deleteCurrent() async {
    if (cards.isEmpty) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити це слово?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Ні'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    cards.removeAt(_index);
    if (_index >= cards.length) _index = cards.isEmpty ? 0 : cards.length - 1;
    widget.controller.save();
    setState(() => _flipKey = GlobalKey<FlipCardState>());
  }

  Widget _circleButton(IconData icon, VoidCallback? onTap) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(
            icon,
            color: onTap == null
                ? AppTheme.ink.withValues(alpha: 0.3)
                : AppTheme.ink,
          ),
        ),
      ),
    );
  }

  Widget _speakButton(String text) {
    return Material(
      color: AppTheme.lightGreen,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _speak(text),
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.volume_up_rounded, color: AppTheme.green),
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.green,
        ),
      ),
    );
  }

  Widget _shell({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      height: double.infinity,
      decoration: AppTheme.cardDecoration(36)
          .copyWith(color: Colors.white.withValues(alpha: 0.9)),
      child: child,
    );
  }

  Widget _front(WordCard c) {
    return _shell(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _chip('English'),
              _speakButton(c.word),
            ],
          ),
          const Spacer(),
          Text(
            c.word,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800),
          ),
          if (c.transcription.isNotEmpty)
            Text(
              '[${c.transcription}]',
              style: TextStyle(
                fontSize: 20,
                color: AppTheme.ink.withValues(alpha: 0.6),
              ),
            ),
          const SizedBox(height: 24),
          Container(
            width: 170,
            height: 170,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppTheme.lightGreen,
              shape: BoxShape.circle,
            ),
            child: Text(c.emoji, style: const TextStyle(fontSize: 90)),
          ),
          const Spacer(),
          Text(
            'Торкнись, щоб побачити переклад',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.ink.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _back(WordCard c) {
    return _shell(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _chip('Переклад'),
              _speakButton(c.word),
            ],
          ),
          const Spacer(),
          Text(c.emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            c.translation,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800),
          ),
          if (c.example.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              c.example,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: AppTheme.ink.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _speak(c.example),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Прослухати речення'),
            ),
          ],
          const Spacer(),
          if (c.known) _chip('Вже знаю ✓'),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _circleButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.school_rounded,
                        size: 20, color: AppTheme.green),
                    const SizedBox(width: 6),
                    Text(
                      widget.deck.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (cards.isNotEmpty)
                  Text(
                    '${_index + 1} / ${cards.length}',
                    style: TextStyle(
                      color: AppTheme.ink.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              shape: BoxShape.circle,
            ),
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz),
              onSelected: (v) {
                if (v == 'add') _addWord();
                if (v == 'delete') _deleteCurrent();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'add', child: Text('Додати слово')),
                PopupMenuItem(value: 'delete', child: Text('Видалити це слово')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content() {
    final c = cards[_index];

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_index + 1) / cards.length,
            minHeight: 8,
            backgroundColor: AppTheme.lightGreen,
            color: AppTheme.green,
          ),
        ),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: FlipCard(
            key: _flipKey,
            front: _front(c),
            back: _back(c),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          children: [
            Row(
              children: [
                _circleButton(
                  Icons.chevron_left,
                  _index > 0 ? () => _go(_index - 1) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _flipKey.currentState?.toggleCard(),
                    icon: const Icon(Icons.sync),
                    label: const Text('Перевернути'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.lightGreen,
                      foregroundColor: AppTheme.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _circleButton(
                  Icons.chevron_right,
                  _index < cards.length - 1 ? () => _go(_index + 1) : null,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _mark(false),
                    icon: const Icon(Icons.close),
                    label: const Text('Не знаю'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.danger,
                      backgroundColor: Colors.white.withValues(alpha: 0.7),
                      side: BorderSide(
                        color: AppTheme.danger.withValues(alpha: 0.5),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _mark(true),
                    icon: const Icon(Icons.check),
                    label: const Text('Знаю'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            if (cards.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'У цій колоді ще немає слів ✨',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _addWord,
                        icon: const Icon(Icons.add),
                        label: const Text('Додати слово'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.green,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._content(),
          ],
        ),
      ),
    );
  }
}