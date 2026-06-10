import 'dart:math';
import 'dart:collection';
import '../player/player.dart';

import 'hex_grid.dart';
import 'map.dart';
import 'continent.dart';
import 'grid_generator.dart';
import 'landmass_generator.dart';

class MapGenerator {
  MapGenerator({
    required this.seed,
    required this.numPlayers,
    required this.width,
    required this.height,
  }) : _random = Random(seed);
  final int seed;
  final int numPlayers;
  final double width;
  final double height;
  Map<HexCoord, MapCell> _allCells = {};

  final Random _random;

  GameMap generate(List<Player> players) {
    final gridGen = GridGenerator(width: width, height: height);
    _allCells = gridGen.createBaseGrid();

    final landmassGen = LandmassGenerator(_random, numPlayers);
    final continentCellSets = landmassGen.generateLandmasses(_allCells);

    final List<Continent> continents = [];
    final List<Territory> territories = [];
    int continentId = 0;
    int territoryId = 0;

    for (final continentCells in continentCellSets) {
      if (continentCells.isEmpty) continue;

      final continent = Continent(continentId: continentId);

      final continentTerritories = _carveTerritories(
        continentCells,
        continent,
        territoryId,
      );

      if (continentTerritories.isNotEmpty) {
        continents.add(continent);
        territories.addAll(continentTerritories);
        continent.territories.addAll(continentTerritories);
        territoryId += continentTerritories.length;
        continentId++;
      }
    }

    _calculateSameContinentAdjacencies(territories);
    _createInterContinentLinks(continents);
    _createWrapAroundLinks(continents);
    _assignTerritoriesToPlayers(territories, players);

    for (final continent in continents) {
      continent.setbonus();
    }

    return GameMap(
      cells: _allCells,
      territories: territories,
      continents: continents,
    );
  }

  List<Territory> _carveTerritories(
    Set<MapCell> continentCells,
    Continent continent,
    int startTerritoryId,
  ) {
    final int numTerritories = min(
      continentCells.length,
      max(3, (continentCells.length / 9).round()),
    );
    final List<Territory> territories = [];
    final List<MapCell> capitals = [];
    final Map<HexCoord, Territory> cellOwner = {};

    final List<MapCell> availableCells = continentCells.toList();
    if (availableCells.isEmpty) return [];

    // Pick territory capitals
    for (int i = 0; i < numTerritories; i++) {
      final capitalCell = availableCells.removeAt(
        _random.nextInt(availableCells.length),
      );
      final territory = Territory(
        territoryId: startTerritoryId + i,
        continent: continent,
      );
      territory.cells.add(capitalCell);
      capitalCell.territory = territory;
      territories.add(territory);
      capitals.add(capitalCell);
      cellOwner[capitalCell.coord] = territory;
    }

    // BFS from all capitals simultaneously
    final Queue<MapCell> frontier = Queue()..addAll(capitals);
    while (frontier.isNotEmpty) {
      final current = frontier.removeFirst();
      final currentTerritory = cellOwner[current.coord]!;

      for (final neighborCoord in current.coord.getNeighbors()) {
        final neighborCell = _allCells[neighborCoord];
        if (neighborCell != null &&
            continentCells.contains(neighborCell) &&
            !cellOwner.containsKey(neighborCoord)) {
          cellOwner[neighborCoord] = currentTerritory;
          currentTerritory.cells.add(neighborCell);
          neighborCell.territory = currentTerritory;
          frontier.add(neighborCell);
        }
      }
    }
    return territories;
  }

  void _calculateSameContinentAdjacencies(List<Territory> territories) {
    for (final territory in territories) {
      for (final cell in territory.cells) {
        for (final neighborCoord in cell.coord.getNeighbors()) {
          final neighborCell = _allCells[neighborCoord];

          if (neighborCell != null &&
              neighborCell.territory != null &&
              neighborCell.territory != territory &&
              neighborCell.territory!.continent == territory.continent) {
            territory.adjacencies.add(neighborCell.territory!);
          }
        }
      }
    }
  }

  void _createInterContinentLinks(List<Continent> continents) {
    for (final c1 in continents) {
      final p1 = _getContinentCenter(c1);

      final List<({Continent c, double dist, double angle})>
      continentsCandidates = [];
      for (final c2 in continents) {
        if (c1 == c2) continue;
        final p2 = _getContinentCenter(c2);
        final dx = p2.x - p1.x;
        final dy = p2.y - p1.y;
        final dist = sqrt(dx * dx + dy * dy);
        final angle = atan2(dy, dx);
        continentsCandidates.add((c: c2, dist: dist, angle: angle));
      }

      continentsCandidates.sort((a, b) => a.dist.compareTo(b.dist));

      // Filter hidden continents
      final List<Continent> toConnect = [];
      final List<double> connectedAngles = [];

      for (final currentCandidate in continentsCandidates) {
        bool blocked = false;
        for (final existingAngle in connectedAngles) {
          double diff = (currentCandidate.angle - existingAngle).abs();
          if (diff > pi) diff = 2 * pi - diff;

          if (diff < pi / 4) {
            blocked = true;
            break;
          }
        }

        if (!blocked) {
          toConnect.add(currentCandidate.c);
          connectedAngles.add(currentCandidate.angle);
        }
      }

      // Link
      for (final c2 in toConnect) {
        _linkContinents(c1, c2);
      }
    }
  }

  void _linkContinents(Continent c1, Continent c2) {
    final Point<double> p1 = _getContinentCenter(c1);
    final Point<double> p2 = _getContinentCenter(c2);

    final double dx = p2.x - p1.x;
    final double dy = p2.y - p1.y;

    List<Territory> t1List;
    List<Territory> t2List;

    if (dx.abs() > dy.abs()) {
      if (dx > 0) {
        // C2 is East of C1
        t1List = _getDirectionalTerritories(c1, 'E');
        t2List = _getDirectionalTerritories(c2, 'W');
      } else {
        // C2 is West of C1
        t1List = _getDirectionalTerritories(c1, 'W');
        t2List = _getDirectionalTerritories(c2, 'E');
      }
    } else {
      if (dy > 0) {
        // C2 is South of C1
        t1List = _getDirectionalTerritories(c1, 'S');
        t2List = _getDirectionalTerritories(c2, 'N');
      } else {
        // C2 is North of C1
        t1List = _getDirectionalTerritories(c1, 'N');
        t2List = _getDirectionalTerritories(c2, 'S');
      }
    }

    // Calculate all potential pairs with distances
    final List<({Territory t1, Territory t2, double dist})> pairs = [];
    for (final t1 in t1List) {
      final p1 = t1.getCenterPixel();
      for (final t2 in t2List) {
        final p2 = t2.getCenterPixel();
        final dist = sqrt(pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2));
        pairs.add((t1: t1, t2: t2, dist: dist));
      }
    }
    pairs.sort((a, b) => a.dist.compareTo(b.dist));

    final Set<Territory> linkedT1 = {};
    final Set<Territory> linkedT2 = {};
    for (final pair in pairs) {
      // Check if territories are already connected to the other continent
      final bool t1Connected = pair.t1.adjacencies.any(
        (t) => t.continent == pair.t2.continent,
      );
      final bool t2Connected = pair.t2.adjacencies.any(
        (t) => t.continent == pair.t1.continent,
      );

      if (t1Connected || t2Connected) continue;

      if (!linkedT1.contains(pair.t1) && !linkedT2.contains(pair.t2)) {
        if (!pair.t1.adjacencies.contains(pair.t2)) {
          pair.t1.adjacencies.add(pair.t2);
          pair.t2.adjacencies.add(pair.t1);
        }
        linkedT1.add(pair.t1);
        linkedT2.add(pair.t2);
      }
    }
  }

  Point<double> _getContinentCenter(Continent c) {
    double sumX = 0;
    double sumY = 0;
    if (c.territories.isEmpty) return const Point(0, 0);

    for (final t in c.territories) {
      final p = t.getCenterPixel();
      sumX += p.x;
      sumY += p.y;
    }
    return Point(sumX / c.territories.length, sumY / c.territories.length);
  }

  List<Territory> _getDirectionalTerritories(Continent c, String direction) {
    final int nbTerritories = c.territories.length > 10 ? 2 : 1;
    final sorted = List<Territory>.from(c.territories);

    sorted.sort((a, b) {
      final pa = a.getCenterPixel();
      final pb = b.getCenterPixel();

      switch (direction) {
        case 'N':
          return pa.y.compareTo(pb.y);
        case 'S':
          return pb.y.compareTo(pa.y);
        case 'E':
          return pb.x.compareTo(pa.x);
        case 'W':
          return pa.x.compareTo(pb.x);
        default:
          return 0;
      }
    });

    return sorted.take(nbTerritories).toList();
  }

  void _createWrapAroundLinks(List<Continent> continents) {
    final double thresholdX = width / 2.0 * 0.8;
    final Set<Continent> westContinents = {};
    final Set<Continent> eastContinents = {};

    for (final continent in continents) {
      bool continentAdded = false;
      for (final territory in continent.territories) {
        for (final territoryCell in territory.cells) {
          final double xPos = territoryCell.coord.toPixel().x;
          if (xPos.abs() > thresholdX) {
            if (xPos < 0) {
              westContinents.add(continent);
            } else {
              eastContinents.add(continent);
            }
            continentAdded = true;
            break;
          }
        }
        if (continentAdded) {
          break;
        }
      }
    }

    for (final cw in westContinents) {
      for (final ce in eastContinents) {
        if (cw == ce) continue;
        final tWList = _getDirectionalTerritories(cw, 'W');
        final tEList = _getDirectionalTerritories(ce, 'E');

        // Calculate pairs with WRAP distance
        final List<({Territory t1, Territory t2, double dist})> pairs = [];
        for (final t1 in tWList) {
          final p1 = t1.getCenterPixel();
          for (final t2 in tEList) {
            final p2 = t2.getCenterPixel();
            // Shift East point to West to calculate wrap distance
            final p2ShiftedX = p2.x - width;
            final dist = sqrt(pow(p1.x - p2ShiftedX, 2) + pow(p1.y - p2.y, 2));
            pairs.add((t1: t1, t2: t2, dist: dist));
          }
        }

        pairs.sort((a, b) => a.dist.compareTo(b.dist));

        final Set<Territory> linkedT1 = {};
        final Set<Territory> linkedT2 = {};

        for (final pair in pairs) {
          // Check if territories are already connected to the other continent
          final bool t1Connected = pair.t1.adjacencies.any(
            (t) => t.continent == pair.t2.continent,
          );
          final bool t2Connected = pair.t2.adjacencies.any(
            (t) => t.continent == pair.t1.continent,
          );

          if (t1Connected || t2Connected) continue;

          if (!linkedT1.contains(pair.t1) && !linkedT2.contains(pair.t2)) {
            if (!pair.t1.adjacencies.contains(pair.t2)) {
              pair.t1.adjacencies.add(pair.t2);
              pair.t2.adjacencies.add(pair.t1);
            }
            linkedT1.add(pair.t1);
            linkedT2.add(pair.t2);
          }
        }
      }
    }
  }

  void _assignTerritoriesToPlayers(
    List<Territory> territories,
    List<Player> players,
  ) {
    territories.shuffle(_random);

    final int territoriesPerPlayer = territories.length ~/ players.length;

    int territoryIndex = 0;

    for (final player in players) {
      for (int i = 0; i < territoriesPerPlayer; i++) {
        final territory = territories[territoryIndex];
        territory.ownerId = player.playerId;
        territory.units = 1;
        territoryIndex++;
      }
    }

    for (; territoryIndex < territories.length; territoryIndex++) {
      territories[territoryIndex].ownerId = null;
      territories[territoryIndex].units = 0;
    }
  }
}
