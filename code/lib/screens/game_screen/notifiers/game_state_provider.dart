import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../model/game_state.dart';
import '../../../model/map/map.dart';
import '../../../model/player/player.dart';
import '../../../model/phases/phase_reinforcement.dart';
import '../../../model/cards/deck.dart';
import '../../../model/cards/cards.dart';
import '../../new_game_screen/new_game_notifier.dart';
import 'map_state.dart';

class GameStateNotifier extends Notifier<GameState> {
  @override
  GameState build() => GameState(
    currentPhaseIndex: -1,
    phases: [],
    players: [],
    currentPlayerIndex: 0,
    currentTurn: 1,
    maxTurns: 10,
    deck: const Deck(cards: []),
  );

  void initializeGame(
    List<Player> players, {
    int? mapSeed,
    required int maxTurns,
  }) {
    state = GameState.initial(players: players, maxTurns: maxTurns);

    final config = NewGameConfigState(
      totalPlayers: players.length,
      humanCount: players.where((p) => !p.isBot).length,
      mapSeed: mapSeed ?? DateTime.now().millisecondsSinceEpoch,
    );
    ref
        .read(mapStateProvider.notifier)
        .generateMap(players: players, config: config);
    if (state.isInitialPlacementPhase) {
      final firstAlive = _getNextAlivePlayerIndex(0);
      if (firstAlive != null) {
        state = state.copyWith(currentPlayerIndex: firstAlive);
      }
      state.placementPhase?.initialize(
        state.players[state.currentPlayerIndex],
        ref.read(mapStateProvider).map?.territories ?? [],
        ref.read(mapStateProvider).map?.continents ?? [],
      );
    }
    _initDeck();
  }

  Future<void> _initDeck() async {
    final newDeck = await Deck.load();
    state = state.copyWith(deck: newDeck);
  }

  void nextPhase() {
    if (state.isGameFinished) return;

    if (state.isInitialPlacementPhase) {
      _advanceInitialPlacement();
    } else {
      _advanceNormalPhase();
    }
  }

  void _advanceInitialPlacement() {
    final nextPlayerIndex = _getNextAlivePlayerIndex(
      state.currentPlayerIndex + 1,
    );

    if (nextPlayerIndex == null ||
        nextPlayerIndex <= state.currentPlayerIndex) {
      final newRoundsCompleted = state.placementRoundsCompleted + 1;

      // After 1 round of initial placement, transition to normal game
      if (newRoundsCompleted >= 1) {
        final firstAlive = _getNextAlivePlayerIndex(0);
        state = state.startNormalGame().copyWith(
          currentPlayerIndex: firstAlive,
        );
        _checkGameOver();
        return;
      }

      final firstAlive = _getNextAlivePlayerIndex(0);
      if (firstAlive == null) return;

      state = state.copyWith(
        currentPlayerIndex: firstAlive,
        placementPhase: PhaseReinforcement(),
        placementRoundsCompleted: newRoundsCompleted,
      );
    } else {
      state = state.copyWith(
        currentPlayerIndex: nextPlayerIndex,
        placementPhase: PhaseReinforcement(),
      );
    }
  }

  void _advanceNormalPhase() {
    if (state.isLastPhase) {
      final nextPlayerIndex = _getNextAlivePlayerIndex(
        state.currentPlayerIndex + 1,
      );

      if (nextPlayerIndex == null) {
        return;
      }

      if (nextPlayerIndex <= state.currentPlayerIndex) {
        final newTurn = state.currentTurn + 1;

        if (newTurn > state.maxTurns) {
          _endGameMaxTurns();
          return;
        }

        state = state.copyWith(
          currentTurn: newTurn,
          currentPlayerIndex: nextPlayerIndex,
          currentPhaseIndex: 0,
        );
      } else {
        state = state.copyWith(
          currentPlayerIndex: nextPlayerIndex,
          currentPhaseIndex: 0,
        );
      }

      _checkGameOver();
    } else {
      state = state.copyWith(currentPhaseIndex: state.currentPhaseIndex + 1);
    }
  }

  int? _getNextAlivePlayerIndex(int startIndex) {
    final map = ref.read(mapStateProvider).map;
    if (map == null) return startIndex < state.players.length ? startIndex : 0;

    final playerCount = state.players.length;
    for (int i = startIndex; i < playerCount; i++) {
      if (_playerHasTerritories(i, map)) {
        return i;
      }
    }
    for (int i = 0; i < startIndex && i < playerCount; i++) {
      if (_playerHasTerritories(i, map)) {
        return i;
      }
    }

    return null;
  }

  bool _playerHasTerritories(int playerIndex, GameMap map) {
    final playerId = state.players[playerIndex].playerId;
    return map.territories.any((t) => t.ownerId == playerId);
  }

  int _countPlayerTerritories(int playerId, GameMap map) {
    return map.territories.where((t) => t.ownerId == playerId).length;
  }

  void _checkGameOver() {
    final map = ref.read(mapStateProvider).map;
    if (map == null) return;

    final alivePlayers = state.players.where((p) {
      return map.territories.any((t) => t.ownerId == p.playerId);
    }).toList();

    if (alivePlayers.length == 1) {
      state = state.copyWith(
        gameOverInfo: GameOverInfo(
          winner: alivePlayers.first,
          reason: GameOverReason.lastPlayerStanding,
        ),
      );
    }
  }

  void _endGameMaxTurns() {
    final map = ref.read(mapStateProvider).map;
    if (map == null) return;

    Player? winner;
    int maxTerritories = -1;

    for (final player in state.players) {
      final count = _countPlayerTerritories(player.playerId, map);
      if (count > maxTerritories) {
        maxTerritories = count;
        winner = player;
      }
    }

    if (winner != null) {
      state = state.copyWith(
        currentTurn: state.maxTurns + 1,
        gameOverInfo: GameOverInfo(
          winner: winner,
          reason: GameOverReason.maxTurnsReached,
        ),
      );
    }
  }

  void incrementCompletedTrades() {
    state = state.copyWith(completedTrades: state.completedTrades + 1);
  }

  void drawCardForCurrentPlayer() {
    if (state.deck.isEmpty) return;
    final result = state.deck.draw();
    final card = result.card;
    final newDeck = result.newDeck;

    final currentPlayer = state.currentPlayer;
    currentPlayer.addCard(card);

    state = state.copyWith(deck: newDeck);
  }

  void returnCardsToDeck(List<Card> cardsToReturn) {
    Deck newDeck = state.deck;
    for (final card in cardsToReturn) {
      newDeck = newDeck.add(card);
    }
    state = state.copyWith(deck: newDeck);
  }
}

final gameStateProvider = NotifierProvider<GameStateNotifier, GameState>(
  GameStateNotifier.new,
  isAutoDispose: true,
);
