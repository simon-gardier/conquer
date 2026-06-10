import 'package:flutter/services.dart' show rootBundle;
import 'cards.dart';

class Deck {
  const Deck({required this.cards});

  final List<Card> cards;

  static Future<Deck> load() async {
    try {
      final data = await rootBundle.loadString('assets/data/cards.csv');
      final lines = data.split('\n');
      final List<Card> loadedCards = [];

      for (var i = 1; i < lines.length; i++) {
        final values = lines[i].trim().split(',');
        if (values.length >= 3) {
          loadedCards.add(
            Card(
              idCard: int.parse(values[0]),
              name: values[1],
              type: int.parse(values[2]),
            ),
          );
        }
      }
      loadedCards.shuffle();
      return Deck(cards: loadedCards);
    } catch (e) {
      throw Exception('Error reading cards.csv: $e');
    }
  }

  ({Card card, Deck newDeck}) draw() {
    if (cards.isEmpty) throw Exception('Deck is empty');
    final newCards = List<Card>.from(cards);
    final card = newCards.removeLast();
    return (card: card, newDeck: Deck(cards: newCards));
  }

  Deck add(Card card) {
    final newCards = List<Card>.from(cards)
      ..add(card)
      ..shuffle();
    return Deck(cards: newCards);
  }

  int get length => cards.length;
  bool get isEmpty => cards.isEmpty;
}
