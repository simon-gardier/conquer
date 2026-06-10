import 'package:flutter/material.dart';

import '../cards/cards.dart' as game_cards;
import '../map/map.dart';
import 'bot_interface.dart';

class Player {
  Player({
    required this.playerId,
    required this.name,
    required this.isBot,
    required String config,
    int? avatarIndex,
    Color? color,
    BotInterface? botInterface,
  }) : color = color ?? _getDefaultColor(playerId),
       avatarIndex = avatarIndex ?? playerId % totalAvatars,
       botInterface = botInterface ?? (isBot ? _createBot(config) : null);
  final int playerId;
  final String name;
  final bool isBot;
  final Color color;
  final int avatarIndex;
  final BotInterface? botInterface;
  bool obtainedCardThisTurn = false;

  final List<game_cards.Card> cards = [];
  static const int totalAvatars = 6;

  int get cardCount => cards.length;

  int getTerritoryCount(GameMap? map) {
    if (map == null) return 0;
    return map.territories.where((t) => t.ownerId == playerId).length;
  }

  int getUnitCount(GameMap? map) {
    if (map == null) return 0;
    int total = 0;
    for (final territory in map.territories) {
      if (territory.ownerId == playerId) {
        total += territory.units;
      }
    }
    return total;
  }

  bool isEliminated(GameMap? map) => getTerritoryCount(map) == 0;

  bool isCurrentTurn(int currentPlayerId) => playerId == currentPlayerId;

  String getDisplayAvatarPath(GameMap? map) =>
      isEliminated(map) ? 'assets/images/players/dead.jpg' : avatarPath;

  String get avatarPath => getAvatarPath(avatarIndex);

  static BotInterface? _createBot(String config) {
    switch (config) {
      case 'Defensive':
        return DefensiveBot();
      case 'Aggressive':
        return AggressiveBot();
      case 'Intelligent':
        return IntelligentBot();
      case 'Random':
      default:
        return RandomBot();
    }
  }

  static String getAvatarPath(int avatarIndex) =>
      'assets/images/players/${avatarIndex + 1}.jpg';

  static Color _getDefaultColor(int playerId) {
    const List<Color> defaultColors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
    ];
    return defaultColors[playerId % defaultColors.length];
  }

  void addCard(game_cards.Card card) {
    cards.add(card);
    obtainedCardThisTurn = true;
  }

  void removeCardsByIds(Set<int> cardIds) {
    if (cardIds.isEmpty) return;
    cards.removeWhere((card) => cardIds.contains(card.idCard));
  }

  bool get canTrade => cards.length >= 3;

  void resetForNewTurn() {
    obtainedCardThisTurn = false;
  }
}
