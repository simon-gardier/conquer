import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../model/cards/cards.dart' as game_cards;
import '../../../model/phases/phase.dart';
import '../../../model/phases/phase_reinforcement.dart';
import '../../../model/player/player.dart';
import 'game_state_provider.dart';
import 'gameplay_notifier.dart';

typedef CardTradeEvaluation = ({bool isValid, int bonusUnits, String? message});

class PlayerPanelState {
  const PlayerPanelState({
    this.selectedCardIds = const <int>{},
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final Set<int> selectedCardIds;
  final String? feedbackMessage;
  final bool feedbackIsError;

  PlayerPanelState copyWith({
    Set<int>? selectedCardIds,
    bool? feedbackIsError,
    String? feedbackMessage,
    bool resetFeedback = false,
  }) {
    final Set<int> nextSelection;
    if (selectedCardIds != null) {
      nextSelection = Set<int>.unmodifiable(selectedCardIds);
    } else {
      nextSelection = this.selectedCardIds;
    }
    return PlayerPanelState(
      selectedCardIds: nextSelection,
      feedbackMessage: resetFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
    );
  }
}

class PlayerPanelNotifier extends Notifier<PlayerPanelState> {
  @override
  PlayerPanelState build() => const PlayerPanelState();

  void resetSelection() {
    state = state.copyWith(selectedCardIds: const <int>{}, resetFeedback: true);
  }

  void toggleCardSelection(int cardId) {
    final Set<int> updated = HashSet<int>.from(state.selectedCardIds);
    if (!updated.add(cardId)) {
      updated.remove(cardId);
    }
    state = state.copyWith(selectedCardIds: updated, resetFeedback: true);
  }

  bool canTrade(Player player) {
    final gameState = ref.read(gameStateProvider);
    final bool isReinforcementPhase =
        !gameState.isInitialPlacementPhase && gameState.isReinforcementPhase;
    return isReinforcementPhase &&
        player.playerId == gameState.currentPlayer.playerId;
  }

  List<game_cards.Card> extractCardsByIds(
    Player player,
    Set<int> selectedCardIds,
  ) {
    if (selectedCardIds.isEmpty) {
      return const [];
    }
    return player.cards
        .where((card) => selectedCardIds.contains(card.idCard))
        .toList(growable: false);
  }

  CardTradeEvaluation evaluateSelection(Player player) {
    final cards = extractCardsByIds(player, state.selectedCardIds);
    return evaluateSelectedCards(cards);
  }

  CardTradeEvaluation evaluateSelectedCards(List<game_cards.Card> cards) {
    if (cards.length != 3) {
      return (isValid: false, bonusUnits: 0, message: null);
    }

    final Set<int> types = cards.map((card) => card.type).toSet();

    final gameState = ref.read(gameStateProvider);
    final int nextTradeBonus = 5 + (gameState.completedTrades * 2);

    if ((types.length == 1) || (types.length == 3)) {
      return (
        isValid: true,
        bonusUnits: nextTradeBonus,
        message: '+$nextTradeBonus units on confirmation.',
      );
    }

    return (
      isValid: false,
      bonusUnits: 0,
      message: 'Combine three identicals cards or one of each type.',
    );
  }

  int finalizeTrade(Player player, List<game_cards.Card> cards) {
    final CardTradeEvaluation evaluation = evaluateSelectedCards(cards);
    if (!evaluation.isValid) {
      return 0;
    }
    final Set<int> tradeIds = cards.map((card) => card.idCard).toSet();
    player.removeCardsByIds(tradeIds);

    ref.read(gameStateProvider.notifier).returnCardsToDeck(cards);

    ref.read(gameStateProvider.notifier).incrementCompletedTrades();

    return evaluation.bonusUnits;
  }

  void attemptTrade() {
    final gameState = ref.read(gameStateProvider);
    if (gameState.players.isEmpty) {
      return;
    }
    final currentPlayer = gameState.currentPlayer;
    if (gameState.isInitialPlacementPhase || gameState.currentPhaseIndex != 0) {
      state = state.copyWith(
        feedbackMessage:
            'Trades are only allowed during the reinforcement phase.',
        feedbackIsError: true,
      );
      return;
    }

    final List<game_cards.Card> selectedCards = extractCardsByIds(
      currentPlayer,
      state.selectedCardIds,
    );
    final CardTradeEvaluation evaluation = evaluateSelectedCards(selectedCards);

    if (!evaluation.isValid) {
      state = state.copyWith(
        feedbackMessage: evaluation.message,
        feedbackIsError: true,
      );
      return;
    }

    final Phase phase = gameState.currentPhase;
    if (phase is! PhaseReinforcement) {
      state = state.copyWith(
        feedbackMessage: 'Only the reinforcement phase accepts card trades.',
        feedbackIsError: true,
      );
      return;
    }

    final int awardedBonus = finalizeTrade(currentPlayer, selectedCards);

    final gameplayNotifier = ref.read(gameplayProvider.notifier);
    final bool applied = gameplayNotifier.applyTradeReinforcements(
      awardedBonus,
      phase,
    );
    if (!applied) {
      state = state.copyWith(
        feedbackMessage: 'Unable to apply the trade bonus.',
        feedbackIsError: true,
      );
      return;
    }

    state = state.copyWith(
      selectedCardIds: <int>{},
      feedbackMessage: '+$awardedBonus added!',
      feedbackIsError: false,
    );
  }
}

final playerPanelProvider =
    NotifierProvider<PlayerPanelNotifier, PlayerPanelState>(
      PlayerPanelNotifier.new,
      isAutoDispose: true,
    );
