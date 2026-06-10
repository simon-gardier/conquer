import '../model/game_state.dart';

class PhaseInfo {
  static const List<String> normalPhaseNames = [
    'Reinforce',
    'Attack',
    'Fortify',
  ];

  static String getName(GameState gameState) {
    if (gameState.isInitialPlacementPhase) {
      return 'Initial Placement';
    }
    final index = gameState.currentPhaseIndex;
    if (index >= 0 && index < normalPhaseNames.length) {
      return normalPhaseNames[index];
    }
    return gameState.currentPhase.name.replaceAll('_', ' ');
  }

  static String getTooltip(GameState gameState) {
    if (gameState.isInitialPlacementPhase) {
      return 'Tap one of your territories to place units';
    }
    switch (gameState.currentPhaseIndex) {
      case 0:
        return 'You must place reinforcements units on your territories. Select one of your territories first.';
      case 1:
        return 'You can attack yours neighbors! Select you attacking country, then the neighbor to attack.';
      case 2:
        return 'You can move units around, as much as you want. Select a territory from which moving the units, then the neighbor to move them to.';
      default:
        return 'Unknown';
    }
  }

  static String getNextButtonLabel(GameState gameState) {
    if (gameState.isInitialPlacementPhase || gameState.isLastPhase) {
      return 'End Turn';
    }
    return 'Next';
  }
}
