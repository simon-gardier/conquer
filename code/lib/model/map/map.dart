import 'dart:math';
import 'hex_grid.dart';
import 'continent.dart';

class GameMap {
  GameMap({
    required this.cells,
    required this.territories,
    required this.continents,
  });
  final Map<HexCoord, MapCell> cells;
  final List<Territory> territories;
  final List<Continent> continents;
}

class MapCell {
  MapCell({required this.coord, required this.isOcean, this.territory});
  final HexCoord coord;
  bool isOcean;
  Territory? territory;
}

class Territory {
  Territory({required this.territoryId, required this.continent});
  final int territoryId;
  final Continent continent;
  final Set<MapCell> cells = {};
  final Set<Territory> adjacencies = {};
  int units = 0;
  int? ownerId;

  HexCoord? _centerCoord;

  Point<double> getCenterPixel() {
    if (_centerCoord != null) return _centerCoord!.toPixel();
    if (cells.isEmpty) return const Point(0, 0);

    double totalX = 0;
    double totalY = 0;
    for (final cell in cells) {
      final p = cell.coord.toPixel();
      totalX += p.x;
      totalY += p.y;
    }

    final centroid = Point(totalX / cells.length, totalY / cells.length);
    HexCoord? closestCoord;
    double minDistanceSquared = double.infinity;

    for (final cell in cells) {
      final p = cell.coord.toPixel();
      final distanceSquared = p.squaredDistanceTo(centroid);

      if (distanceSquared < minDistanceSquared) {
        minDistanceSquared = distanceSquared;
        closestCoord = cell.coord;
      }
    }

    _centerCoord = closestCoord;
    return _centerCoord!.toPixel();
  }

  void addUnits(int count) {
    if (count > 0) {
      units += count;
    }
  }

  bool removeUnits(int count) {
    if (count > 0 && units - count >= 0) {
      units -= count;
      return true;
    }
    return false;
  }
}
