import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../model/game_state.dart';
import '../../../model/map/map.dart';
import '../../../model/phases/phase.dart';
import '../../../model/player/bot_interface.dart';
import '../../../model/player/player.dart';
import 'gameplay_notifier.dart';
import 'game_state_provider.dart';
import 'map_state.dart';
import '../../../config/game_constants.dart';

final botRunnerProvider = NotifierProvider<BotRunnerNotifier, bool>(
  BotRunnerNotifier.new,
  isAutoDispose: true,
);

class BotRunnerNotifier extends Notifier<bool> {
  @override
  bool build() {
    ref.onDispose(() => _pendingTimer?.cancel());
    return false;
  }

  Timer? _pendingTimer;
  static const _selectionDelay = GameConstants.botSelectionDelay;
  static const _actionDelay = GameConstants.botActionDelay;
  static const _phaseDelay = GameConstants.botPhaseDelay;

  void scheduleBotTurn(GameState state) {
    _pendingTimer?.cancel();
    _pendingTimer = Timer(const Duration(milliseconds: 600), () {
      _runBotTurn(state);
    });
  }

  Future<void> _runBotTurn(GameState state) async {
    final nextState = ref.read(gameStateProvider);
    if (nextState.players.isEmpty) return;
    final player = nextState.currentPlayer;
    final bot = player.botInterface;
    if (bot == null) return;

    final gameplayNotifier = ref.read(gameplayProvider.notifier);
    final mapState = ref.read(mapStateProvider);
    final turnNotifier = ref.read(gameStateProvider.notifier);
    final map = mapState.map;
    if (map == null) return;
    final territories = map.territories;

    if (nextState.isReinforcementPhase) {
      await _handleReinforcementPhase(
        gameplayNotifier,
        bot,
        territories,
        player,
        nextState.currentPhase,
        map,
      );
      await _advancePhase(gameplayNotifier, turnNotifier);
      return;
    }

    // Handle attack phase
    if (nextState.currentPhaseType == PhaseType.attack) {
      bool canContinue = true;
      while (canContinue) {
        final decision = await _handleAttackPhase(
          gameplayNotifier,
          bot,
          player,
          territories,
          nextState.currentPhase,
          map,
        );
        await _delay(_actionDelay);
        canContinue = bot.nextPhaseDecision(decision);
      }
      await _advancePhase(gameplayNotifier, turnNotifier);
      return;
    }

    // Handle move phase
    if (nextState.currentPhaseType == PhaseType.fortify) {
      bool canContinue = true;
      while (canContinue) {
        final decision = await _handleMovePhase(
          gameplayNotifier,
          bot,
          player,
          territories,
          nextState.currentPhase,
          map,
        );
        await _delay(_actionDelay);
        canContinue = bot.nextPhaseDecision(decision);
      }
      await _advancePhase(gameplayNotifier, turnNotifier);
    }
  }

  Future<void> _handleReinforcementPhase(
    GameplayNotifier notifier,
    BotInterface bot,
    List<Territory> territories,
    Player player,
    Phase phase,
    GameMap map,
  ) async {
    while (notifier.getReinforcementsRemaining(phase) > 0) {
      final available = territories
          .where((t) => t.ownerId == player.playerId)
          .toList();
      if (available.isEmpty) break;

      final target = bot.selectTerritory(available, player, map);
      notifier.selectReinforcementTarget(target, player, phase);
      await _delay(_selectionDelay);
      notifier.confirmReinforcement(player, phase);
      await _delay(_actionDelay);
    }
    notifier.clearSelection();
  }

  Future<BotDecision> _handleAttackPhase(
    GameplayNotifier notifier,
    BotInterface bot,
    Player player,
    List<Territory> territories,
    Phase phase,
    GameMap map,
  ) async {
    final owned = territories
        .where((t) => t.ownerId == player.playerId)
        .toList();
    final attackable = owned
        .where(
          (t) =>
              t.units > 1 &&
              t.adjacencies.any((n) => n.ownerId != player.playerId),
        )
        .toList();

    if (attackable.isEmpty) return BotDecision.stopPhase;

    final decision = bot.attackDecision(player, owned, map);
    final selectionResult = notifier.selectTerritoryForAction(
      decision.$1,
      player,
      phase,
    );
    if (!selectionResult.isValid) return BotDecision.stopPhase;

    notifier.clearDiceResult();
    await _delay(_selectionDelay);
    notifier.setDirectActionTarget(decision.$2);
    notifier.setAttackUnits(decision.$3);
    await _delay(_selectionDelay);

    final result = phase.executeAction(
      decision.$1,
      decision.$2,
      player,
      amount: decision.$3,
    );
    notifier.applyDiceResultFromPayload(result.payload);
    if (result.payload != null && result.payload!['cardEarned'] == true) {
      ref.read(gameStateProvider.notifier).drawCardForCurrentPlayer();
    }
    await _delay(_actionDelay);
    notifier.clearSelection();
    return decision.$4;
  }

  Future<BotDecision> _handleMovePhase(
    GameplayNotifier notifier,
    BotInterface bot,
    Player player,
    List<Territory> territories,
    Phase phase,
    GameMap map,
  ) async {
    final owned = territories
        .where((t) => t.ownerId == player.playerId)
        .toList();
    final movable = owned
        .where(
          (t) =>
              t.units > 1 &&
              t.adjacencies.any((n) => n.ownerId == player.playerId),
        )
        .toList();

    if (movable.isEmpty) return BotDecision.stopPhase;

    final decision = bot.moveDecision(player, owned, map);
    final selectionResult = notifier.selectTerritoryForAction(
      decision.$1,
      player,
      phase,
    );
    if (!selectionResult.isValid) return BotDecision.stopPhase;

    await _delay(_selectionDelay);
    notifier.setDirectActionTarget(decision.$2);
    notifier.setMoveUnits(decision.$3);
    await _delay(_selectionDelay);

    phase.executeAction(decision.$1, decision.$2, player, amount: decision.$3);
    await _delay(_actionDelay);
    notifier.clearSelection();
    return decision.$4;
  }

  Future<void> _advancePhase(
    GameplayNotifier notifier,
    GameStateNotifier turnNotifier,
  ) async {
    await _delay(_phaseDelay);
    notifier.clearDiceResult();
    notifier.resetForNewPhase();
    turnNotifier.nextPhase();
  }

  Future<void> _delay(Duration duration) => Future.delayed(duration);
}
