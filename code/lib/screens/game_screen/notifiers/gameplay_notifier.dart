import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'map_state.dart';
import 'game_state_provider.dart';
import 'bot_runner_notifier.dart';
import '../../../model/map/map.dart';
import '../../../model/player/player.dart';
import '../../../model/map/continent.dart';
import '../../../model/phases/phase.dart';
import '../../../model/phases/phase_reinforcement.dart';
import '../../../model/dice_result.dart';
import '../../../model/game_state.dart';

class InteractionState {
  const InteractionState({
    this.selectedTerritory,
    this.targetTerritory,
    this.highlightedTerritories = const [],
    this.reinforcementsRemaining = 0,
    this.attackUnits = 1,
    this.moveUnits = 1,
    this.allocationSelection = 1,
    this.diceResult,
  });
  final Territory? selectedTerritory;
  final Territory? targetTerritory;
  final List<Territory> highlightedTerritories;
  final int reinforcementsRemaining;
  final int attackUnits;
  final int moveUnits;
  final int allocationSelection;
  final DiceResult? diceResult;

  int get maxAttackUnits {
    if (selectedTerritory == null) return 0;
    final maxUnits = min(3, selectedTerritory!.units - 1);
    return maxUnits < 1 ? 0 : maxUnits;
  }

  int get maxMoveUnits {
    if (selectedTerritory == null) return 0;
    final maxUnits = selectedTerritory!.units - 1;
    return maxUnits < 1 ? 0 : maxUnits;
  }

  InteractionState copyWith({
    Territory? selectedTerritory,
    Territory? targetTerritory,
    List<Territory>? highlightedTerritories,
    int? reinforcementsRemaining,
    bool clearSelection = false,
    bool clearTarget = false,
    int? attackUnits,
    int? moveUnits,
    int? allocationSelection,
    DiceResult? diceResult,
    bool clearDiceResult = false,
  }) {
    return InteractionState(
      selectedTerritory: clearSelection
          ? null
          : (selectedTerritory ?? this.selectedTerritory),
      targetTerritory: (clearSelection || clearTarget)
          ? null
          : (targetTerritory ?? this.targetTerritory),
      highlightedTerritories:
          highlightedTerritories ?? this.highlightedTerritories,
      reinforcementsRemaining:
          reinforcementsRemaining ?? this.reinforcementsRemaining,
      attackUnits: attackUnits ?? this.attackUnits,
      moveUnits: moveUnits ?? this.moveUnits,
      allocationSelection: allocationSelection ?? this.allocationSelection,
      diceResult: clearDiceResult ? null : (diceResult ?? this.diceResult),
    );
  }
}

class GameplayNotifier extends Notifier<InteractionState> {
  bool _mounted = true;

  @override
  InteractionState build() {
    ref.onDispose(() => _mounted = false);
    ref.listen<GameState>(gameStateProvider, (previous, next) {
      final prevPhaseIndex = previous?.currentPhaseIndex ?? -2;
      final prevInitial = previous?.isInitialPlacementPhase ?? false;
      final prevPlayerId = (previous != null && previous.players.isNotEmpty)
          ? previous.currentPlayer.playerId
          : -1;

      final nextPlayerId = next.players.isNotEmpty
          ? next.currentPlayer.playerId
          : -1;

      final phaseChanged =
          prevPhaseIndex != next.currentPhaseIndex ||
          prevInitial != next.isInitialPlacementPhase ||
          prevPlayerId != nextPlayerId;

      if (phaseChanged && next.players.isNotEmpty) {
        final map = ref.read(mapStateProvider).map;
        if (map == null) return;

        resetForNewPhase();
        if (next.isReinforcementPhase) {
          initializeReinforcements(
            next.currentPlayer,
            map.territories,
            map.continents,
            next.currentPhase,
          );
        }

        if (next.currentPlayer.isBot) {
          ref.read(botRunnerProvider.notifier).scheduleBotTurn(next);
        }
      }
    });

    ref.listen<MapData>(mapStateProvider, (previous, next) {
      if (previous?.map == null && next.map != null) {
        final gameState = ref.read(gameStateProvider);
        if (gameState.players.isEmpty) return;

        resetForNewPhase();
        if (gameState.isReinforcementPhase) {
          initializeReinforcements(
            gameState.currentPlayer,
            next.map!.territories,
            next.map!.continents,
            gameState.currentPhase,
          );
        }

        if (gameState.currentPlayer.isBot) {
          ref.read(botRunnerProvider.notifier).scheduleBotTurn(gameState);
        }
      }
    });

    return const InteractionState();
  }

  void initializeReinforcements(
    Player player,
    List<Territory> territories,
    List<Continent> continents,
    Phase phase,
  ) {
    if (phase is PhaseReinforcement) {
      phase.initialize(player, territories, continents);
      state = state.copyWith(
        reinforcementsRemaining: phase.reinforcementsRemaining,
        allocationSelection: phase.reinforcementsRemaining > 0 ? 1 : 0,
      );
    }
  }

  int getReinforcementsRemaining(Phase phase) {
    if (!_mounted) return 0;
    if (phase is PhaseReinforcement) return phase.reinforcementsRemaining;
    return state.reinforcementsRemaining;
  }

  int getGivenReinforcements(Phase phase) {
    if (!_mounted) return 0;
    if (phase is PhaseReinforcement) return phase.givenReinforcements;
    return state.reinforcementsRemaining;
  }

  TerritorySelectionResult selectReinforcementTarget(
    Territory territory,
    Player player,
    Phase phase,
  ) {
    if (!_mounted) {
      return (
        selectedTerritory: null,
        highlightedTerritories: [],
        isValid: false,
        errorMessage: null,
      );
    }
    final result = phase.handleTerritorySelection(
      territory,
      state.selectedTerritory,
      player,
    );

    if (result.isValid && result.selectedTerritory != null) {
      final remaining = (phase as PhaseReinforcement).reinforcementsRemaining;
      state = state.copyWith(
        selectedTerritory: result.selectedTerritory,
        highlightedTerritories: [],
        allocationSelection: max(1, min(state.allocationSelection, remaining)),
      );
    } else if (!result.isValid && result.errorMessage == null) {
      cancelSelection();
    }
    return result;
  }

  PhaseActionResult confirmReinforcement(Player player, Phase phase) {
    if (!_mounted) {
      return (
        success: false,
        message: 'Notifier disposed',
        value: null,
        payload: null,
      );
    }
    if (phase is! PhaseReinforcement) {
      return (
        success: false,
        message: 'Not reinforcement phase',
        value: null,
        payload: null,
      );
    }
    final territory = state.selectedTerritory;
    if (territory == null) {
      return (
        success: false,
        message: 'Select a territory first',
        value: null,
        payload: null,
      );
    }

    final available = phase.reinforcementsRemaining;
    if (available <= 0) {
      return (
        success: false,
        message: 'No reinforcements',
        value: null,
        payload: null,
      );
    }

    final allocation = max(1, min(state.allocationSelection, available));
    final result = phase.executeAction(
      null,
      territory,
      player,
      amount: allocation,
    );

    if (result.success) {
      final remaining = result.value ?? 0;
      state = state.copyWith(
        reinforcementsRemaining: remaining,
        allocationSelection: remaining > 0
            ? max(1, min(state.allocationSelection, remaining))
            : 1,
        clearSelection: remaining == 0,
      );
    }
    return result;
  }

  void setAllocationAmount(int amount) {
    if (state.selectedTerritory == null || state.reinforcementsRemaining <= 0) {
      return;
    }
    final clamped = amount.clamp(1, state.reinforcementsRemaining);
    if (clamped != state.allocationSelection) {
      state = state.copyWith(allocationSelection: clamped);
    }
  }

  bool applyTradeReinforcements(int bonusUnits, Phase phase) {
    if (bonusUnits <= 0 || phase is! PhaseReinforcement) return false;
    phase.addBonusReinforcements(bonusUnits);
    state = state.copyWith(
      reinforcementsRemaining: phase.reinforcementsRemaining,
    );
    return true;
  }

  TerritorySelectionResult selectTerritoryForAction(
    Territory territory,
    Player player,
    Phase phase,
  ) {
    final result = phase.handleTerritorySelection(
      territory,
      state.selectedTerritory,
      player,
    );

    if (result.isValid) {
      final newAttackUnits = result.selectedTerritory != state.selectedTerritory
          ? 1
          : state.attackUnits;
      final newMoveUnits = result.selectedTerritory != state.selectedTerritory
          ? 1
          : state.moveUnits;

      state = state.copyWith(
        selectedTerritory: result.selectedTerritory,
        highlightedTerritories: result.highlightedTerritories,
        clearTarget: true,
        attackUnits: newAttackUnits,
        moveUnits: newMoveUnits,
      );
    } else {
      clearSelection();
    }
    return result;
  }

  void setActionTarget(Territory target) {
    if (state.highlightedTerritories.contains(target)) {
      state = state.copyWith(targetTerritory: target);
    }
  }

  void clearActionTarget() {
    state = state.copyWith(clearTarget: true);
  }

  void setDirectActionTarget(Territory target) {
    state = state.copyWith(targetTerritory: target);
  }

  void setAttackUnits(int units) {
    final territory = state.selectedTerritory;
    if (territory == null) return;
    final maxUnits = min(3, territory.units - 1);
    if (maxUnits > 0) {
      final clamped = units.clamp(1, maxUnits);
      state = state.copyWith(attackUnits: clamped);
    }
  }

  void setMoveUnits(int units) {
    final territory = state.selectedTerritory;
    if (territory == null) return;
    final maxUnits = territory.units - 1;
    if (maxUnits > 0) {
      final clamped = units.clamp(1, maxUnits);
      state = state.copyWith(moveUnits: clamped);
    }
  }

  void applyDiceResultFromPayload(Map<String, dynamic>? payload) {
    if (payload == null || !payload.containsKey('attackerRolls')) return;
    final diceResult = (
      attackerRolls: List<int>.from(payload['attackerRolls']),
      defenderRolls: List<int>.from(payload['defenderRolls']),
      attackerLosses: payload['attackerLosses'] as int,
      defenderLosses: payload['defenderLosses'] as int,
      defenderId: payload['defenderId'] as int,
    );
    state = state.copyWith(diceResult: diceResult);
  }

  ({String? error, bool conquered}) executeAttack(GameState gameState) {
    final from = state.selectedTerritory;
    final to = state.targetTerritory;

    if (from == null || to == null) {
      return (error: 'Select both territories', conquered: false);
    }

    final player = gameState.currentPlayer;
    final phase = gameState.currentPhase;

    final result = phase.executeAction(
      from,
      to,
      player,
      amount: state.attackUnits,
    );

    if (result.payload != null) {
      applyDiceResultFromPayload(result.payload);
      if (result.payload!['cardEarned'] == true) {
        ref.read(gameStateProvider.notifier).drawCardForCurrentPlayer();
      }
    } else {
      state = state.copyWith(clearDiceResult: true);
    }

    if (result.success || result.payload != null) {
      state = state.copyWith(
        clearSelection: true,
        highlightedTerritories: [],
        attackUnits: 1,
      );
    }

    if (result.success) {
      return (error: null, conquered: true);
    }

    return (error: null, conquered: false);
  }

  String? executeMove(GameState gameState) {
    final from = state.selectedTerritory;
    final to = state.targetTerritory;

    if (from == null || to == null) {
      return 'Select both territories';
    }

    final player = gameState.currentPlayer;
    final phase = gameState.currentPhase;

    final result = phase.executeAction(
      from,
      to,
      player,
      amount: state.moveUnits,
    );

    return result.success ? null : result.message;
  }

  String? tryAdvancePhase(GameState gameState, GameStateNotifier turnNotifier) {
    if (gameState.isReinforcementPhase) {
      final remaining = getReinforcementsRemaining(gameState.currentPhase);
      if (remaining > 0) {
        return 'Still $remaining unit(s) to place';
      }
    }
    resetForNewPhase();
    turnNotifier.nextPhase();
    return null;
  }

  void cancelSelection() {
    if (!_mounted) return;
    state = state.copyWith(
      clearSelection: true,
      highlightedTerritories: [],
      allocationSelection: state.reinforcementsRemaining > 0 ? 1 : 0,
    );
  }

  void clearSelection() {
    state = state.copyWith(
      clearSelection: true,
      highlightedTerritories: [],
      attackUnits: 1,
      moveUnits: 1,
      allocationSelection: state.reinforcementsRemaining > 0 ? 1 : 0,
      clearDiceResult: true,
    );
  }

  void clearDiceResult() {
    if (!_mounted) return;
    if (state.diceResult != null) state = state.copyWith(clearDiceResult: true);
  }

  String? handleHighlightedTerritoryTap(
    Territory territory,
    PhaseType? phaseType,
  ) {
    if (phaseType == PhaseType.attack) {
      // Attack phase: toggle target selection
      if (state.targetTerritory == territory) {
        clearActionTarget();
      } else {
        setActionTarget(territory);
        clearDiceResult();
      }
    } else if (phaseType == PhaseType.fortify) {
      // Move phase: toggle target selection
      if (state.targetTerritory == territory) {
        clearActionTarget();
      } else {
        setActionTarget(territory);
      }
    }
    return null;
  }

  String? handleActionPhaseSelection(
    Territory territory,
    Player player,
    Phase phase,
    PhaseType? phaseType,
  ) {
    final previousSelected = state.selectedTerritory;
    final result = selectTerritoryForAction(territory, player, phase);

    final selectedNewOrigin =
        result.isValid &&
        result.selectedTerritory != null &&
        result.selectedTerritory != previousSelected;

    if (selectedNewOrigin && phaseType == PhaseType.attack) {
      clearDiceResult();
    }

    return (!result.isValid && result.errorMessage != null)
        ? result.errorMessage
        : null;
  }

  void clearAllSelections() {
    clearSelection();
    clearDiceResult();
  }

  String? handleTerritoryTap(Territory territory, GameState gameState) {
    final player = gameState.currentPlayer;
    final phase = gameState.currentPhase;

    if (gameState.isReinforcementPhase) {
      final result = selectReinforcementTarget(territory, player, phase);
      return result.errorMessage;
    }

    if (gameState.isActionPhase) {
      final bool tappedHighlighted =
          state.selectedTerritory != null &&
          state.highlightedTerritories.contains(territory);

      if (tappedHighlighted) {
        return handleHighlightedTerritoryTap(
          territory,
          gameState.currentPhaseType,
        );
      }

      return handleActionPhaseSelection(
        territory,
        player,
        phase,
        gameState.currentPhaseType,
      );
    }

    return null;
  }

  void resetForNewPhase() {
    state = const InteractionState();
  }
}

final gameplayProvider = NotifierProvider<GameplayNotifier, InteractionState>(
  GameplayNotifier.new,
  isAutoDispose: true,
);
