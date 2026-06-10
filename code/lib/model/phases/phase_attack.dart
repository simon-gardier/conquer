import 'dart:math';
import 'phase.dart';
import '../player/player.dart';
import '../map/map.dart';

class PhaseAttack implements Phase {
  @override
  String get name => 'Attack_Phase';

  final Random _random = Random();

  @override
  List<Territory> getEligibleNeighbors(Territory territory, Player player) =>
      territory.adjacencies.where((t) => t.ownerId != player.playerId).toList();

  @override
  TerritorySelectionResult handleTerritorySelection(
    Territory territory,
    Territory? selectedTerritory,
    Player player,
  ) {
    if (selectedTerritory == null) {
      if (territory.ownerId != player.playerId) {
        return invalidSelection('Select your own territory first');
      }
      if (territory.units <= 1) {
        return invalidSelection('Territory needs at least 2 units to attack');
      }
      final enemies = getEligibleNeighbors(territory, player);
      if (enemies.isEmpty) {
        return invalidSelection('No enemy neighbors to attack');
      }
      return validSelection(territory, enemies);
    } else {
      final eligibleTargets = getEligibleNeighbors(selectedTerritory, player);
      return handleSecondClick(territory, selectedTerritory, eligibleTargets);
    }
  }

  List<int> _rollDice(int numDice) {
    final dice = List.generate(numDice, (_) => _random.nextInt(6) + 1);
    dice.sort((a, b) => b.compareTo(a));
    return dice;
  }

  @override
  PhaseActionResult executeAction(
    Territory? from,
    Territory? to,
    Player player, {
    int? amount,
  }) {
    if (from == null || to == null) {
      return (
        success: false,
        message: 'Both territories required',
        value: null,
        payload: null,
      );
    }
    if (from.ownerId != player.playerId || to.ownerId == player.playerId) {
      return (
        success: false,
        message: 'You must select one of your territories to attack from.',
        value: null,
        payload: null,
      );
    }

    if (to.ownerId == null && to.units == 0) {
      from.removeUnits(1);
      to.addUnits(1);
      to.ownerId = player.playerId;
      final bool cardEarned = !player.obtainedCardThisTurn;
      return (
        success: true,
        message: 'Territory conquered!',
        value: null,
        payload: {'cardEarned': cardEarned},
      );
    }

    if (from.units <= 1) {
      return (
        success: false,
        message: 'Attacking territory must have at least 2 units.',
        value: null,
        payload: null,
      );
    }

    // Roll dice
    final int attackerDice = min(
      3,
      min(amount ?? 3, from.units - 1),
    ).clamp(1, 3);
    final int defenderDice = min(2, to.units);

    final attackerRolls = _rollDice(attackerDice);
    final defenderRolls = _rollDice(defenderDice);

    int attackerLosses = 0, defenderLosses = 0;
    for (int i = 0; i < min(attackerRolls.length, defenderRolls.length); i++) {
      if (attackerRolls[i] > defenderRolls[i]) {
        defenderLosses++;
      } else {
        attackerLosses++;
      }
    }

    // Apply losses
    from.removeUnits(attackerLosses);
    to.removeUnits(defenderLosses);

    final payload = {
      'attackerRolls': attackerRolls,
      'defenderRolls': defenderRolls,
      'attackerLosses': attackerLosses,
      'defenderLosses': defenderLosses,
      'defenderId': to.ownerId,
    };

    if (to.units == 0) {
      from.removeUnits(1);
      to.addUnits(1);
      to.ownerId = player.playerId;
      final bool cardEarned = !player.obtainedCardThisTurn;
      payload['cardEarned'] = cardEarned;
      return (
        success: true,
        message: 'Territory conquered!',
        value: null,
        payload: payload,
      );
    }

    return (
      success: false,
      message: 'Territory defended',
      value: null,
      payload: payload,
    );
  }
}
