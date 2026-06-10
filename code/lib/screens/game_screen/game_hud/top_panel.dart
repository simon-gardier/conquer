import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../model/game_state.dart';
import '../../../model/player/player.dart';
import '../notifiers/game_state_provider.dart';
import '../notifiers/gameplay_notifier.dart';
import '../notifiers/player_panel_notifier.dart';
import '../player_cards_panel.dart';
import '../../../conquer_ui/button.dart';
import '../../../conquer_ui/card.dart';
import '../../../conquer_ui/fonts.dart';
import '../../../conquer_ui/colors.dart';
import '../../../conquer_ui/phase_info.dart';
import '../../../conquer_ui/popup.dart';

class PhaseTopBar extends ConsumerWidget {
  const PhaseTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameStateProvider);
    final player = gameState.currentPlayer;

    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;
    final buttonSize = isSmartphone ? 32.0 : 40.0;
    final settingsLeft = isSmartphone ? 50.0 : 60.0;

    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            left: 12,
            top: 4,
            child: _HelpButton(gameState: gameState, size: buttonSize),
          ),
          Positioned(
            left: settingsLeft,
            top: 4,
            child: _SettingsButton(size: buttonSize),
          ),
          Center(
            child: ConquerCard(
              margin: EdgeInsets.symmetric(
                horizontal: isSmartphone ? 8 : 12,
                vertical: isSmartphone ? 2 : 4,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isSmartphone ? 10 : 16,
                vertical: isSmartphone ? 4 : 8,
              ),
              borderRadius: isSmartphone ? 8 : 12,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _PlayerInfo(player: player, isSmartphone: isSmartphone),
                  SizedBox(width: isSmartphone ? 10 : 16),
                  if (!gameState.isInitialPlacementPhase)
                    _PhaseProgressBar(
                      gameState: gameState,
                      isSmartphone: isSmartphone,
                    )
                  else
                    _InitialPlacementInfo(
                      gameState: gameState,
                      isSmartphone: isSmartphone,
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

class _HelpButton extends StatelessWidget {
  const _HelpButton({required this.gameState, this.size = 40.0});
  final GameState gameState;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isSmall = size < 40;
    return SizedBox(
      width: size,
      height: size,
      child: TextButton(
        onPressed: () =>
            showHelpPopup(context, _HelpContent(gameState: gameState)),
        style: TextButton.styleFrom(
          backgroundColor: Colors.black,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(isSmall ? 6 : 8),
            side: const BorderSide(color: Colors.white24),
          ),
        ),
        child: Text(
          '?',
          style: isSmall ? ConquerFonts.button : ConquerFonts.buttonLarge,
        ),
      ),
    );
  }
}

class _HelpContent extends StatelessWidget {
  const _HelpContent({required this.gameState});
  final GameState gameState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'About current phase (${PhaseInfo.getName(gameState)})',
          style: ConquerFonts.sectionTitle.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          PhaseInfo.getTooltip(gameState),
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const Divider(color: Colors.white24, height: 24),
        Text(
          'General rules and tips',
          style: ConquerFonts.sectionTitle.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 12),
        const Text(
          'Conquer is a strategy game where you must conquer an unkown planet before your opponents. Your goal is to dominate the map by conquering all territories.',
          style: TextStyle(color: Colors.white, fontSize: 13),
        ),
        const SizedBox(height: 16),
        _buildRuleTile(
          icon: Icons.touch_app,
          text:
              'Interaction with the game is made by clicking the map itself (You can zoom/move it arround)',
        ),
        _buildRuleTile(
          icon: Icons.casino,
          text:
              'When you attack, you can throw up to 3 dice min(territory_units, 3). The defender throws up to 2 dice. Dice are sorted in descending order. Each die higher than the opponent\'s makes them lose 1 unit.',
        ),
        _buildRuleTile(
          icon: Icons.military_tech,
          text:
              'When you win a territory, one unit of the attacking territory is moved to the conquered territory.',
        ),
        _buildRuleTileWithIcon(
          icon: Icons.style,
          textBefore:
              'Win a territory to earn a card (max 1 per turn). Cards are visible by clicking ',
          inlineIcon: Icons.style,
          textAfter: ' in the HUD.',
        ),
        _buildRuleTile(
          icon: Icons.swap_horiz,
          text: 'Trade 3 cards to get a reinforcement bonus.',
        ),
        _buildRuleTile(
          icon: Icons.public,
          text: 'Conquer a continent to get a reinforcement bonus.',
        ),
        _buildRuleTile(
          icon: Icons.flag,
          text:
              'The game ends when a player conquers all territories or when the maximum number of turns is reached.',
        ),
      ],
    );
  }

  Widget _buildRuleTile({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: ConquerColors.primaryGreen.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: ConquerColors.primaryGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleTileWithIcon({
    required IconData icon,
    required String textBefore,
    required IconData inlineIcon,
    required String textAfter,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: ConquerColors.primaryGreen.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: ConquerColors.primaryGreen),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.4,
                ),
                children: [
                  TextSpan(text: textBefore),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(inlineIcon, size: 16, color: Colors.white),
                  ),
                  TextSpan(text: textAfter),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({this.size = 40.0});
  final double size;

  @override
  Widget build(BuildContext context) {
    final isSmall = size < 40;
    return SizedBox(
      width: size,
      height: size,
      child: TextButton(
        onPressed: () => showSettingsPopup(context),
        style: TextButton.styleFrom(
          backgroundColor: Colors.black,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(isSmall ? 6 : 8),
            side: const BorderSide(color: Colors.white24),
          ),
        ),
        child: Icon(
          Icons.settings,
          color: Colors.white,
          size: isSmall ? 16 : 20,
        ),
      ),
    );
  }
}

class _PlayerInfo extends ConsumerWidget {
  const _PlayerInfo({required this.player, this.isSmartphone = false});
  final Player player;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (player.isBot) {
      return _PlayerAvatar(player: player, isSmartphone: isSmartphone);
    }

    return Container(
      padding: EdgeInsets.only(
        left: isSmartphone ? 2 : 4,
        right: isSmartphone ? 8 : 12,
        top: isSmartphone ? 2 : 4,
        bottom: isSmartphone ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PlayerAvatar(player: player, isSmartphone: isSmartphone),
          SizedBox(width: isSmartphone ? 4 : 8),
          GestureDetector(
            onTap: () {
              final notifier = ref.read(playerPanelProvider.notifier);
              notifier.resetSelection();
              showCardsPopup(context, const PlayerCardsPanel(), player.name);
            },
            child: Icon(
              Icons.style,
              color: Colors.white,
              size: isSmartphone ? 16 : 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  const _PlayerAvatar({required this.player, this.isSmartphone = false});
  final Player player;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context) {
    final radius = isSmartphone ? 14.0 : 20.0;
    final borderWidth = isSmartphone ? 2.0 : 3.0;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: player.color, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: player.color.withValues(alpha: 0.4),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(player.avatarPath),
      ),
    );
  }
}

class _InitialPlacementInfo extends ConsumerWidget {
  const _InitialPlacementInfo({
    required this.gameState,
    this.isSmartphone = false,
  });
  final GameState gameState;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(gameplayProvider);
    final remaining = ref
        .read(gameplayProvider.notifier)
        .getReinforcementsRemaining(gameState.currentPhase);
    final totalunits = ref
        .read(gameplayProvider.notifier)
        .getGivenReinforcements(gameState.currentPhase);

    return Text(
      'Initial Placement (${totalunits - remaining}/$totalunits)',
      style: ConquerFonts.sectionTitle.copyWith(
        fontSize: isSmartphone ? 10 : 14,
        color: Colors.white,
      ),
    );
  }
}

class _PhaseProgressBar extends StatelessWidget {
  const _PhaseProgressBar({required this.gameState, this.isSmartphone = false});
  final GameState gameState;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context) {
    if (gameState.isInitialPlacementPhase) {
      return _buildProgressSegments(['Placement'], 0);
    }

    final currentIndex = gameState.currentPhaseIndex;
    return _buildProgressSegments(PhaseInfo.normalPhaseNames, currentIndex);
  }

  Widget _buildProgressSegments(List<String> phases, int currentIndex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(phases.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Container(
            width: isSmartphone ? 8 : 12,
            height: 2,
            color: Colors.white24,
          );
        }

        final phaseIndex = index ~/ 2;
        final isCompleted = phaseIndex < currentIndex;
        final isCurrent = phaseIndex == currentIndex;

        return _PhaseSegment(
          label: phases[phaseIndex],
          isCompleted: isCompleted,
          isCurrent: isCurrent,
          isSmartphone: isSmartphone,
        );
      }),
    );
  }
}

class _PhaseSegment extends ConsumerWidget {
  const _PhaseSegment({
    required this.label,
    required this.isCompleted,
    required this.isCurrent,
    this.isSmartphone = false,
  });
  final String label;
  final bool isCompleted;
  final bool isCurrent;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Color backgroundColor;
    final Color textColor;
    final Color borderColor;

    if (isCompleted) {
      backgroundColor = ConquerColors.primaryGreen;
      textColor = Colors.white;
      borderColor = Colors.white.withValues(alpha: 0.3);
    } else if (isCurrent) {
      backgroundColor = ConquerColors.black;
      textColor = Colors.white;
      borderColor = Colors.white;
    } else {
      backgroundColor = ConquerColors.black;
      textColor = Colors.white.withValues(alpha: 0.6);
      borderColor = Colors.white.withValues(alpha: 0.3);
    }

    String displayLabel = label;
    if (label == 'Reinforce' && isCurrent) {
      ref.watch(gameplayProvider);
      final gameState = ref.read(gameStateProvider);
      final remaining = ref
          .read(gameplayProvider.notifier)
          .getReinforcementsRemaining(gameState.currentPhase);
      final totalunits = ref
          .read(gameplayProvider.notifier)
          .getGivenReinforcements(gameState.currentPhase);
      displayLabel = '$label (${totalunits - remaining}/$totalunits)';
    }

    final fontSize = isSmartphone ? 9.0 : 11.0;
    final iconSize = isSmartphone ? 10.0 : 14.0;
    final hPadding = isSmartphone ? 6.0 : 10.0;
    final vPadding = isSmartphone ? 2.0 : 4.0;
    final borderRadius = isSmartphone ? 6.0 : 8.0;
    final borderWidth = isCurrent
        ? (isSmartphone ? 2.0 : 3.0)
        : (isSmartphone ? 1.0 : 2.0);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isCompleted) ...[
          Icon(Icons.check_circle, size: iconSize, color: Colors.white),
          SizedBox(width: isSmartphone ? 2 : 4),
        ],
        Text(
          displayLabel,
          style: ConquerFonts.sectionTitle.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ],
    );

    return Container(
      margin: EdgeInsets.all(isSmartphone ? 1 : 2),
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: content,
    );
  }
}

class NextPhaseButton extends ConsumerWidget {
  const NextPhaseButton({super.key, required this.gameState});
  final GameState gameState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ConquerNextButton(
      label: PhaseInfo.getNextButtonLabel(gameState),
      onPressed: () => _handleNextPhase(context, ref),
    );
  }

  void _handleNextPhase(BuildContext context, WidgetRef ref) {
    final gameplayNotifier = ref.read(gameplayProvider.notifier);
    final turnNotifier = ref.read(gameStateProvider.notifier);
    final currentGameState = ref.read(gameStateProvider);

    final error = gameplayNotifier.tryAdvancePhase(
      currentGameState,
      turnNotifier,
    );
    if (error != null) {
      showErrorPopup(context, error);
    }
  }
}

class _ConquerNextButton extends StatelessWidget {
  const _ConquerNextButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;
    final iconSize = isSmartphone ? 18.0 : 24.0;
    final spacing = isSmartphone ? 6.0 : 12.0;
    final buttonHeight = isSmartphone ? 40.0 : 60.0;
    final textStyle = isSmartphone
        ? ConquerFonts.button.copyWith(fontSize: 12)
        : ConquerFonts.button;

    return PrimaryButton(
      onPressed: onPressed,
      height: buttonHeight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label.toUpperCase(), style: textStyle),
          SizedBox(width: spacing),
          Icon(Icons.skip_next, size: iconSize, color: Colors.white),
        ],
      ),
    );
  }
}
