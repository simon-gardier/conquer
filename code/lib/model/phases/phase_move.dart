import 'phase.dart';
import '../player/player.dart';
import '../map/map.dart';

class PhaseMove implements Phase {
  @override
  String get name => 'Move_Phase';

  @override
  List<Territory> getEligibleNeighbors(Territory territory, Player player) =>
      territory.adjacencies.where((t) => t.ownerId == player.playerId).toList();

  @override
  TerritorySelectionResult handleTerritorySelection(
    Territory territory,
    Territory? selectedTerritory,
    Player player,
  ) {
    if (selectedTerritory == null) {
      if (territory.ownerId != player.playerId) {
        return invalidSelection('Select your own territory');
      }
      if (territory.units <= 1) {
        return invalidSelection('Territory needs at least 2 units to move');
      }
      final allies = getEligibleNeighbors(territory, player);
      if (allies.isEmpty) {
        return invalidSelection('No allied neighbors to move to');
      }
      return validSelection(territory, allies);
    } else {
      final eligibleTargets = getEligibleNeighbors(selectedTerritory, player);
      return handleSecondClick(territory, selectedTerritory, eligibleTargets);
    }
  }

  @override
  PhaseActionResult executeAction(
    Territory? from,
    Territory? to,
    Player player, {
    int? amount,
  }) {
    if (from == null || to == null || from.ownerId != to.ownerId) {
      return (
        success: false,
        message: 'Invalid move',
        value: null,
        payload: null,
      );
    }

    int unitsToMove = amount ?? (from.units ~/ 2);
    unitsToMove = unitsToMove.clamp(1, from.units - 1);

    if (from.removeUnits(unitsToMove)) {
      to.addUnits(unitsToMove);
      return (
        success: true,
        message: 'Moved $unitsToMove units',
        value: unitsToMove,
        payload: {
          'fromId': from.territoryId,
          'toId': to.territoryId,
          'moved': unitsToMove,
          'fromRemaining': from.units,
          'toUnits': to.units,
        },
      );
    }
    return (
      success: false,
      message: 'Failed to move units',
      value: null,
      payload: null,
    );
  }
}
