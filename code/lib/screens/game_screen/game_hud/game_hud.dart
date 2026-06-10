import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/game_state_provider.dart';
import '../notifiers/gameplay_notifier.dart';
import '../../../conquer_ui/button.dart';
import '../../../conquer_ui/card.dart';
import 'allocation_controls.dart';
import 'attack_panel.dart';
import 'move_panel.dart';

class GameHud extends ConsumerWidget {
  const GameHud({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameStateProvider);
    final gameplayState = ref.watch(gameplayProvider);

    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;

    final int unitsRemaining = gameState.isReinforcementPhase
        ? ref
              .read(gameplayProvider.notifier)
              .getReinforcementsRemaining(gameState.currentPhase)
        : 0;

    final int maxAttackUnits = gameState.isAttackPhase
        ? gameplayState.maxAttackUnits
        : 0;
    final int maxMoveUnits = gameState.isFortifyPhase
        ? gameplayState.maxMoveUnits
        : 0;

    final bool hasSelection = gameplayState.selectedTerritory != null;
    final bool hasTarget = gameplayState.targetTerritory != null;
    final bool hasBothTerritories = hasSelection && hasTarget;

    final bool shouldShowHud =
        (hasSelection &&
            !gameState.isAttackPhase &&
            !gameState.isFortifyPhase) ||
        (gameState.isAttackPhase && hasBothTerritories) ||
        (gameState.isFortifyPhase && hasBothTerritories);

    if (!shouldShowHud) {
      return const SizedBox.shrink();
    }

    final gameplayNotifier = ref.read(gameplayProvider.notifier);
    final cardMargin = isSmartphone ? 10.0 : 16.0;
    final closeButtonSize = isSmartphone ? 28.0 : 36.0;
    final closeIconSize = isSmartphone ? 14.0 : 18.0;

    return Center(
      child: IntrinsicWidth(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ConquerCard(
              margin: EdgeInsets.all(cardMargin),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (gameState.isInitialPlacementPhase)
                    PlacementControls(
                      unitsRemaining: unitsRemaining,
                      isSmartphone: isSmartphone,
                    ),
                  if (!gameState.isInitialPlacementPhase &&
                      gameState.isReinforcementPhase)
                    ReinforcementControls(
                      unitsRemaining: unitsRemaining,
                      isSmartphone: isSmartphone,
                    ),
                  if (gameState.isAttackPhase)
                    AttackPanel(
                      maxAttackUnits: maxAttackUnits,
                      isSmartphone: isSmartphone,
                    ),
                  if (gameState.isFortifyPhase)
                    MovePanel(
                      maxMoveUnits: maxMoveUnits,
                      isSmartphone: isSmartphone,
                    ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: ErrorButton(
                onPressed: () => gameplayNotifier.cancelSelection(),
                width: closeButtonSize,
                height: closeButtonSize,
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: closeIconSize,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
