import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'notifiers/player_panel_notifier.dart';
import 'notifiers/game_state_provider.dart';
import '../../conquer_ui/button.dart';
import '../../conquer_ui/fonts.dart';
import '../../conquer_ui/colors.dart';

class PlayerCardsPanel extends ConsumerWidget {
  const PlayerCardsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panelState = ref.watch(playerPanelProvider);
    final gameState = ref.watch(gameStateProvider);
    final panelNotifier = ref.read(playerPanelProvider.notifier);

    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;

    if (gameState.players.isEmpty) {
      return const SizedBox.shrink();
    }

    final player = gameState.currentPlayer;

    final CardTradeEvaluation evaluation = panelNotifier.evaluateSelection(
      player,
    );
    final bool canTradeNow = panelNotifier.canTrade(player);
    final bool enableTrade = canTradeNow && evaluation.isValid;
    panelNotifier.extractCardsByIds(player, panelState.selectedCardIds);

    final spacing = isSmartphone ? 8.0 : 12.0;
    final buttonHeight = isSmartphone ? 40.0 : 50.0;
    final totalHeight = isSmartphone ? 220.0 : 300.0;
    final labelStyle = isSmartphone
        ? ConquerFonts.labelSmall.copyWith(color: Colors.white70, fontSize: 10)
        : ConquerFonts.labelSmall.copyWith(color: Colors.white70);

    return SizedBox(
      height: totalHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            canTradeNow
                ? 'Select three matching cards or one of each type.'
                : 'Trades will be available during your reinforcement phase.',
            style: labelStyle,
          ),
          SizedBox(height: spacing),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (player.cards.isEmpty)
                    Center(
                      child: Text('No cards collected yet.', style: labelStyle),
                    )
                  else
                    Wrap(
                      spacing: isSmartphone ? 4 : 8,
                      runSpacing: isSmartphone ? 4 : 8,
                      children: player.cards.map((card) {
                        final bool selected = panelState.selectedCardIds
                            .contains(card.idCard);
                        return FilterChip(
                          label: Text('${card.name} (T${card.type})'),
                          labelStyle: isSmartphone
                              ? ConquerFonts.labelTiny.copyWith(fontSize: 9)
                              : ConquerFonts.labelTiny,
                          selected: selected,
                          onSelected: (_) =>
                              panelNotifier.toggleCardSelection(card.idCard),
                          backgroundColor: ConquerColors.black,
                          selectedColor: ConquerColors.primaryOrange.withValues(
                            alpha: 0.5,
                          ),
                          checkmarkColor: ConquerColors.primaryOrange,
                          side: BorderSide(
                            color: selected
                                ? ConquerColors.primaryOrange
                                : Colors.white24,
                          ),
                          visualDensity: isSmartphone
                              ? VisualDensity.compact
                              : null,
                          padding: isSmartphone
                              ? const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 0,
                                )
                              : null,
                        );
                      }).toList(),
                    ),
                  if (evaluation.message != null &&
                      evaluation.message!.isNotEmpty) ...[
                    SizedBox(height: spacing),
                    Text(
                      evaluation.message!,
                      style:
                          (isSmartphone
                                  ? ConquerFonts.labelSmall.copyWith(
                                      fontSize: 10,
                                    )
                                  : ConquerFonts.labelSmall)
                              .copyWith(
                                color: evaluation.isValid
                                    ? ConquerColors.primaryGreen
                                    : ConquerColors.primaryRed,
                              ),
                    ),
                  ],
                  if (panelState.feedbackMessage != null) ...[
                    SizedBox(height: isSmartphone ? 4 : 6),
                    Text(
                      panelState.feedbackMessage!,
                      style:
                          (isSmartphone
                                  ? ConquerFonts.labelSmall.copyWith(
                                      fontSize: 10,
                                    )
                                  : ConquerFonts.labelSmall)
                              .copyWith(
                                color: panelState.feedbackIsError
                                    ? ConquerColors.primaryRed
                                    : ConquerColors.primaryGreen,
                              ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: spacing),
          Opacity(
            opacity: enableTrade ? 1.0 : 0.5,
            child: PrimaryButton(
              onPressed: enableTrade ? panelNotifier.attemptTrade : () {},
              height: buttonHeight,
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.loop,
                    color: Colors.white,
                    size: isSmartphone ? 16 : 20,
                  ),
                  SizedBox(width: isSmartphone ? 4 : 8),
                  Text(
                    'TRADE CARDS',
                    style: isSmartphone
                        ? ConquerFonts.buttonSmall.copyWith(fontSize: 11)
                        : ConquerFonts.buttonSmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
