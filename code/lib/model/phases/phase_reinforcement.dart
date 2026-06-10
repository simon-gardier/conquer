import 'phase.dart';
import '../player/player.dart';
import '../map/map.dart';
import '../map/continent.dart';

class PhaseReinforcement implements Phase {
  @override
  String get name => 'Reinforcement_Phase';

  int reinforcementsRemaining = 0;
  int givenReinforcements = 0;

  void initialize(
    Player player,
    List<Territory> allTerritories,
    List<Continent> continents, {
    int baseUnits = 5,
  }) {
    final ownedTerritories = allTerritories
        .where((territory) => territory.ownerId == player.playerId)
        .toList()
        .length;
    reinforcementsRemaining = ownedTerritories ~/ 3;
    givenReinforcements = reinforcementsRemaining;
    for (final continent in continents) {
      final ownsContinent = continent.territories.every(
        (territory) => territory.ownerId == player.playerId,
      );
      if (ownsContinent) {
        reinforcementsRemaining += continent.bonusToGive;
        givenReinforcements += continent.bonusToGive;
      }
    }
    player.resetForNewTurn();
  }

  void addBonusReinforcements(int bonus) {
    if (bonus > 0) {
      reinforcementsRemaining += bonus;
      givenReinforcements += bonus;
    }
  }

  bool get isComplete => reinforcementsRemaining == 0;

  @override
  List<Territory> getEligibleNeighbors(Territory territory, Player player) =>
      [];

  @override
  TerritorySelectionResult handleTerritorySelection(
    Territory territory,
    Territory? selectedTerritory,
    Player player,
  ) {
    if (territory.ownerId != player.playerId) {
      return invalidSelection(
        'You can only place units on your own territories',
      );
    }
    if (reinforcementsRemaining <= 0) {
      return invalidSelection('No units remaining');
    }
    return validSelection(territory, []);
  }

  @override
  PhaseActionResult executeAction(
    Territory? from,
    Territory? to,
    Player player, {
    int? amount,
  }) {
    if (to == null ||
        to.ownerId != player.playerId ||
        reinforcementsRemaining <= 0) {
      return (
        success: false,
        message: null,
        value: reinforcementsRemaining,
        payload: null,
      );
    }

    final allocation = (amount ?? 1).clamp(1, reinforcementsRemaining);
    to.addUnits(allocation);
    reinforcementsRemaining -= allocation;

    return (
      success: true,
      message: null,
      value: reinforcementsRemaining,
      payload: {'allocated': allocation},
    );
  }
}
