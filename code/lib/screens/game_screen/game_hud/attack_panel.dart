import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/gameplay_notifier.dart';
import '../notifiers/game_state_provider.dart';
import '../../../conquer_ui/popup.dart';
import '../../../conquer_ui/button.dart';
import '../../../conquer_ui/counter.dart';
import '../../../conquer_ui/fonts.dart';
import '../../../conquer_ui/colors.dart';
import 'dice_panel.dart';

class AttackPanel extends ConsumerWidget {
  const AttackPanel({
    super.key,
    required this.maxAttackUnits,
    this.isSmartphone = false,
  });
  final int maxAttackUnits;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(gameplayProvider, (previous, next) {
      if (next.diceResult != null && next.diceResult != previous?.diceResult) {
        final players = ref.read(gameStateProvider).players;
        final attackerId = next.selectedTerritory?.ownerId;
        final defenderId = next.diceResult!.defenderId;

        final attackerPlayer = players
            .where((p) => p.playerId == attackerId)
            .firstOrNull;
        final defenderPlayer = players
            .where((p) => p.playerId == defenderId)
            .firstOrNull;

        final attackerColor = attackerPlayer?.color ?? Colors.white;
        final defenderColor = defenderPlayer?.color ?? Colors.white;
        final attackerName = attackerPlayer?.name ?? 'Attacker';
        final defenderName = defenderPlayer?.name ?? 'Defender';

        showDicePopup(
          context,
          DiceSummary(
            next.diceResult!,
            attackerColor: attackerColor,
            defenderColor: defenderColor,
            attackerName: attackerName,
            defenderName: defenderName,
          ),
        );
      }
    });

    final gameplayState = ref.watch(gameplayProvider);
    final gameplayNotifier = ref.read(gameplayProvider.notifier);

    final attacker = gameplayState.selectedTerritory;
    final defender = gameplayState.targetTerritory;

    if (attacker == null || defender == null) {
      return const SizedBox.shrink();
    }

    final bool canAttack = maxAttackUnits > 0;
    final spacing = isSmartphone ? 10.0 : 16.0;
    final buttonHeight = isSmartphone ? 36.0 : 48.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canAttack)
          Counter(
            label: 'Number of dice',
            value: gameplayState.attackUnits.clamp(1, maxAttackUnits),
            min: 1,
            max: maxAttackUnits,
            onChanged: gameplayNotifier.setAttackUnits,
            isSmartphone: isSmartphone,
          )
        else
          Padding(
            padding: EdgeInsets.only(bottom: spacing),
            child: Text(
              'Not enough units to attack',
              style: ConquerFonts.fieldLabel.copyWith(
                color: ConquerColors.primaryRed,
                fontSize: isSmartphone ? 12 : 16,
              ),
            ),
          ),
        SizedBox(height: spacing),
        PrimaryButton(
          text: 'Attack',
          onPressed: canAttack
              ? () => _handleAttackConfirmation(context, ref)
              : () {},
          height: buttonHeight,
        ),
      ],
    );
  }

  void _handleAttackConfirmation(BuildContext context, WidgetRef ref) {
    final gameState = ref.read(gameStateProvider);
    final gameplayNotifier = ref.read(gameplayProvider.notifier);
    final result = gameplayNotifier.executeAttack(gameState);
    if (result.error != null) {
      showErrorPopup(context, result.error!);
    }
  }
}
