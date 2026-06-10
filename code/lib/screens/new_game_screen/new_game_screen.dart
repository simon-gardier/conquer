import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'new_game_notifier.dart';
import '../../conquer_ui/colors.dart';
import '../../conquer_ui/button.dart';
import '../../conquer_ui/config_card.dart';
import '../../conquer_ui/scrollable_screen.dart';
import '../../conquer_ui/popup.dart';
import '../../conquer_ui/fonts.dart';
import '../../conquer_ui/counter.dart';
import '../../conquer_ui/old_tv_effect.dart';
import '../../conquer_ui/avatar_picker.dart';
import '../../conquer_ui/editable_avatar.dart';
import '../../model/player/bot_interface.dart';
import '../../conquer_ui/routes.dart';

class NewGameScreen extends ConsumerStatefulWidget {
  const NewGameScreen({super.key});

  @override
  ConsumerState<NewGameScreen> createState() => _NewGameScreenState();
}

class _NewGameScreenState extends ConsumerState<NewGameScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _startGame(BuildContext context) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final config = ref.read(newGameConfigProvider);

    final error = config.validate();
    if (error != null) {
      showErrorPopup(context, error);
      return;
    }

    final players = config.buildPlayers();

    Navigator.pushNamed(
      context,
      '/game',
      arguments: {'config': config, 'players': players},
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeOutOnExit(
      child: Scaffold(
        backgroundColor: ConquerColors.backgroundBlue,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: _buildActionButtons(context),
        body: Stack(children: [_buildForm(), const OldTvEffect()]),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;
    final buttonSize = isSmartphone ? 44.0 : 60.0;
    final iconSize = isSmartphone ? 20.0 : 24.0;
    final buttonPadding = isSmartphone ? 12.0 : 16.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: buttonPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          PrimaryButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
            },
            width: buttonSize,
            height: buttonSize,
            child: Icon(Icons.arrow_back, color: Colors.white, size: iconSize),
          ),
          PrimaryButton(
            onPressed: () => _startGame(context),
            height: buttonSize,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_arrow, color: Colors.white, size: iconSize),
                SizedBox(width: isSmartphone ? 4 : 8),
                Text(
                  'START GAME',
                  style: isSmartphone
                      ? ConquerFonts.button.copyWith(fontSize: 12)
                      : ConquerFonts.button,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return ScrollableScreen(
      controller: _scrollController,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Text('New Game', style: ConquerFonts.screenTitle),
            const SizedBox(height: 20),
            _buildCountersRow(),
            const SizedBox(height: 20),
            const _MainConfigSection(),
            const SizedBox(height: 20),
            const _BotConfigSection(),
            const SizedBox(height: 20),
            _buildMapSeedField(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildCountersRow() {
    final totalPlayers = ref.watch(
      newGameConfigProvider.select((s) => s.totalPlayers),
    );
    final numberOfTurns = ref.watch(
      newGameConfigProvider.select((s) => s.numberOfTurns),
    );
    final notifier = ref.read(newGameConfigProvider.notifier);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Counter(
          label: 'Number of players',
          value: totalPlayers,
          min: 2,
          max: 6,
          onChanged: notifier.setTotalPlayers,
        ),
        Counter(
          label: 'Number of turns',
          value: numberOfTurns,
          min: GameConfigDefaults.minTurns,
          max: GameConfigDefaults.maxTurns,
          onChanged: notifier.setNumberOfTurns,
        ),
      ],
    );
  }

  Widget _buildMapSeedField() {
    final mapSeed = ref.watch(newGameConfigProvider.select((s) => s.mapSeed));
    final notifier = ref.read(newGameConfigProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Map settings', style: ConquerFonts.sectionTitle),
        const SizedBox(height: 10),
        ConfigCard(
          child: TextFormField(
            decoration: const InputDecoration(
              labelText: 'Map Seed',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.tag),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            initialValue: mapSeed.toString(),
            onChanged: (v) => notifier.setMapSeed(int.tryParse(v) ?? 0),
          ),
        ),
      ],
    );
  }
}

class _MainConfigSection extends ConsumerWidget {
  const _MainConfigSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final humanCount = ref.watch(
      newGameConfigProvider.select((s) => s.humanCount),
    );
    final botCount = ref.watch(newGameConfigProvider.select((s) => s.botCount));
    final totalPlayers = ref.watch(
      newGameConfigProvider.select((s) => s.totalPlayers),
    );
    final playerNames = ref.watch(
      newGameConfigProvider.select((s) => s.playerNames),
    );
    final playerAvatars = ref.watch(
      newGameConfigProvider.select((s) => s.playerAvatars),
    );
    final notifier = ref.read(newGameConfigProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Humans: $humanCount', style: ConquerFonts.fieldLabel),
            Text('Bots: $botCount', style: ConquerFonts.fieldLabel),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 24.0,
            trackShape: const RoundedRectSliderTrackShape(),
            activeTrackColor: ConquerColors.primaryGreen,
            inactiveTrackColor: Colors.grey.withValues(alpha: 0.5),
            thumbColor: Colors.white,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 16.0),
          ),
          child: Slider(
            value: humanCount.toDouble(),
            min: 0,
            max: totalPlayers.toDouble(),
            divisions: totalPlayers,
            onChanged: (value) => notifier.setHumanCount(value.toInt()),
          ),
        ),
        const SizedBox(height: 20),
        Text('Players', style: ConquerFonts.sectionTitle),
        const SizedBox(height: 10),
        for (int index = 0; index < humanCount; index++)
          _PlayerConfigCard(
            initialName: playerNames[index],
            avatarIndex: playerAvatars[index],
            index: index,
            onNameChanged: (name) => notifier.updatePlayerName(index, name),
            onAvatarChanged: (avatar) =>
                notifier.updatePlayerAvatar(index, avatar),
          ),
      ],
    );
  }
}

class _PlayerConfigCard extends StatelessWidget {
  const _PlayerConfigCard({
    required this.initialName,
    required this.avatarIndex,
    required this.index,
    required this.onNameChanged,
    required this.onAvatarChanged,
  });
  final String initialName;
  final int avatarIndex;
  final int index;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<int> onAvatarChanged;

  @override
  Widget build(BuildContext context) {
    return ConfigCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EditableAvatar(
            avatarIndex: avatarIndex,
            onTap: () async {
              final selected = await showAvatarPicker(context, avatarIndex);
              if (selected != null) onAvatarChanged(selected);
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              initialValue: initialName,
              decoration: InputDecoration(
                labelText: 'Player ${index + 1} Name',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              onChanged: onNameChanged,
              validator: validatePlayerName,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotConfigSection extends ConsumerWidget {
  const _BotConfigSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bots = ref.watch(newGameConfigProvider.select((s) => s.bots));
    final notifier = ref.read(newGameConfigProvider.notifier);

    if (bots.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bots', style: ConquerFonts.sectionTitle),
        const SizedBox(height: 10),
        for (int index = 0; index < bots.length; index++)
          _BotConfigCard(
            bot: bots[index],
            index: index,
            onChanged: (config) => notifier.updateBot(index, config),
          ),
      ],
    );
  }
}

class _BotConfigCard extends StatelessWidget {
  const _BotConfigCard({
    required this.bot,
    required this.index,
    required this.onChanged,
  });
  final BotConfig bot;
  final int index;
  final ValueChanged<BotConfig> onChanged;

  @override
  Widget build(BuildContext context) {
    return ConfigCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EditableAvatar(
            avatarIndex: bot.avatar,
            onTap: () async {
              final selected = await showAvatarPicker(context, bot.avatar);
              if (selected != null) onChanged(bot.copyWith(avatar: selected));
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: bot.name,
                  decoration: InputDecoration(
                    labelText: 'Bot ${index + 1} Name',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.android),
                  ),
                  validator: validatePlayerName,
                  onChanged: (value) => onChanged(bot.copyWith(name: value)),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: bot.behavior,
                  decoration: const InputDecoration(
                    labelText: 'Behavior',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.auto_fix_high),
                  ),
                  items: botBehaviors
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(bot.copyWith(behavior: value));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
