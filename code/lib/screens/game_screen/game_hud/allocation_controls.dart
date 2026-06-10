import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/gameplay_notifier.dart';
import '../notifiers/game_state_provider.dart';
import '../../../conquer_ui/popup.dart';
import '../../../conquer_ui/counter.dart';
import '../../../conquer_ui/button.dart';

class AddUnits extends ConsumerWidget {
  const AddUnits({
    super.key,
    required this.title,
    required this.description,
    required this.unitsRemaining,
    required this.actionLabelBuilder,
    required this.onConfirm,
    this.isSmartphone = false,
  });
  final String title;
  final String description;
  final int unitsRemaining;
  final String Function(int allocation) actionLabelBuilder;
  final void Function(BuildContext context, WidgetRef ref) onConfirm;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameplayState = ref.watch(gameplayProvider);
    final gameplayNotifier = ref.read(gameplayProvider.notifier);

    final territory = gameplayState.selectedTerritory;
    final bool hasSelection = territory != null;
    final int allocation = unitsRemaining > 0
        ? max(1, min(gameplayState.allocationSelection, unitsRemaining))
        : 0;

    final spacing = isSmartphone ? 8.0 : 12.0;
    final buttonHeight = isSmartphone ? 36.0 : 48.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hasSelection)
          Text(description, style: TextStyle(fontSize: isSmartphone ? 11 : 13))
        else ...[
          SizedBox(height: spacing),
          ...[
            Counter(
              label: 'Units to add',
              value: allocation,
              min: 1,
              max: unitsRemaining,
              onChanged: gameplayNotifier.setAllocationAmount,
              showTotal: true,
              isSmartphone: isSmartphone,
            ),
          ],
          SizedBox(height: spacing),
          _ActionButtons(
            hasSelection: hasSelection,
            canConfirm: hasSelection && unitsRemaining > 0,
            confirmLabel: unitsRemaining > 0
                ? actionLabelBuilder(allocation)
                : 'No units left',
            onCancel: () => gameplayNotifier.cancelSelection(),
            onConfirm: () => onConfirm(context, ref),
            buttonHeight: buttonHeight,
          ),
        ],
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.hasSelection,
    required this.canConfirm,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
    this.buttonHeight = 48.0,
  });
  final bool hasSelection;
  final bool canConfirm;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final double buttonHeight;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      text: confirmLabel,
      onPressed: canConfirm ? onConfirm : () {},
      height: buttonHeight,
    );
  }
}

void _handleConfirmAllocation(
  BuildContext context,
  WidgetRef ref,
  String fallbackError,
) {
  final gameState = ref.read(gameStateProvider);
  final gameplayNotifier = ref.read(gameplayProvider.notifier);
  final result = gameplayNotifier.confirmReinforcement(
    gameState.currentPlayer,
    gameState.currentPhase,
  );

  if (result.message != null) {
    showErrorPopup(context, result.message!);
  } else if (!result.success) {
    showErrorPopup(context, fallbackError);
  } else {
    gameplayNotifier.cancelSelection();
  }
}

class PlacementControls extends ConsumerWidget {
  const PlacementControls({
    super.key,
    required this.unitsRemaining,
    this.isSmartphone = false,
  });
  final int unitsRemaining;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AddUnits(
      title: 'Placement Selection',
      description:
          'Tap one of your territories to choose where to place units.',
      unitsRemaining: unitsRemaining,
      actionLabelBuilder: (allocation) => 'Add +$allocation',
      onConfirm: (ctx, ref) =>
          _handleConfirmAllocation(ctx, ref, 'Unable to place units'),
      isSmartphone: isSmartphone,
    );
  }
}

class ReinforcementControls extends ConsumerWidget {
  const ReinforcementControls({
    super.key,
    required this.unitsRemaining,
    this.isSmartphone = false,
  });
  final int unitsRemaining;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AddUnits(
      title: 'Reinforcement Selection',
      description: 'Tap one of your territories to choose where to reinforce.',
      unitsRemaining: unitsRemaining,
      actionLabelBuilder: (allocation) => 'Reinforce +$allocation',
      onConfirm: (ctx, ref) => _handleConfirmAllocation(
        ctx,
        ref,
        'Unable to reinforce this territory',
      ),
      isSmartphone: isSmartphone,
    );
  }
}
