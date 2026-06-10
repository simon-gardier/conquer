import 'player/player.dart';
import 'phases/phase.dart';
import 'phases/phase_reinforcement.dart';
import 'phases/phase_attack.dart';
import 'phases/phase_move.dart';
import 'cards/deck.dart';
import '../../config/game_constants.dart';

enum PhaseType {
  reinforcement(0),
  attack(1),
  fortify(2);

  const PhaseType(this.value);

  final int value;

  static PhaseType? fromIndex(int index) {
    return PhaseType.values.where((p) => p.value == index).firstOrNull;
  }
}

class GameOverInfo {
  const GameOverInfo({required this.winner, required this.reason});

  final Player winner;
  final GameOverReason reason;
}

enum GameOverReason { maxTurnsReached, lastPlayerStanding }

class GameState {
  GameState({
    required this.currentPhaseIndex,
    required this.phases,
    this.isInitialPlacementPhase = false,
    this.placementPhase,
    this.placementRoundsCompleted = 0,
    this.completedTrades = 0,
    required this.players,
    required this.currentPlayerIndex,
    required this.currentTurn,
    required this.maxTurns,
    this.gameOverInfo,
    required this.deck,
  });

  GameState.initial({
    required this.players,
    this.maxTurns = GameConstants.defaultMaxTurns,
  }) : currentPhaseIndex = -1,
       phases = [PhaseReinforcement(), PhaseAttack(), PhaseMove()],
       isInitialPlacementPhase = true,
       placementPhase = PhaseReinforcement(),
       placementRoundsCompleted = 0,
       completedTrades = 0,
       currentPlayerIndex = 0,
       currentTurn = 1,
       gameOverInfo = null,
       deck = const Deck(cards: []);
  final int currentPhaseIndex;
  final List<Phase> phases;
  final bool isInitialPlacementPhase;
  final PhaseReinforcement? placementPhase;
  final int placementRoundsCompleted;
  final int completedTrades;

  final List<Player> players;
  final int currentPlayerIndex;
  final int currentTurn;
  final int maxTurns;
  final GameOverInfo? gameOverInfo;
  final Deck deck;

  Player get currentPlayer => players[currentPlayerIndex];
  int get totalPlayers => players.length;
  bool get isGameOver => currentTurn > maxTurns + 1;
  bool get isGameFinished => gameOverInfo != null;

  Phase get currentPhase {
    if (isInitialPlacementPhase && placementPhase != null) {
      return placementPhase!;
    }
    return phases[currentPhaseIndex];
  }

  int get totalPhases => phases.length;
  bool get isLastPhase => currentPhaseIndex == totalPhases - 1;
  bool get isLastPlayer => currentPlayerIndex == players.length - 1;
  bool get isLastTurn => currentTurn >= maxTurns;

  PhaseType? get currentPhaseType => PhaseType.fromIndex(currentPhaseIndex);

  bool get isReinforcementPhase =>
      isInitialPlacementPhase || currentPhaseType == PhaseType.reinforcement;
  bool get isAttackPhase =>
      !isInitialPlacementPhase && currentPhaseType == PhaseType.attack;
  bool get isFortifyPhase =>
      !isInitialPlacementPhase && currentPhaseType == PhaseType.fortify;
  bool get isActionPhase => isAttackPhase || isFortifyPhase;

  GameState copyWith({
    int? currentPhaseIndex,
    List<Phase>? phases,
    bool? isInitialPlacementPhase,
    PhaseReinforcement? placementPhase,
    int? placementRoundsCompleted,
    int? completedTrades,
    List<Player>? players,
    int? currentPlayerIndex,
    int? currentTurn,
    int? maxTurns,
    GameOverInfo? gameOverInfo,
    Deck? deck,
  }) {
    return GameState(
      currentPhaseIndex: currentPhaseIndex ?? this.currentPhaseIndex,
      phases: phases ?? this.phases,
      isInitialPlacementPhase:
          isInitialPlacementPhase ?? this.isInitialPlacementPhase,
      placementPhase: placementPhase ?? this.placementPhase,
      placementRoundsCompleted:
          placementRoundsCompleted ?? this.placementRoundsCompleted,
      completedTrades: completedTrades ?? this.completedTrades,
      players: players ?? this.players,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      currentTurn: currentTurn ?? this.currentTurn,
      maxTurns: maxTurns ?? this.maxTurns,
      gameOverInfo: gameOverInfo ?? this.gameOverInfo,
      deck: deck ?? this.deck,
    );
  }

  GameState startNormalGame() {
    return copyWith(
      currentPhaseIndex: 0,
      isInitialPlacementPhase: false,
      placementPhase: null,
    );
  }
}
