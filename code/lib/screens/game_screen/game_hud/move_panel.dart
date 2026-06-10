import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/gameplay_notifier.dart';
import '../notifiers/game_state_provider.dart';
import '../../../conquer_ui/popup.dart';
import '../../../conquer_ui/counter.dart';
import '../../../conquer_ui/button.dart';

class MovePanel extends ConsumerWidget {
  const MovePanel({
    super.key,
    required this.maxMoveUnits,
    this.isSmartphone = false,
  });
  final int maxMoveUnits;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameplayState = ref.watch(gameplayProvider);
    final gameplayNotifier = ref.read(gameplayProvider.notifier);

    final origin = gameplayState.selectedTerritory;
    final destination = gameplayState.targetTerritory;

    if (origin == null || destination == null) {
      return const SizedBox.shrink();
    }

    final bool canMove = maxMoveUnits > 0;
    final spacing = isSmartphone ? 10.0 : 16.0;
    final buttonHeight = isSmartphone ? 36.0 : 48.0;
    final textSize = isSmartphone ? 11.0 : 13.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (maxMoveUnits > 1)
          Counter(
            label: 'Units to move',
            value: gameplayState.moveUnits.clamp(1, maxMoveUnits),
            min: 1,
            max: maxMoveUnits,
            onChanged: gameplayNotifier.setMoveUnits,
            isSmartphone: isSmartphone,
          )
        else if (maxMoveUnits == 1)
          Text(
            'Only 1 unit available to move',
            style: TextStyle(fontSize: textSize, color: Colors.white70),
          )
        else
          Text(
            'Need at least 2 units to move',
            style: TextStyle(fontSize: textSize, color: Colors.white70),
          ),
        SizedBox(height: spacing),
        PrimaryButton(
          text: 'Move',
          onPressed: canMove
              ? () => _handleMoveConfirmation(context, ref)
              : () {},
          height: buttonHeight,
        ),
      ],
    );
  }

  void _handleMoveConfirmation(BuildContext context, WidgetRef ref) {
    final gameState = ref.read(gameStateProvider);
    final gameplayNotifier = ref.read(gameplayProvider.notifier);
    final error = gameplayNotifier.executeMove(gameState);
    if (error != null) {
      showErrorPopup(context, error);
    } else {
      gameplayNotifier.cancelSelection();
    }
  }
}
