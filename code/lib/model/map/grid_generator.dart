import 'dart:math';
import 'hex_grid.dart';
import 'map.dart';

class GridGenerator {
  GridGenerator({required this.width, required this.height});
  final double width;
  final double height;

  Map<HexCoord, MapCell> createBaseGrid() {
    final Map<HexCoord, MapCell> cells = {};

    final double radiusX = width / 2.0;
    final double radiusY = height / 2.0;

    final int qRadius = (radiusX / (sqrt(3) * 0.75)).ceil().toInt() + 2;
    final int rRadius = (radiusY / (1.5 * 0.5)).ceil().toInt() + 2;

    final int iterRadius = max(qRadius, rRadius) + 5;

    for (int q = -iterRadius; q <= iterRadius; q++) {
      for (int r = -iterRadius; r <= iterRadius; r++) {
        final coord = HexCoord(q, r);
        final pos = coord.toPixel();

        // Ellipse: (x/a)^2 + (y/b)^2 < 1
        if (((pos.x * pos.x) / (radiusX * radiusX)) +
                ((pos.y * pos.y) / (radiusY * radiusY)) <
            1) {
          cells[coord] = MapCell(coord: coord, isOcean: true);
        }
      }
    }
    return cells;
  }
}
