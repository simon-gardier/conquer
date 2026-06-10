import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/player/player.dart';
import '../../model/player/bot_interface.dart';

class GameConfigDefaults {
  static const int minPlayers = 2;
  static const int humanPlayers = 1;
  static const int maxPlayers = 6;
  static const int minTurns = 5;
  static const int maxTurns = 50;
}

class NewGameConfigState {
  NewGameConfigState({
    this.totalPlayers = GameConfigDefaults.minPlayers,
    this.humanCount = GameConfigDefaults.humanPlayers,
    this.numberOfTurns = GameConfigDefaults.minTurns,
    int? mapSeed,
    List<String>? playerNames,
    List<int>? playerAvatars,
    List<BotConfig>? bots,
  }) : mapSeed = mapSeed ?? DateTime.now().millisecondsSinceEpoch,
       playerNames = playerNames ?? const ['Player 1'],
       playerAvatars = playerAvatars ?? const [0],
       bots = bots ?? const [(name: 'Daneel', behavior: 'Random', avatar: 1)];
  final int totalPlayers;
  final int humanCount;
  final int numberOfTurns;
  final int mapSeed;
  final List<String> playerNames;
  final List<int> playerAvatars;
  final List<BotConfig> bots;

  int get botCount => totalPlayers - humanCount;

  NewGameConfigState copyWith({
    int? totalPlayers,
    int? humanCount,
    int? numberOfTurns,
    int? mapSeed,
    List<String>? playerNames,
    List<int>? playerAvatars,
    List<BotConfig>? bots,
  }) {
    return NewGameConfigState(
      totalPlayers: totalPlayers ?? this.totalPlayers,
      humanCount: humanCount ?? this.humanCount,
      numberOfTurns: numberOfTurns ?? this.numberOfTurns,
      mapSeed: mapSeed ?? this.mapSeed,
      playerNames: playerNames ?? this.playerNames,
      playerAvatars: playerAvatars ?? this.playerAvatars,
      bots: bots ?? this.bots,
    );
  }

  String? validate() {
    if (playerNames.isEmpty && bots.isEmpty) {
      return 'At least one player is required';
    }
    final names = {...playerNames, ...bots.map((b) => b.name)};
    if (names.length != playerNames.length + bots.length) {
      return 'Player names must be unique';
    }
    if (playerNames.length + bots.length < GameConfigDefaults.minPlayers) {
      return 'At least 2 players required';
    }
    return null;
  }

  List<Player> buildPlayers() {
    final List<Player> players = [];
    int id = 0;

    for (int i = 0; i < playerNames.length; i++) {
      players.add(
        Player(
          playerId: id++,
          name: playerNames[i],
          isBot: false,
          config: 'null',
          avatarIndex: playerAvatars[i],
        ),
      );
    }
    for (final bot in bots) {
      players.add(
        Player(
          playerId: id++,
          name: bot.name,
          isBot: true,
          config: bot.behavior,
          avatarIndex: bot.avatar,
        ),
      );
    }
    return players;
  }
}

class NewGameConfigNotifier extends Notifier<NewGameConfigState> {
  @override
  NewGameConfigState build() => NewGameConfigState();

  void setTotalPlayers(int count) {
    var humanCount = state.humanCount;
    if (humanCount > count) humanCount = count;

    final syncedNames = _syncPlayerNames(humanCount);
    final syncedAvatars = _syncPlayerAvatars(syncedNames.length);
    final syncedBots = _syncBots(count - humanCount, syncedAvatars);

    state = state.copyWith(
      totalPlayers: count,
      humanCount: humanCount,
      playerNames: syncedNames,
      playerAvatars: syncedAvatars,
      bots: syncedBots,
    );
  }

  void setHumanCount(int count) {
    final syncedNames = _syncPlayerNames(count);
    final syncedAvatars = _syncPlayerAvatars(syncedNames.length);
    final syncedBots = _syncBots(state.totalPlayers - count, syncedAvatars);

    state = state.copyWith(
      humanCount: count,
      playerNames: syncedNames,
      playerAvatars: syncedAvatars,
      bots: syncedBots,
    );
  }

  void setNumberOfTurns(int turns) {
    state = state.copyWith(numberOfTurns: turns);
  }

  void setMapSeed(int seed) {
    state = state.copyWith(mapSeed: seed);
  }

  void updatePlayerName(int index, String name) {
    final names = List<String>.from(state.playerNames);
    if (index < names.length) {
      names[index] = name;
      state = state.copyWith(playerNames: names);
    }
  }

  void updatePlayerAvatar(int index, int avatar) {
    final avatars = List<int>.from(state.playerAvatars);
    if (index < avatars.length) {
      avatars[index] = avatar;
      state = state.copyWith(playerAvatars: avatars);
    }
  }

  void updateBot(int index, BotConfig config) {
    final bots = List<BotConfig>.from(state.bots);
    if (index < bots.length) {
      bots[index] = config;
      state = state.copyWith(bots: bots);
    }
  }

  List<String> _syncPlayerNames(int humanCount) {
    final names = List<String>.from(state.playerNames);
    while (names.length < humanCount) {
      names.add('Player ${names.length + 1}');
    }
    return names.length > humanCount ? names.sublist(0, humanCount) : names;
  }

  List<int> _syncPlayerAvatars(int humanCount) {
    final avatars = List<int>.from(state.playerAvatars);
    final usedAvatars = Set<int>.from(avatars);
    while (avatars.length < humanCount) {
      final nextAvatar = _nextAvailableAvatar(usedAvatars);
      avatars.add(nextAvatar);
      usedAvatars.add(nextAvatar);
    }
    return avatars.length > humanCount
        ? avatars.sublist(0, humanCount)
        : avatars;
  }

  int _nextAvailableAvatar(Set<int> usedAvatars) {
    for (int i = 0; i < Player.totalAvatars; i++) {
      if (!usedAvatars.contains(i)) return i;
    }
    return 0;
  }

  List<BotConfig> _syncBots(int botCount, List<int> humanAvatars) {
    final bots = List<BotConfig>.from(state.bots);
    final usedAvatars = Set<int>.from(humanAvatars)
      ..addAll(bots.map((b) => b.avatar));
    while (bots.length < botCount) {
      final nextAvatar = _nextAvailableAvatar(usedAvatars);
      bots.add((
        name: _nextBotName(bots),
        behavior: 'Random',
        avatar: nextAvatar,
      ));
      usedAvatars.add(nextAvatar);
    }
    return bots.length > botCount ? bots.sublist(0, botCount) : bots;
  }

  String _nextBotName(List<BotConfig> currentBots) {
    final used = {...state.playerNames, ...currentBots.map((b) => b.name)};
    return defaultBotNames.firstWhere(
      (n) => !used.contains(n),
      orElse: () => 'Bot ${currentBots.length + 1}',
    );
  }
}

final newGameConfigProvider =
    NotifierProvider.autoDispose<NewGameConfigNotifier, NewGameConfigState>(
      NewGameConfigNotifier.new,
    );
