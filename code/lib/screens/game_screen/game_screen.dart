import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/game_state.dart';
import '../../model/map/map.dart';
import '../../model/player/player.dart';

import '../../conquer_ui/old_tv_effect.dart';
import '../../conquer_ui/popup.dart';
import '../../conquer_ui/routes.dart';
import '../new_game_screen/new_game_notifier.dart';

import 'notifiers/map_state.dart';
import 'notifiers/game_state_provider.dart';
import 'notifiers/gameplay_notifier.dart';
import 'notifiers/bot_runner_notifier.dart';

import '../../conquer_ui/map_painter.dart';
import '../../config/game_constants.dart';
import 'game_hud/game_hud.dart';
import 'game_hud/top_panel.dart';
import 'game_hud/sidebar_panel.dart';

class GameView extends ConsumerStatefulWidget {
  const GameView({super.key, required this.config, required this.players});

  final NewGameConfigState config;
  final List<Player> players;

  @override
  ConsumerState<GameView> createState() => _GameViewState();
}

class _GameViewState extends ConsumerState<GameView> {
  late final TransformationController _transformController;
  late final ValueNotifier<Offset> _parallaxOffset;

  final double _parallaxStrength = GameConstants.parallaxStrength;
  bool _gameInitialized = false;
  bool _initializingGame = false;

  @override
  void initState() {
    super.initState();
    _transformController = TransformationController();
    _transformController.value = Matrix4.identity();
    _parallaxOffset = ValueNotifier(Offset.zero);
    _transformController.addListener(_updateParallax);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGame();
    });
  }

  @override
  void didUpdateWidget(covariant GameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config != widget.config ||
        !listEquals(oldWidget.players, widget.players)) {
      _gameInitialized = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeGame();
      });
    }
  }

  Future<void> _initializeGame() async {
    if (_initializingGame) return;
    _initializingGame = true;
    try {
      ref
          .read(gameStateProvider.notifier)
          .initializeGame(
            widget.players,
            mapSeed: widget.config.mapSeed,
            maxTurns: widget.config.numberOfTurns,
          );

      if (mounted) {
        _centerMapOnScreen();
      }

      setState(() {
        _gameInitialized = true;
      });
    } catch (e) {
      if (mounted) {
        showErrorPopup(context, 'Failed to initialize game: $e');
      }
    } finally {
      _initializingGame = false;
    }
  }

  void _centerMapOnScreen() {
    final Size screenSize = MediaQuery.of(context).size;
    const double mapWidth = GameConstants.mapPixelWidth;
    const double mapHeight = GameConstants.mapPixelHeight;

    final double initialScale = (min(
      screenSize.width / mapWidth,
      screenSize.height / mapHeight,
    )).clamp(GameConstants.minZoom, 1.0);

    final double dx = (screenSize.width - mapWidth * initialScale) / 2;
    final double dy = (screenSize.height - mapHeight * initialScale) / 2;
    _transformController.value = Matrix4.translationValues(dx, dy, 0.0)
      ..scaleByDouble(initialScale, initialScale, 1.0, 1.0);
  }

  void _updateParallax() {
    final Matrix4 matrix = _transformController.value;
    final Offset newTranslation = Offset(matrix.row0.w, matrix.row1.w);
    _parallaxOffset.value = newTranslation;
  }

  void _handleTap(TapUpDetails details) {
    final gameState = ref.read(gameStateProvider);
    if (gameState.currentPlayer.isBot) return;

    final Offset scenePoint = _transformController.toScene(
      details.localPosition,
    );

    final mapNotifier = ref.read(mapStateProvider.notifier);
    final territory = mapNotifier.getTerritoryAtPixel(
      Point(scenePoint.dx, scenePoint.dy),
    );

    final gameplayNotifier = ref.read(gameplayProvider.notifier);

    if (territory == null) {
      gameplayNotifier.clearAllSelections();
      return;
    }
    final mapData = ref.read(mapStateProvider);

    if (mapData.map == null) return;

    final error = gameplayNotifier.handleTerritoryTap(territory, gameState);

    if (error != null) {
      _showMessage(error);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    showErrorPopup(context, message);
  }

  @override
  void dispose() {
    _transformController.removeListener(_updateParallax);
    _transformController.dispose();
    _parallaxOffset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mapData = ref.watch(mapStateProvider);
    final gameplayState = ref.watch(gameplayProvider);
    final gameState = ref.watch(gameStateProvider);
    ref.watch(botRunnerProvider);

    ref.listen<GameState>(gameStateProvider, (previous, next) {
      if (next.isGameFinished &&
          (previous == null || !previous.isGameFinished)) {
        final gameOverInfo = next.gameOverInfo!;
        final reason = gameOverInfo.reason == GameOverReason.maxTurnsReached
            ? 'All turns have been completed'
            : 'Last player standing';

        showGameOverPopup(
          context,
          winnerName: gameOverInfo.winner.name,
          winnerAvatarPath: gameOverInfo.winner.avatarPath,
          winnerColor: gameOverInfo.winner.color,
          reason: reason,
        );
      }
    });

    final Set<Territory> interactionHighlights = gameplayState
        .highlightedTerritories
        .toSet();
    if (gameplayState.targetTerritory != null) {
      interactionHighlights.add(gameplayState.targetTerritory!);
    }

    final bool mapReady = _gameInitialized && mapData.map != null;
    return FadeOutOnExit(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final shouldLeave = await showLeaveGamePopup(context);
          if (!shouldLeave || !context.mounted) return;
          Navigator.of(context).popUntil(ModalRoute.withName('/'));
        },
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: ValueListenableBuilder<Offset>(
                  valueListenable: _parallaxOffset,
                  builder: (context, translation, child) {
                    return Transform.translate(
                      offset: Offset(
                        translation.dx * _parallaxStrength,
                        translation.dy * _parallaxStrength,
                      ),
                      child: child,
                    );
                  },
                  child: SizedBox.expand(
                    child: Transform.scale(
                      scale: 1.5,
                      child: Image.asset(
                        'assets/images/map_background.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: mapReady
                    ? GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTapUp: _handleTap,
                        child: InteractiveViewer(
                          transformationController: _transformController,
                          constrained: false,
                          minScale: 0.60,
                          maxScale: 5.0,
                          boundaryMargin: const EdgeInsets.all(double.infinity),
                          alignment: Alignment.topLeft,
                          child: CustomPaint(
                            size: const Size(
                              MapConstants.mapPixelWidth,
                              MapConstants.mapPixelHeight,
                            ),
                            painter: MapPainter(
                              map: mapData.map!,
                              selectedTerritory:
                                  gameplayState.selectedTerritory,
                              secondarySelectedTerritory:
                                  gameState.isActionPhase
                                  ? gameplayState.targetTerritory
                                  : null,
                              adjacentTerritories: interactionHighlights,
                              players: gameState.players,
                            ),
                          ),
                        ),
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
              if (mapReady) const Positioned.fill(child: OldTvEffect()),
              if (mapReady)
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: PhaseTopBar(),
                ),
              if (mapReady && !gameState.currentPlayer.isBot)
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GameHud(),
                ),
              if (mapReady)
                Align(
                  alignment: Alignment.topRight,
                  child: SafeArea(
                    bottom: false,
                    left: false,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16, top: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PlayerSidebar(
                            players: gameState.players,
                            map: mapData.map,
                            currentPlayerId: gameState.currentPlayer.playerId,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (mapReady && !gameState.currentPlayer.isBot)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: SafeArea(child: NextPhaseButton(gameState: gameState)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
