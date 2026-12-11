import 'package:flutter/material.dart';
import '../data/deck_controller.dart';
import '../data/deck_cover.dart';
import '../models/deck.dart';
import '../theme/app_theme.dart';
import '../widgets/deck_cover_tile.dart';
import 'study_screen.dart';

class HomeScreen extends StatelessWidget {
  final DeckController controller;
  final String userName;

  const HomeScreen({
    super.key,
    required this.controller,
    required this.userName,
  });

  Future<void> _addDeck(BuildContext context) async {
    final nameCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final typed = nameCtrl.text.trim();
          final preview = typed.isEmpty ? 'Нова колода' : typed;

          return AlertDialog(
            title: const Text('Нова колода'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DeckCoverTile(
                    name: preview,
                    emoji: CoverResolver.forName(preview).emoji,
                    size: 110,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    onChanged: (_) => setLocal(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Назва колоди',
                      hintText: 'Наприклад: Тварини',
                    ),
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
                child: const Text('Створити'),
              ),
            ],
          );
        },
      ),
    );

    final name = nameCtrl.text.trim();
    if (created != true || name.isEmpty) return;
    await controller.addDeck(
      Deck(name: name, emoji: CoverResolver.forName(name).emoji),
    );
  }

  Future<void> _deleteDeck(BuildContext context, Deck d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Видалити «${d.name}»?'),
        content: const Text('Усі слова в цій колоді буде видалено.'),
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
    if (ok != true) return;
    await controller.removeDeck(d);
  }

  Widget _goalCard() {
    final known = controller.knownWords;
    final goal = controller.goal;
    final value = (known / goal).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppTheme.lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Text('🎯', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Моя мета',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Вивчити $goal слів',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.ink.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: AppTheme.lightGreen,
                    color: AppTheme.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$known / $goal',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _deckTile(BuildContext context, Deck d) {
    final percent = (d.progress * 100).round();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StudyScreen(deck: d, controller: controller),
          ),
        );
      },
      onLongPress: () => _deleteDeck(context, d),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.cardDecoration(26),
        child: Row(
          children: [
            DeckCoverTile(name: d.name, emoji: d.emoji, size: 72),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.style_rounded,
                        size: 15,
                        color: AppTheme.ink.withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${d.wordsCount} карток',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.ink.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: d.progress,
                            minHeight: 8,
                            backgroundColor: AppTheme.lightGreen,
                            color: AppTheme.green,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$percent%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Row(
              children: [
                Icon(Icons.menu_book_rounded, color: AppTheme.green, size: 34),
                SizedBox(width: 8),
                Text(
                  'WordNest',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Привіт, $userName! 👋',
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Вивчимо щось нове сьогодні?',
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.ink.withValues(alpha: 0.65),
              ),
            ),
            const SizedBox(height: 20),
            _goalCard(),
            const SizedBox(height: 24),
            const Text(
              'Мої колоди',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final d in controller.decks) _deckTile(context, d),
            const SizedBox(height: 8),
            Center(
              child: FilledButton.icon(
                onPressed: () => _addDeck(context),
                icon: const Icon(Icons.add),
                label: const Text('Нова колода'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}