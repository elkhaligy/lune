import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import 'package:lune/services/thin_models/lyrics_thin_model.dart';
import 'package:lune/ui/shared/theme/app_colors.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';
import 'package:lune/ui/pages/player_screen/widgets/lyric_line_view.dart';
import 'package:lune/ui/pages/player_screen/widgets/line_wave.dart';
import 'package:lune/ui/pages/player_screen/widgets/sync_button.dart';

// Slightly above the middle, to show more of what comes next.
const _followAlignment = .4;
// The list clips at its edges, so lines keep clear of them for their glow.
const _glowRoom = 40.0;
// Lines this near the current one are on screen, and are always drawn sampled.
const _sampledLines = 6;

/// The scrolling lyrics, which keep the current line in view.
class LyricsView extends StatefulWidget {
  const LyricsView({
    super.key,
    required this.lyrics,
    required this.currentLineIndex,
    required this.lineProgress,
    required this.showsTranslation,
    required this.onLineSelected,
    this.savedWords = const {},
    this.onWordTapped,
  });

  final Set<String> savedWords;
  final void Function(
    String token,
    Offset position,
    bool pausesSong,
    String line,
  )?
  onWordTapped;

  final LyricsThinModel lyrics;
  final int? currentLineIndex;
  final ValueListenable<double> lineProgress;
  final bool showsTranslation;
  final ValueChanged<int> onLineSelected;

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

class _LyricsViewState extends State<LyricsView> with TickerProviderStateMixin {
  final _scroll = ScrollController();
  late final AnimationController _spring =
      AnimationController.unbounded(vsync: this)..addListener(() {
        if (_scroll.hasClients) _scroll.jumpTo(_spring.value);
      });
  // The list jumps to where it is going, and each line is drawn behind, where
  // it was, until it catches up.
  final _wave = LineWave();
  late final Ticker _waveTicker = createTicker(_moveWave);
  Duration _waveTime = Duration.zero;
  List<GlobalKey> _keys = [];
  bool _isFollowing = true;
  double _wheelTarget = 0;
  Size? _size;
  // Set while translations that came late are still making their lines grow.
  Timer? _growth;

  @override
  void initState() {
    super.initState();
    _createKeys();
    _followAfterLayout();
  }

  @override
  void didUpdateWidget(LyricsView old) {
    super.didUpdateWidget(old);
    if (old.lyrics.lines.length != widget.lyrics.lines.length) _createKeys();
    if (!old.lyrics.isTranslated && widget.lyrics.isTranslated) {
      _growth?.cancel();
      // A little longer than the growth itself, to catch its last frame.
      _growth = Timer(AppMotion.line * 1.2, () => _growth = null);
    }
    if (old.currentLineIndex != widget.currentLineIndex ||
        old.lyrics != widget.lyrics) {
      _followAfterLayout();
    }
  }

  void _createKeys() {
    _keys = [for (final _ in widget.lyrics.lines) GlobalKey()];
    _wave.resize(widget.lyrics.lines.length);
  }

  void _followAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());

  void _follow() {
    final target = _followTarget();
    if (target == null) return;
    _spring.stop();
    final distance = target - _scroll.offset;
    if (distance.abs() < .5) return;
    _scroll.jumpTo(target);
    if (MediaQuery.disableAnimationsOf(context)) return;
    _wave.push(distance, widget.currentLineIndex!);
    if (!_waveTicker.isActive) {
      _waveTime = Duration.zero;
      _waveTicker.start();
    }
  }

  void _moveWave(Duration elapsed) {
    final isMoving = _wave.advance(elapsed - _waveTime);
    _waveTime = elapsed;
    if (!isMoving) _waveTicker.stop();
  }

  /// Where the list has to be for the current line, unless it is not followed.
  double? _followTarget() {
    if (!mounted || !_scroll.hasClients || !_isFollowing) return null;
    final index = widget.currentLineIndex;
    final line = index == null ? null : _keys[index].currentContext;
    if (line == null) return null;
    final object = line.findRenderObject()!;
    return RenderAbstractViewport.of(object)
        .getOffsetToReveal(object, _followAlignment)
        .offset
        .clamp(0.0, _scroll.position.maxScrollExtent);
  }

  /// Keeps the current line still while the lines around it grow. A spring
  /// started again on every frame would never get moving.
  void _hold() {
    if (_spring.isAnimating) return;
    final target = _followTarget();
    if (target != null) _scroll.jumpTo(target);
  }

  void _scrollTo(double target, SpringDescription spring) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _spring.stop();
      _scroll.jumpTo(target);
      return;
    }
    // Starting at the current speed keeps a scroll that is interrupted smooth.
    final velocity = _spring.isAnimating ? _spring.velocity : 0.0;
    _spring.animateWith(
      SpringSimulation(
        spring,
        _scroll.offset,
        target,
        velocity,
        snapToEnd: true,
      ),
    );
  }

  /// The reader is looking around: stay put until they ask to sync.
  void _stopFollowing() {
    if (_isFollowing) setState(() => _isFollowing = false);
  }

  void _sync() {
    setState(() => _isFollowing = true);
    _follow();
  }

  /// A wheel moves in steps, which the spring turns into one glide.
  void _handleWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      if (_isFollowing || !_spring.isAnimating) _wheelTarget = _scroll.offset;
      _stopFollowing();
      _wheelTarget = (_wheelTarget + event.scrollDelta.dy).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      );
      _scrollTo(_wheelTarget, AppMotion.wheel);
    });
  }

  @override
  void dispose() {
    _growth?.cancel();
    _waveTicker.dispose();
    _wave.dispose();
    _spring.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.lyrics.lines;
    final current = widget.currentLineIndex;
    return LayoutBuilder(
      builder: (context, box) {
        if (_size != box.biggest) {
          _size = box.biggest;
          // A window being resized moves with the pointer, without a wave.
          WidgetsBinding.instance.addPostFrameCallback((_) => _hold());
        }
        final scrolling = NotificationListener<Notification>(
          onNotification: (notification) {
            // A finger or touchpad, not one of the scrolls started here.
            if (notification case ScrollStartNotification(
              dragDetails: != null,
            )) {
              _spring.stop();
              _stopFollowing();
            }
            // Lines growing as their translations arrive move the current one.
            if (notification is ScrollMetricsNotification && _growth != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => _hold());
            }
            return false;
          },
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              controller: _scroll,
              // Inside the scroll view, so the wheel is handled here first.
              child: Listener(
                onPointerSignal: _handleWheel,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  // Room to bring the first and last lines to the reading height.
                  padding: EdgeInsets.fromLTRB(
                    _glowRoom,
                    box.maxHeight * .35,
                    28,
                    box.maxHeight * .55,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < lines.length; index++)
                        KeyedSubtree(
                          key: _keys[index],
                          child: ValueListenableBuilder(
                            valueListenable: _wave.shiftOf(index),
                            // Sampled, so it can sit between pixels. At rest
                            // too: drawn the other way a line lands a pixel
                            // or two off, and jumps as it stops.
                            builder: (context, shift, child) =>
                                Transform.translate(
                                  offset: Offset(0, shift),
                                  filterQuality:
                                      (index - (current ?? 0)).abs() <=
                                          _sampledLines
                                      ? FilterQuality.medium
                                      : null,
                                  child: child,
                                ),
                            // Painted apart, so one line moving leaves the
                            // rest alone.
                            child: RepaintBoundary(
                              child: LyricLineView(
                                text: lines[index].text,
                                translation: lines[index].translation,
                                // Before the first line, everything is still ahead.
                                distance: widget.lyrics.isTimed
                                    ? (index - (current ?? -1)).abs()
                                    : null,
                                isSung:
                                    !widget.lyrics.isTimed ||
                                    (current != null && index < current),
                                progress: index == current
                                    ? widget.lineProgress
                                    : null,
                                showsTranslation: widget.showsTranslation,
                                savedWords: widget.savedWords,
                                onWordTapped: widget.onWordTapped == null
                                    ? null
                                    : (token, position, pausesSong) =>
                                          widget.onWordTapped!(
                                            token,
                                            position,
                                            pausesSong,
                                            lines[index].text,
                                          ),
                                onSelected: widget.lyrics.isTimed
                                    ? () {
                                        setState(() => _isFollowing = true);
                                        widget.onLineSelected(index);
                                      }
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        return Stack(
          children: [
            Positioned.fill(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.maskShown,
                    AppColors.maskShown,
                    Colors.transparent,
                  ],
                  stops: [0, .14, .82, 1],
                ).createShader(bounds),
                child: scrolling,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Center(
                child: SyncButton(
                  isShown: !_isFollowing && widget.lyrics.isTimed,
                  onPressed: _sync,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
