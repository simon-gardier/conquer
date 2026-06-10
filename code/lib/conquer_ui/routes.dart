import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

const Duration _kFadeDuration = Duration(milliseconds: 1000);
const Duration _kBlackPauseDuration = Duration(milliseconds: 500);

class FadeOutOnExit extends StatelessWidget {
  const FadeOutOnExit({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null) return child;

    return AnimatedBuilder(
      animation: route.secondaryAnimation!,
      builder: (context, _) {
        final opacity =
            1.0 - (route.secondaryAnimation!.value * 2).clamp(0.0, 1.0);
        return Opacity(opacity: opacity, child: child);
      },
    );
  }
}

class FadeToBlackRoute<T> extends PageRouteBuilder<T> {
  FadeToBlackRoute({required WidgetBuilder builder, super.settings})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionDuration: _kFadeDuration + _kBlackPauseDuration,
        reverseTransitionDuration: _kFadeDuration + _kBlackPauseDuration,
        opaque: true,
        barrierColor: Colors.black,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return _FadeToBlackTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            child: child,
          );
        },
      );
}

class _FadeToBlackTransition extends StatelessWidget {
  const _FadeToBlackTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: Colors.black),
        FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
          ),
          child: child,
        ),
      ],
    );
  }
}

class VideoTransitionRoute<T> extends PageRoute<T> {
  VideoTransitionRoute({
    required this.builder,
    this.videoAsset = 'assets/videos/plannet_arrival.mp4',
    super.settings,
  });

  final WidgetBuilder builder;
  final String videoAsset;

  @override
  Color? get barrierColor => Colors.black;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 500);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 500);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _VideoTransitionPage(
      videoAsset: videoAsset,
      child: builder(context),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

class _VideoTransitionPage extends StatefulWidget {
  const _VideoTransitionPage({required this.videoAsset, required this.child});

  final String videoAsset;
  final Widget child;

  @override
  State<_VideoTransitionPage> createState() => _VideoTransitionPageState();
}

class _VideoTransitionPageState extends State<_VideoTransitionPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeInController;
  late AnimationController _fadeOutController;
  late Animation<double> _videoFadeIn;
  late Animation<double> _videoFadeOut;
  late Animation<double> _childFadeIn;

  VideoPlayerController? _videoController;
  bool _isDisposed = false;
  bool _videoReady = false;
  bool _skipped = false;
  bool _videoFinished = false;

  @override
  void initState() {
    super.initState();
    _fadeInController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _videoFadeIn = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeInController, curve: Curves.easeIn));
    _videoFadeOut = Tween(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _fadeOutController,
        curve: const Interval(0.0, 0.5),
      ),
    );
    _childFadeIn = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeOutController,
        curve: const Interval(0.5, 1.0),
      ),
    );

    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (_isDisposed) return;

    if (_skipped) return;

    try {
      _videoController = VideoPlayerController.asset(widget.videoAsset);
      await _videoController!.initialize();
      await _videoController!.setVolume(0.0);

      if (_isDisposed || _skipped) {
        await _videoController?.dispose();
        return;
      }
      _videoController!.addListener(_onVideoUpdate);

      setState(() => _videoReady = true);
      await _fadeInController.forward();
      await _videoController!.play();
    } catch (e) {
      if (_isDisposed || _skipped) return;
      await _fadeOutController.forward();
    }
  }

  void _onVideoUpdate() {
    if (_isDisposed || _skipped || _videoFinished) return;

    final controller = _videoController;
    if (controller == null) return;
    if (controller.value.position >= controller.value.duration &&
        controller.value.duration > Duration.zero) {
      _videoFinished = true;
      _fadeOutController.forward();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _videoController?.removeListener(_onVideoUpdate);
    _videoController?.dispose();
    _fadeInController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  void _skipVideo() {
    if (_skipped || !mounted) return;
    setState(() {
      _skipped = true;
      _videoController?.pause();
      if (!_fadeOutController.isAnimating && _fadeOutController.value < 1.0) {
        _fadeOutController.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: AnimatedBuilder(
        animation: Listenable.merge([_fadeInController, _fadeOutController]),
        builder: (context, _) {
          final videoOpacity = _videoFadeIn.value * _videoFadeOut.value;
          final ignoring = _fadeOutController.value < 1.0;

          return Stack(
            children: [
              if (_videoReady && _videoController != null)
                Opacity(
                  opacity: videoOpacity,
                  child: SizedBox.expand(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _videoController!.value.size.width,
                        height: _videoController!.value.size.height,
                        child: VideoPlayer(_videoController!),
                      ),
                    ),
                  ),
                ),
              IgnorePointer(
                ignoring: ignoring,
                child: Opacity(
                  opacity: _childFadeIn.value,
                  child: widget.child,
                ),
              ),
              if (ignoring)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _skipVideo,
                    child: Container(color: Colors.transparent),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
