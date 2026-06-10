import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifiers/game_state_provider.dart';
import '../../../conquer_ui/card.dart';
import '../../../conquer_ui/fonts.dart';
import '../../../conquer_ui/colors.dart';
import '../../../model/player/player.dart';
import '../../../model/map/map.dart';

class PlayerSidebar extends ConsumerWidget {
  const PlayerSidebar({
    super.key,
    required this.players,
    required this.map,
    required this.currentPlayerId,
  });
  final List<Player> players;
  final GameMap? map;
  final int currentPlayerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameStateProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmartphone = screenHeight < 600;
    final sidebarWidth = isSmartphone ? 120.0 : 150.0;

    return SizedBox(
      width: sidebarWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConquerCard(
            padding: EdgeInsets.symmetric(
              horizontal: isSmartphone ? 8 : 12,
              vertical: isSmartphone ? 4 : 8,
            ),
            borderRadius: isSmartphone ? 8 : 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'TURN ${gameState.currentTurn}',
                  style: isSmartphone
                      ? ConquerFonts.labelSmall
                      : ConquerFonts.titleSmall,
                ),
                Text(
                  '/${gameState.maxTurns}',
                  style: ConquerFonts.labelTiny.copyWith(
                    color: Colors.white70,
                    fontSize: isSmartphone ? 9 : 11,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isSmartphone ? 6 : 10),
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              itemCount: players.length,
              separatorBuilder: (_, __) =>
                  SizedBox(height: isSmartphone ? 6 : 10),
              itemBuilder: (context, index) {
                final player = players[index];
                return _PlayerTile(
                  player: player,
                  map: map,
                  currentPlayerId: currentPlayerId,
                  isSmartphone: isSmartphone,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerTile extends StatefulWidget {
  const _PlayerTile({
    required this.player,
    required this.map,
    required this.currentPlayerId,
    this.isSmartphone = false,
  });
  final Player player;
  final GameMap? map;
  final int currentPlayerId;
  final bool isSmartphone;

  @override
  State<_PlayerTile> createState() => _PlayerTileState();
}

class _PlayerTileState extends State<_PlayerTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  bool get _isCurrentTurn =>
      widget.player.isCurrentTurn(widget.currentPlayerId);
  bool get _isEliminated => widget.player.isEliminated(widget.map);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    if (_isCurrentTurn && !_isEliminated) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(_PlayerTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldAnimate = _isCurrentTurn && !_isEliminated;
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    final map = widget.map;
    final bool isEliminated = _isEliminated;
    final bool isActive = _isCurrentTurn && !isEliminated;
    final Color accent = isEliminated ? Colors.grey : player.color;
    const Color background = ConquerColors.black;
    final isSmartphone = widget.isSmartphone;

    final tilePadding = isSmartphone ? 6.0 : 10.0;
    final borderRadius = isSmartphone ? 8.0 : 12.0;
    final avatarRadius = isSmartphone ? 18.0 : 24.0;
    final avatarBorderWidth = isSmartphone ? 2.0 : 3.0;
    final indicatorSize = isSmartphone ? 44.0 : 58.0;
    final nameSpacing = isSmartphone ? 4.0 : 6.0;

    Widget tile = Container(
      padding: EdgeInsets.all(tilePadding),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatIcon(
                icon: Icons.map_outlined,
                value: player.getTerritoryCount(map),
                isSmartphone: isSmartphone,
              ),
              SizedBox(height: isSmartphone ? 2 : 4),
              _StatIcon(
                icon: Icons.groups_outlined,
                value: player.getUnitCount(map),
                isSmartphone: isSmartphone,
              ),
              SizedBox(height: isSmartphone ? 2 : 4),
              _StatIcon(
                icon: Icons.style_outlined,
                value: player.cardCount,
                isSmartphone: isSmartphone,
              ),
            ],
          ),
          SizedBox(width: isSmartphone ? 4 : 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent,
                          width: avatarBorderWidth,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: avatarRadius,
                        backgroundImage: AssetImage(
                          player.getDisplayAvatarPath(map),
                        ),
                      ),
                    ),
                    if (isActive)
                      RotationTransition(
                        turns: _controller,
                        child: SizedBox(
                          width: indicatorSize,
                          height: indicatorSize,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: nameSpacing),
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: isSmartphone
                      ? ConquerFonts.labelTiny
                      : ConquerFonts.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isEliminated) {
      tile = Opacity(opacity: 0.4, child: tile);
    }

    return tile;
  }
}

class _StatIcon extends StatelessWidget {
  const _StatIcon({
    required this.icon,
    required this.value,
    this.isSmartphone = false,
  });
  final IconData icon;
  final int value;
  final bool isSmartphone;

  @override
  Widget build(BuildContext context) {
    final iconSize = isSmartphone ? 12.0 : 16.0;
    final spacing = isSmartphone ? 2.0 : 4.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: Colors.white70),
        SizedBox(width: spacing),
        Text(
          '$value',
          style: isSmartphone
              ? ConquerFonts.labelTiny.copyWith(fontSize: 9)
              : ConquerFonts.labelTiny,
        ),
      ],
    );
  }
}
