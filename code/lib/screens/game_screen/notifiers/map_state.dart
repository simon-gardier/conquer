import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../screens/new_game_screen/new_game_notifier.dart';
import '../../../conquer_ui/map_painter.dart';
import '../../../model/player/player.dart';
import '../../../model/map/hex_grid.dart';
import '../../../model/map/map_generator.dart';
import '../../../model/map/map.dart';

@immutable
class MapData {
  const MapData({this.map, this.seed = 0});
  final GameMap? map;
  final int seed;

  MapData copyWith({GameMap? map, int? seed}) {
    return MapData(map: map ?? this.map, seed: seed ?? this.seed);
  }
}

class MapStateNotifier extends Notifier<MapData> {
  @override
  MapData build() => const MapData();
  void generateMap({
    required List<Player> players,
    required NewGameConfigState config,
  }) {
    final generator = MapGenerator(
      seed: config.mapSeed,
      numPlayers: players.length,
      width: MapConstants.gridWidth,
      height: MapConstants.gridHeight,
    );
    final newGameMap = generator.generate(players);

    state = state.copyWith(seed: config.mapSeed, map: newGameMap);
  }

  Territory? getTerritoryAtPixel(Point<double> localPosition) {
    final currentMap = state.map;
    if (currentMap == null) return null;

    final centeredPosition = Point(
      localPosition.x - MapConstants.mapPixelWidth / 2,
      localPosition.y - MapConstants.mapPixelHeight / 2,
    );

    final HexCoord coord = HexCoord.fromPixel(
      centeredPosition * (1.0 / MapConstants.hexSize),
    );
    final MapCell? cell = currentMap.cells[coord];
    return cell?.territory;
  }
}

final mapStateProvider = NotifierProvider<MapStateNotifier, MapData>(
  MapStateNotifier.new,
  isAutoDispose: true,
);
