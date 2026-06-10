import 'dart:math';
import 'dart:collection';
import 'hex_grid.dart';
import 'map.dart';

class LandmassGenerator {
  LandmassGenerator(this._random, this.numPlayers);
  final Random _random;
  final int numPlayers;

  List<Set<MapCell>> generateLandmasses(Map<HexCoord, MapCell> allCells) {
    final int numContinents = max(6, numPlayers * 2);
    final List<Set<MapCell>> continentCellSets = [];
    final Set<HexCoord> usedCells = {};
    final List<MapCell> oceanCells = allCells.values
        .where((c) => c.isOcean)
        .toList();

    for (int i = 0; i < numContinents; i++) {
      final continentCells = <MapCell>{};
      final int continentSize = _random.nextInt(40) + 50;

      MapCell? startCell;
      final available = oceanCells
          .where((c) => !usedCells.contains(c.coord))
          .toList();
      if (available.isEmpty) break;
      startCell = available[_random.nextInt(available.length)];

      final Queue<MapCell> frontier = Queue()..add(startCell);
      usedCells.add(startCell.coord);
      continentCells.add(startCell);
      startCell.isOcean = false;

      while (continentCells.length < continentSize && frontier.isNotEmpty) {
        final current = frontier.removeFirst();

        for (final neighborCoord in current.coord.getNeighbors()) {
          final neighborCell = allCells[neighborCoord];
          if (neighborCell != null &&
              neighborCell.isOcean &&
              !usedCells.contains(neighborCoord)) {
            if (_random.nextDouble() > 0.4) {
              neighborCell.isOcean = false;
              continentCells.add(neighborCell);
              usedCells.add(neighborCoord);
              frontier.add(neighborCell);
            }
          }
          if (continentCells.length >= continentSize) break;
        }
      }
      continentCellSets.add(continentCells);
    }

    // Merge touching continents
    bool changed = true;
    while (changed) {
      changed = false;
      for (int i = 0; i < continentCellSets.length; i++) {
        for (int j = i + 1; j < continentCellSets.length; j++) {
          if (_areContinentsTouching(
            continentCellSets[i],
            continentCellSets[j],
            allCells,
          )) {
            continentCellSets[i].addAll(continentCellSets[j]);
            continentCellSets.removeAt(j);
            changed = true;
            break;
          }
        }
        if (changed) break;
      }
    }

    return continentCellSets;
  }

  bool _areContinentsTouching(
    Set<MapCell> c1,
    Set<MapCell> c2,
    Map<HexCoord, MapCell> allCells,
  ) {
    final smaller = c1.length < c2.length ? c1 : c2;
    final larger = c1.length < c2.length ? c2 : c1;

    for (final cell in smaller) {
      for (final neighborCoord in cell.coord.getNeighbors()) {
        final neighborCell = allCells[neighborCoord];
        if (neighborCell != null && larger.contains(neighborCell)) {
          return true;
        }
      }
    }
    return false;
  }
}
