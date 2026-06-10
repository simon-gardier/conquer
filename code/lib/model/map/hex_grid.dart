import 'dart:math';
import 'package:flutter/foundation.dart';

/// See https://www.redblobgames.com/grids/hexagons/
@immutable
class HexCoord {
  const HexCoord(this.q, this.r);

  factory HexCoord.fromPixel(Point<double> p) {
    final double qFrac = (sqrt(3) / 3 * p.x - 1 / 3 * p.y);
    final double rFrac = (2 / 3 * p.y);
    return _hexRound(qFrac, rFrac);
  }

  final int q;
  final int r;
  int get s => -q - r;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HexCoord &&
          runtimeType == other.runtimeType &&
          q == other.q &&
          r == other.r;

  @override
  int get hashCode => q.hashCode ^ r.hashCode;

  // Adds two hex coordinates
  HexCoord operator +(HexCoord other) {
    return HexCoord(q + other.q, r + other.r);
  }

  /// List of all 6 neighbor directions
  static const List<HexCoord> _directions = [
    HexCoord(1, 0),
    HexCoord(1, -1),
    HexCoord(0, -1),
    HexCoord(-1, 0),
    HexCoord(-1, 1),
    HexCoord(0, 1),
  ];

  HexCoord getNeighbor(int direction) {
    return this + _directions[direction];
  }

  List<HexCoord> getNeighbors() {
    return _directions.map((dir) => this + dir).toList();
  }

  Point<double> toPixel() {
    final double x = (sqrt(3) * q + sqrt(3) / 2 * r);
    final double y = (3 / 2 * r);
    return Point(x, y);
  }

  static HexCoord _hexRound(double qFrac, double rFrac) {
    final double sFrac = -qFrac - rFrac;

    int q = qFrac.round();
    int r = rFrac.round();
    final int s = sFrac.round();

    final double qDiff = (q - qFrac).abs();
    final double rDiff = (r - rFrac).abs();
    final double sDiff = (s - sFrac).abs();

    if (qDiff > rDiff && qDiff > sDiff) {
      q = -r - s;
    } else if (rDiff > sDiff) {
      r = -q - s;
    }

    return HexCoord(q, r);
  }
}
