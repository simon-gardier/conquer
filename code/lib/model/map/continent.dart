import 'map.dart';

class Continent {
  Continent({required this.continentId});
  final int continentId;
  final Set<Territory> territories = {};
  int bonusToGive = 0;

  void setbonus() {
    bonusToGive = (territories.length / 3).ceil();
  }
}
