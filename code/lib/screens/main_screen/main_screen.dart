import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../conquer_ui/button.dart';
import '../../conquer_ui/colors.dart';
import '../../conquer_ui/routes.dart';

const Duration _kVideoFadeDuration = Duration(milliseconds: 1000);

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  VideoPlayerController? _controller;
  bool _videoFailed = false;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      final controller = VideoPlayerController.asset(
        'assets/videos/hyperspace.mp4',
      );

      controller.addListener(_onVideoError);

      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0.0);
      await controller.play();

      if (mounted) {
        setState(() {
          _controller = controller;
          _isReady = true;
        });
      }
    } catch (e) {
      debugPrint('Video initialization failed: $e');
      if (mounted) {
        setState(() {
          _videoFailed = true;
          _isReady = true;
        });
      }
    }
  }

  void _onVideoError() {
    final controller = _controller;
    if (controller != null && controller.value.hasError) {
      debugPrint('Video playback error: ${controller.value.errorDescription}');
      controller.removeListener(_onVideoError);
      controller.dispose();
      if (mounted) {
        setState(() {
          _controller = null;
          _videoFailed = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onVideoError);
    _controller?.dispose();
    super.dispose();
  }

  void _pauseVideo() {
    _controller?.pause();
  }

  void _playVideo() {
    final controller = _controller;
    if (controller != null && !_videoFailed) {
      controller.seekTo(Duration.zero);
      controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeOutOnExit(
      child: Scaffold(
        backgroundColor: ConquerColors.black,
        body: AnimatedOpacity(
          opacity: _isReady ? 1.0 : 0.0,
          duration: _kVideoFadeDuration,
          child: Stack(
            children: [
              _buildBackground(),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedGradientTitle(
                      fontSize: (MediaQuery.sizeOf(context).shortestSide * 0.12)
                          .clamp(48.0, 96.0),
                    ),
                    const SizedBox(height: 40),
                    PrimaryButton(
                      text: 'New Game',
                      width: 200,
                      onPressed: () {
                        _pauseVideo();
                        Navigator.pushNamed(context, '/new-game').then((_) {
                          _playVideo();
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    PrimaryButton(
                      text: 'Credits',
                      width: 200,
                      onPressed: () {
                        _pauseVideo();
                        Navigator.pushNamed(context, '/credits').then((_) {
                          _playVideo();
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    final controller = _controller;
    if (_videoFailed || controller == null) {
      return SizedBox.expand(
        child: Image.asset('assets/videos/hyperspace.png', fit: BoxFit.cover),
      );
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller.value.size.width,
          height: controller.value.size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}

class AnimatedGradientTitle extends StatefulWidget {
  const AnimatedGradientTitle({super.key, required this.fontSize});
  final double fontSize;

  @override
  State<AnimatedGradientTitle> createState() => _AnimatedGradientTitleState();
}

class _AnimatedGradientTitleState extends State<AnimatedGradientTitle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  static const int duration = 4;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: duration),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [
                Colors.white,
                ConquerColors.primaryGreen,
                Colors.white,
              ],
              stops: const [0.0, 0.5, 1.0],
              begin: Alignment(
                -3.0 + (duration * _controller.value),
                3.0 - (duration * _controller.value),
              ),
              end: Alignment(
                -1.0 + (duration * _controller.value),
                1.0 - (duration * _controller.value),
              ),
              tileMode: TileMode.clamp,
            ).createShader(bounds);
          },
          child: Text(
            'CONQUER',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: widget.fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: const [
                Shadow(color: Color(0xFF00FFFF), blurRadius: 10),
                Shadow(color: ConquerColors.primaryGreen, blurRadius: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
