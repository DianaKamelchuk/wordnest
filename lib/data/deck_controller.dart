import 'package:flutter/foundation.dart';
import '../models/deck.dart';
import 'deck_store.dart';

class DeckController extends ChangeNotifier {
  final String user;
  DeckController(this.user);

  List<Deck> decks = [];
  bool loading = true;
  final int goal = 100;

  int get totalWords => decks.fold(0, (s, d) => s + d.wordsCount);
  int get knownWords => decks.fold(0, (s, d) => s + d.knownCount);

  Future<void> load() async {
    decks = await DeckStore.load(user);
    loading = false;
    notifyListeners();
  }

  Future<void> addDeck(Deck d) async {
    decks.add(d);
    await save();
  }

  Future<void> removeDeck(Deck d) async {
    decks.remove(d);
    await save();
  }

  Future<void> resetProgress() async {
    for (final d in decks) {
      for (final c in d.cards) {
        c.known = false;
      }
    }
    await save();
  }

  Future<void> save() async {
    notifyListeners();
    await DeckStore.save(user, decks);
  }
}