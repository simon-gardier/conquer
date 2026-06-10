import 'package:flutter/material.dart';
import 'dart:math';
import 'colors.dart';
import '../model/map/hex_grid.dart';
import '../model/map/map.dart';
import '../model/player/player.dart';

class MapConstants {
  static const double hexSize = 20.0;
  static const double mapPixelWidth = 1920.0;
  static const double mapPixelHeight = 1080.0;
  static const double gridWidth = mapPixelWidth / hexSize; // 96.0
  static const double gridHeight = mapPixelHeight / hexSize; // 54.0
}

class MapPainter extends CustomPainter {
  MapPainter({
    required this.map,
    this.selectedTerritory,
    this.secondarySelectedTerritory,
    required this.adjacentTerritories,
    required this.players,
  }) : _territoryBorderPaint = Paint()
         ..color = ConquerColors.territoryBorder
         ..style = PaintingStyle.stroke
         ..strokeWidth = 1.5,
       _continentBorderPaint = Paint()
         ..color = ConquerColors.continentBorder
         ..style = PaintingStyle.stroke
         ..strokeWidth = 3.0,
       _selectedBorderPaint = Paint()
         ..color = ConquerColors.selectedBorder
         ..style = PaintingStyle.stroke
         ..strokeWidth = 3.0,
       _selectedFillPaint = Paint()
         ..color = ConquerColors.selectedFill
         ..style = PaintingStyle.fill,
       _secondaryBorderPaint = Paint()
         ..color = ConquerColors.secondarySelectedBorder
         ..style = PaintingStyle.stroke
         ..strokeWidth = 3.0,
       _secondaryFillPaint = Paint()
         ..color = ConquerColors.secondarySelectedFill
         ..style = PaintingStyle.fill,
       _adjacentFillPaint = Paint()
         ..color = ConquerColors.adjacentFill
         ..style = PaintingStyle.fill,
       _oceanPaint = Paint()..color = ConquerColors.ocean,
       _landPaint = Paint()..color = ConquerColors.land {
    for (final cell in map.cells.values) {
      _hexPaths[cell.coord] = _createHexPath(cell.coord);
    }

    for (final player in players) {
      _playerLookup[player.playerId] = player;
      _playerPaints[player.playerId] = Paint()
        ..color = player.color.withValues(alpha: 1)
        ..style = PaintingStyle.fill;
    }
  }
  final GameMap map;
  final Territory? selectedTerritory;
  final Territory? secondarySelectedTerritory;
  final Set<Territory> adjacentTerritories;
  final List<Player> players;

  final Map<HexCoord, Path> _hexPaths = {};
  final Map<int, Player> _playerLookup = {};
  final Map<int, Paint> _playerPaints = {};

  final Paint _oceanPaint;
  final Paint _landPaint;
  final Paint _territoryBorderPaint;
  final Paint _continentBorderPaint;
  final Paint _selectedBorderPaint;
  final Paint _selectedFillPaint;
  final Paint _secondaryBorderPaint;
  final Paint _secondaryFillPaint;
  final Paint _adjacentFillPaint;

  Path _createHexPath(HexCoord coord) {
    final Point<double> center = coord.toPixel() * MapConstants.hexSize;
    final Path path = Path();
    for (int i = 0; i < 6; i++) {
      final double angle = (pi / 3.0) * i - (pi / 6.0); // Pointy top
      final Offset corner = Offset(
        center.x + MapConstants.hexSize * cos(angle),
        center.y + MapConstants.hexSize * sin(angle),
      );
      if (i == 0) {
        path.moveTo(corner.dx, corner.dy);
      } else {
        path.lineTo(corner.dx, corner.dy);
      }
    }
    path.close();
    return path;
  }

  Point<double> _getHexCorner(Point<double> center, int index) {
    final double angle = (pi / 3.0) * index - (pi / 6.0); // Pointy top
    return Point<double>(
      center.x + MapConstants.hexSize * cos(angle),
      center.y + MapConstants.hexSize * sin(angle),
    );
  }

  (Point<double>, Point<double>) _getEdgeCorners(
    Point<double> center,
    int direction,
  ) {
    // Map neighbor direction to corner indices
    const cornerMap = [
      (0, 1), // direction 0 -> corners 0, 1
      (5, 0), // direction 1 -> corners 5, 0
      (4, 5), // direction 2 -> corners 4, 5
      (3, 4), // direction 3 -> corners 3, 4
      (2, 3), // direction 4 -> corners 2, 3
      (1, 2), // direction 5 -> corners 1, 2
    ];
    final (c1, c2) = cornerMap[direction];
    return (_getHexCorner(center, c1), _getHexCorner(center, c2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    // Draw cells
    for (final cell in map.cells.values) {
      final path = _hexPaths[cell.coord];
      final paint = cell.isOcean ? _oceanPaint : _landPaint;
      if (path != null) {
        canvas.drawPath(path, paint);

        // Draw player color overlay
        if (cell.territory?.ownerId != null) {
          final playerPaint = _playerPaints[cell.territory!.ownerId];
          if (playerPaint != null) {
            canvas.drawPath(path, playerPaint);
          }
        }
      }
    }

    // Draw Adjacent Territory Highlights
    if (adjacentTerritories.isNotEmpty) {
      final Path adjacentPath = Path();
      for (final territory in adjacentTerritories) {
        for (final cell in territory.cells) {
          final path = _hexPaths[cell.coord];
          if (path != null) {
            adjacentPath.addPath(path, Offset.zero);
          }
        }
      }
      canvas.drawPath(adjacentPath, _adjacentFillPaint);
    }

    // Draw Borders
    final Path allTerritoryBorders = Path();
    final Path allContinentBorders = Path();

    for (final cell in map.cells.values) {
      if (cell.isOcean) continue;

      final Point<double> center = cell.coord.toPixel() * MapConstants.hexSize;

      for (int i = 0; i < 6; i++) {
        final neighborCoord = cell.coord.getNeighbor(i);
        final neighborCell = map.cells[neighborCoord];
        final (p1, p2) = _getEdgeCorners(center, i);

        final bool isOceanBorder =
            (neighborCell == null || neighborCell.isOcean);

        if (isOceanBorder) {
          allTerritoryBorders.moveTo(p1.x, p1.y);
          allTerritoryBorders.lineTo(p2.x, p2.y);

          allContinentBorders.moveTo(p1.x, p1.y);
          allContinentBorders.lineTo(p2.x, p2.y);
        } else if (neighborCell.territory != cell.territory) {
          allTerritoryBorders.moveTo(p1.x, p1.y);
          allTerritoryBorders.lineTo(p2.x, p2.y);

          if (neighborCell.territory?.continent != cell.territory?.continent) {
            allContinentBorders.moveTo(p1.x, p1.y);
            allContinentBorders.lineTo(p2.x, p2.y);
          }
        }
      }
    }

    canvas.drawPath(allTerritoryBorders, _territoryBorderPaint);
    canvas.drawPath(allContinentBorders, _continentBorderPaint);

    // Draw Inter-Continent Links
    final Paint linkPaintGrey = Paint()
      ..color = ConquerColors.linkNotSelected
      ..style = PaintingStyle.fill;

    final Paint linkPaintWhite = Paint()
      ..color = ConquerColors.linkSelected
      ..style = PaintingStyle.fill;

    // Draw all links in grey
    for (final t1 in map.territories) {
      for (final t2 in t1.adjacencies) {
        if (t1.territoryId < t2.territoryId && t1.continent != t2.continent) {
          _drawLink(canvas, t1, t2, linkPaintGrey);
        }
      }
    }

    // Draw selected territory links in white
    if (selectedTerritory != null) {
      for (final t2 in selectedTerritory!.adjacencies) {
        if (selectedTerritory!.continent != t2.continent) {
          _drawLink(canvas, selectedTerritory!, t2, linkPaintWhite);
        }
      }
    }

    // Draw troop counts per territory
    for (final territory in map.territories) {
      if (territory.cells.isEmpty) continue;

      final Point<double> center =
          territory.getCenterPixel() * MapConstants.hexSize;
      const Color unitsColor = ConquerColors.unitsText;

      final unitsSpan = TextSpan(
        text: '${territory.units}',
        style: const TextStyle(
          color: unitsColor,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              color: ConquerColors.unitsShadow,
              blurRadius: 2,
              offset: Offset(1, 1),
            ),
          ],
        ),
      );
      final unitsPainter = TextPainter(
        text: unitsSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      unitsPainter.layout();
      unitsPainter.paint(
        canvas,
        Offset(
          center.x - unitsPainter.width / 2,
          center.y - unitsPainter.height / 2,
        ),
      );
    }

    // Highlight Selected Territory
    if (selectedTerritory != null) {
      _drawTerritoryHighlight(
        canvas,
        selectedTerritory!,
        _selectedFillPaint,
        _selectedBorderPaint,
      );
    }

    if (secondarySelectedTerritory != null &&
        secondarySelectedTerritory != selectedTerritory) {
      _drawTerritoryHighlight(
        canvas,
        secondarySelectedTerritory!,
        _secondaryFillPaint,
        _secondaryBorderPaint,
      );
    }

    canvas.restore();
  }

  void _drawTerritoryHighlight(
    Canvas canvas,
    Territory territory,
    Paint fillPaint,
    Paint borderPaint,
  ) {
    final Path fillPath = Path();
    final Path borderPath = Path();

    for (final cell in territory.cells) {
      final path = _hexPaths[cell.coord];
      if (path != null) {
        fillPath.addPath(path, Offset.zero);
      }

      final Point<double> center = cell.coord.toPixel() * MapConstants.hexSize;
      for (int i = 0; i < 6; i++) {
        final neighborCoord = cell.coord.getNeighbor(i);
        final neighborCell = map.cells[neighborCoord];

        if (neighborCell == null || neighborCell.territory != territory) {
          final (p1, p2) = _getEdgeCorners(center, i);
          borderPath.moveTo(p1.x, p1.y);
          borderPath.lineTo(p2.x, p2.y);
        }
      }
    }

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(borderPath, borderPaint);
  }

  void _drawLink(Canvas canvas, Territory t1, Territory t2, Paint paint) {
    final Territory start = (t1.territoryId < t2.territoryId) ? t1 : t2;
    final Territory end = (t1.territoryId < t2.territoryId) ? t2 : t1;
    final p1 = start.getCenterPixel() * MapConstants.hexSize;
    final p2 = end.getCenterPixel() * MapConstants.hexSize;

    // quadratic Bezier
    final double midX = (p1.x + p2.x) / 2.0;
    final double midY = (p1.y + p2.y) / 2.0;
    final double dx = p2.x - p1.x;
    final double dy = p2.y - p1.y;
    final double dist = sqrt(dx * dx + dy * dy);

    // Get perpendicular vector and scale it
    const double bendAmount = 0.2; // 20% bend
    final double controlX =
        midX - dy * bendAmount; // Perpendicular is (-dy, dx)
    final double controlY = midY + dx * bendAmount;
    final Point<double> pC = Point(controlX, controlY); // Control point

    // Draw dots along the curve
    final int numDots = (dist / 15).ceil(); // 1 dot every 15 pixels
    if (numDots <= 0) return;

    for (int i = 0; i <= numDots; i++) {
      final double t = i / numDots; // t from 0.0 to 1.0

      // Bezier curve: B(t) = (1-t)^2*P0 + 2(1-t)t*P1 + t^2*P2
      final double omt = 1.0 - t;
      final double omt2 = omt * omt;
      final double tSquared = t * t;

      final double x = omt2 * p1.x + 2 * omt * t * pC.x + tSquared * p2.x;
      final double y = omt2 * p1.y + 2 * omt * t * pC.y + tSquared * p2.y;

      canvas.drawCircle(Offset(x, y), 2.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant MapPainter oldDelegate) {
    return oldDelegate.map != map ||
        oldDelegate.selectedTerritory != selectedTerritory ||
        oldDelegate.secondarySelectedTerritory != secondarySelectedTerritory ||
        oldDelegate.adjacentTerritories != adjacentTerritories ||
        oldDelegate.players != players;
  }
}
