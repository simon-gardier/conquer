import '../map/map.dart';
import '../player/player.dart';

abstract class Phase {
  String get name;

  List<Territory> getEligibleNeighbors(Territory territory, Player player);
  TerritorySelectionResult handleTerritorySelection(
    Territory territory,
    Territory? selectedTerritory,
    Player player,
  );
  PhaseActionResult executeAction(
    Territory? from,
    Territory? to,
    Player player, {
    int? amount,
  });
}

typedef TerritorySelectionResult = ({
  Territory? selectedTerritory,
  List<Territory> highlightedTerritories,
  bool isValid,
  String? errorMessage,
});

typedef PhaseActionResult = ({
  bool success,
  String? message,
  int? value,
  Map<String, dynamic>? payload,
});

TerritorySelectionResult invalidSelection(String errorMessage) => (
  selectedTerritory: null,
  highlightedTerritories: <Territory>[],
  isValid: false,
  errorMessage: errorMessage,
);

TerritorySelectionResult cancelledSelection() => (
  selectedTerritory: null,
  highlightedTerritories: <Territory>[],
  isValid: false,
  errorMessage: null,
);

TerritorySelectionResult validSelection(
  Territory territory,
  List<Territory> highlighted,
) => (
  selectedTerritory: territory,
  highlightedTerritories: highlighted,
  isValid: true,
  errorMessage: null,
);

TerritorySelectionResult handleSecondClick(
  Territory territory,
  Territory selectedTerritory,
  List<Territory> eligibleTargets,
) {
  if (eligibleTargets.contains(territory)) {
    return validSelection(selectedTerritory, eligibleTargets);
  }
  return cancelledSelection();
}
