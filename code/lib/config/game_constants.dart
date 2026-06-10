class GameConstants {
  // UI Constants
  static const double parallaxStrength = 0.1;
  static const double minZoom = 0.6;
  static const double maxZoom = 5.0;
  static const double mapPixelWidth = 2000.0;
  static const double mapPixelHeight = 1143.0;

  // Bot Delays
  static const Duration botSelectionDelay = Duration(milliseconds: 700);
  static const Duration botActionDelay = Duration(milliseconds: 900);
  static const Duration botPhaseDelay = Duration(milliseconds: 1200);

  // Game Rules
  static const int defaultMaxTurns = 10;
}
