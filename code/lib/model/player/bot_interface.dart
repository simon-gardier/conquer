import 'dart:math';

import '../map/map.dart';
import 'player.dart';

enum BotDecision { random, continuePhase, stopPhase }

typedef BotConfig = ({String name, String behavior, int avatar});
const List<String> botBehaviors = [
  'Aggressive',
  'Defensive',
  'Random',
  'Intelligent',
];

extension BotConfigExtension on BotConfig {
  BotConfig copyWith({String? name, String? behavior, int? avatar}) => (
    name: name ?? this.name,
    behavior: behavior ?? this.behavior,
    avatar: avatar ?? this.avatar,
  );
}

String? validatePlayerName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a name';
  }
  return null;
}

const List<String> defaultBotNames = [
  'Daneel',
  'Giskard',
  'Susan',
  'Elijah',
  'Hari',
  'Salvor',
  'Hober',
  'Bayta',
  'Arkady',
  'Golan',
  'Dors',
  'Yugo',
  'Wanda',
  'Preem',
];

/// Bot behavior interface - all methods are synchronous for simplicity
abstract class BotInterface {
  Territory selectTerritory(
    List<Territory> availableTerritories,
    Player botPlayer,
    GameMap map,
  );

  bool nextPhaseDecision(BotDecision decision);

  (Territory from, Territory to, int units, BotDecision decision)
  attackDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  );

  (Territory from, Territory to, int units, BotDecision decision) moveDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  );
}

mixin BotDecisionMixin {
  Random get random;

  bool nextPhaseDecision(BotDecision decision) {
    switch (decision) {
      case BotDecision.continuePhase:
        return true;
      case BotDecision.stopPhase:
        return false;
      case BotDecision.random:
        return random.nextInt(10) < 7;
    }
  }
}

/// Random bot
class RandomBot with BotDecisionMixin implements BotInterface {
  @override
  final Random random = Random();

  @override
  Territory selectTerritory(
    List<Territory> availableTerritories,
    Player botPlayer,
    GameMap map,
  ) {
    return availableTerritories[random.nextInt(availableTerritories.length)];
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision)
  attackDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    final attackable = ownedTerritories
        .where(
          (t) =>
              t.units > 1 &&
              t.adjacencies.any((n) => n.ownerId != botPlayer.playerId),
        )
        .toList();

    if (attackable.isEmpty) {
      return (
        ownedTerritories.first,
        ownedTerritories.first,
        0,
        BotDecision.stopPhase,
      );
    }

    final from = attackable[random.nextInt(attackable.length)];
    final targets = from.adjacencies
        .where((n) => n.ownerId != botPlayer.playerId)
        .toList();
    final to = targets[random.nextInt(targets.length)];
    final units = max(1, min(3, from.units - 1));
    return (from, to, units, BotDecision.random);
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision) moveDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    final movable = ownedTerritories
        .where(
          (t) =>
              t.units > 1 &&
              t.adjacencies.any((n) => n.ownerId == botPlayer.playerId),
        )
        .toList();

    if (movable.isEmpty) {
      return (
        ownedTerritories.first,
        ownedTerritories.first,
        0,
        BotDecision.stopPhase,
      );
    }

    final from = movable[random.nextInt(movable.length)];
    final allies = from.adjacencies
        .where((n) => n.ownerId == botPlayer.playerId)
        .toList();
    final to = allies[random.nextInt(allies.length)];
    final available = from.units - 1;
    final units = available > 1 ? random.nextInt(available) + 1 : 1;
    return (from, to, units, BotDecision.random);
  }
}

/// Defensive bot - prioritizes protecting weak territories
class DefensiveBot with BotDecisionMixin implements BotInterface {
  @override
  final Random random = Random();

  @override
  Territory selectTerritory(
    List<Territory> availableTerritories,
    Player botPlayer,
    GameMap map,
  ) {
    final dangerous = _findDangerousTerritory(
      availableTerritories,
      botPlayer.playerId,
      2,
    );
    if (dangerous != null) return dangerous;
    return _findWeakest(availableTerritories, botPlayer.playerId);
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision)
  attackDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    var options = _findAttackOptions(ownedTerritories, botPlayer.playerId, 3);

    if (options.isEmpty && random.nextInt(10) < 3) {
      options = _findAttackOptions(ownedTerritories, botPlayer.playerId, 1);
    }

    if (options.isEmpty) {
      return (
        ownedTerritories.first,
        ownedTerritories.first,
        0,
        BotDecision.stopPhase,
      );
    }

    final from = options.keys.first;
    final to = options[from]!;
    final units = max(1, min(3, from.units - 1));
    return (
      from,
      to,
      units,
      options.length > 1 ? BotDecision.continuePhase : BotDecision.random,
    );
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision) moveDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    final options = _findMoveOptions(ownedTerritories, botPlayer.playerId);
    if (options.isEmpty) {
      return (
        ownedTerritories.first,
        ownedTerritories.first,
        0,
        BotDecision.stopPhase,
      );
    }

    final from = options.keys.first;
    final to = options[from]!;
    final available = from.units - 1;
    final units = available > 1 ? random.nextInt(available) + 1 : 1;
    return (
      from,
      to,
      units,
      options.length > 1 ? BotDecision.continuePhase : BotDecision.random,
    );
  }
}

/// Aggressive bot - prioritizes attacks the weakest neighbors
class AggressiveBot with BotDecisionMixin implements BotInterface {
  @override
  final Random random = Random();
  @override
  Territory selectTerritory(
    List<Territory> availableTerritories,
    Player botPlayer,
    GameMap map,
  ) {
    final List<Territory> weakestNeighbors = [];
    for (var territory in availableTerritories) {
      final Territory? weakestNeighbor = _findWeakestEnemy(
        territory,
        botPlayer.playerId,
      );
      if (weakestNeighbor != null) {
        weakestNeighbors.add(territory);
      }
    }
    if (weakestNeighbors.isEmpty) {
      return availableTerritories[random.nextInt(availableTerritories.length)];
    }
    return weakestNeighbors[random.nextInt(weakestNeighbors.length)];
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision)
  attackDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    final Map<Territory, Territory> attacksPossibility = _findAttackOptions(
      ownedTerritories,
      botPlayer.playerId,
      1,
    );
    if (attacksPossibility.isEmpty) {
      return (
        ownedTerritories.first,
        ownedTerritories.first,
        0,
        BotDecision.stopPhase,
      );
    }
    final int countPossibilities = attacksPossibility.length;
    if (countPossibilities > 2) {
      final Territory from = attacksPossibility.keys.elementAt(
        random.nextInt(countPossibilities),
      );
      final Territory to = attacksPossibility[from]!;
      final int troops = from.units - 1;
      return (from, to, min(troops, 3), BotDecision.random);
    } else {
      if (random.nextInt(100) < 65) {
        final Territory from = attacksPossibility.keys.elementAt(
          random.nextInt(countPossibilities),
        );
        final Territory to = attacksPossibility[from]!;
        final int troops = from.units - 1;
        return (from, to, min(troops, 3), BotDecision.random);
      } else {
        return (
          ownedTerritories.first,
          ownedTerritories.first,
          0,
          BotDecision.stopPhase,
        );
      }
    }
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision) moveDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    final options = _findMoveOptions(ownedTerritories, botPlayer.playerId);
    if (options.isEmpty) {
      return (
        ownedTerritories.first,
        ownedTerritories.first,
        0,
        BotDecision.stopPhase,
      );
    }
    final from = options.keys.first;
    final to = options[from]!;
    final available = from.units - 1;
    final units = available > 1 ? random.nextInt(available) + 1 : 1;
    return (
      from,
      to,
      units,
      options.length > 1 ? BotDecision.continuePhase : BotDecision.random,
    );
  }
}

/// Intelligent bot - He know better the situation
class IntelligentBot with BotDecisionMixin implements BotInterface {
  @override
  final Random random = Random();
  @override
  Territory selectTerritory(
    List<Territory> availableTerritories,
    Player botPlayer,
    GameMap map,
  ) {
    final Map<Territory, double> territoryScores = {};
    for (var territory in availableTerritories) {
      final double score = evaluationNeighbor(territory);
      territoryScores[territory] = score;
    }
    final List<double> scores = territoryScores.values.toList();
    final List<double> probabilities = softMax(scores, 1.0);
    final double rand = random.nextDouble();
    double cumulative = 0.0;
    for (int i = 0; i < probabilities.length; i++) {
      cumulative += probabilities[i];
      if (rand < cumulative) {
        return territoryScores.keys.elementAt(i);
      }
    }
    return availableTerritories[random.nextInt(availableTerritories.length)];
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision)
  attackDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    final playerScores = evaluationGame(map);
    final enemyPlayers =
        playerScores.keys.where((id) => id != botPlayer.playerId).toList()
          ..sort((a, b) => playerScores[a]!.compareTo(playerScores[b]!));
    for (final enemyId in enemyPlayers) {
      final enemyTerritories = map.territories
          .where((t) => t.ownerId == enemyId)
          .toList();
      for (final enemyTerritory in enemyTerritories) {
        final adjacentOwned = enemyTerritory.adjacencies
            .where((n) => n.ownerId == botPlayer.playerId)
            .toList();
        for (final from in adjacentOwned) {
          if (from.units > enemyTerritory.units + 1) {
            final int troops = min(3, from.units - 1);
            return (from, enemyTerritory, troops, BotDecision.continuePhase);
          } else {
            if (random.nextInt(10) < 4 && from.units > 1) {
              final int troops = min(3, from.units - 1);
              return (from, enemyTerritory, troops, BotDecision.random);
            } else {
              continue;
            }
          }
        }
      }
    }
    return (
      ownedTerritories.first,
      ownedTerritories.first,
      0,
      BotDecision.stopPhase,
    );
  }

  @override
  (Territory from, Territory to, int units, BotDecision decision) moveDecision(
    Player botPlayer,
    List<Territory> ownedTerritories,
    GameMap map,
  ) {
    for (var territory in ownedTerritories) {
      final currentScore = evaluationNeighbor(territory);
      for (var neighbor in territory.adjacencies) {
        if (neighbor.ownerId == botPlayer.playerId) {
          final neighborScore = evaluationNeighbor(neighbor);
          if (neighborScore < currentScore && territory.units > 1) {
            final available = territory.units - 1;
            return (territory, neighbor, min(3, available), BotDecision.random);
          }
        }
      }
    }
    return (
      ownedTerritories.first,
      ownedTerritories.first,
      0,
      BotDecision.stopPhase,
    );
  }
}

Territory? _findWeakestEnemy(Territory territory, int playerId) {
  final enemies = territory.adjacencies.where((n) => n.ownerId != playerId);
  if (enemies.isEmpty) return null;
  return enemies.reduce((a, b) => a.units < b.units ? a : b);
}

Territory _findWeakest(List<Territory> territories, int playerId) {
  return territories
      .where((t) => t.ownerId == playerId)
      .reduce((a, b) => a.units < b.units ? a : b);
}

Territory? _findStrongestEnemy(Territory territory, int playerId) {
  final enemies = territory.adjacencies.where((n) => n.ownerId != playerId);
  if (enemies.isEmpty) return null;
  return enemies.reduce((a, b) => a.units > b.units ? a : b);
}

Territory? _findDangerousTerritory(
  List<Territory> territories,
  int playerId,
  int threshold,
) {
  Territory? dangerous;
  int maxDiff = 0;

  for (final territory in territories.where((t) => t.ownerId == playerId)) {
    final strongest = _findStrongestEnemy(territory, playerId);
    if (strongest != null && territory.units < strongest.units + threshold) {
      final diff = strongest.units - territory.units;
      if (diff > maxDiff) {
        maxDiff = diff;
        dangerous = territory;
      }
    }
  }
  return dangerous;
}

Map<Territory, Territory> _findAttackOptions(
  List<Territory> territories,
  int playerId,
  int threshold,
) {
  final options = <Territory, Territory>{};
  for (final territory in territories.where((t) => t.ownerId == playerId)) {
    final enemies = territory.adjacencies.where((n) => n.ownerId != playerId);
    if (enemies.isEmpty) continue;
    final weakest = enemies.reduce((a, b) => a.units < b.units ? a : b);
    if (territory.units >= weakest.units + threshold) {
      options[territory] = weakest;
    }
  }
  return options;
}

Map<Territory, Territory> _findMoveOptions(
  List<Territory> territories,
  int playerId,
) {
  final options = <Territory, Territory>{};
  for (final territory in territories.where((t) => t.ownerId == playerId)) {
    for (final neighbor in territory.adjacencies) {
      if (neighbor.ownerId == playerId &&
          territory.units > neighbor.units + 1) {
        options[territory] = neighbor;
      }
    }
  }
  return options;
}

double evaluationNeighbor(Territory territory) {
  final int currentArmies = territory.units;
  final int? currentPlayer = territory.ownerId;
  int enemyNeighbors = 0;
  int allies = 0;
  int axis = 0;
  for (var neighbor in territory.adjacencies) {
    if (neighbor.ownerId == currentPlayer) {
      if (neighbor.units == 1) {
        continue;
      }
      allies += neighbor.units - 1;
    } else {
      enemyNeighbors += 1;
      axis += neighbor.units - 1;
    }
  }
  double ratioMenace = enemyNeighbors / territory.adjacencies.length;
  if (ratioMenace < 0.5) {
    ratioMenace = -ratioMenace;
  }
  return -(currentArmies + 0.5 * allies - 1.5 * axis - (ratioMenace * 5));
}

List<double> softMax(List<double> score, double temperature) {
  final List<double> probabilities = [];
  double sum = 0.0;
  for (var s in score) {
    final double expScore = exp(s / temperature);
    probabilities.add(expScore);
    sum += expScore;
  }
  for (int i = 0; i < probabilities.length; i++) {
    probabilities[i] /= sum;
  }
  return probabilities;
}

Map<int, double> evaluationGame(GameMap map) {
  final Map<int, double> scores = {};
  for (var territory in map.territories) {
    if (territory.ownerId == null) {
      continue;
    }
    final double score = evaluationNeighbor(territory);
    final int ownerId = territory.ownerId!;
    if (scores.containsKey(ownerId)) {
      scores[ownerId] = scores[ownerId]! + score;
    } else {
      scores[ownerId] = score;
    }
  }
  return scores;
}
