import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:lune/ui/pages/player_screen/widgets/bleed.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

// What a line may paint outside itself: the glow around the letters being sung.
const _glowRoom = 48.0;

/// A line that can be scaled and moved without its letters shifting about.
///
/// Text is drawn letter by letter onto whole pixels: scaled, it is spaced
/// unevenly, and moving slowly, it hops. So the line is drawn once at full size,
/// and that picture is scaled and moved. The line being sung is drawn as text
/// once it has grown and arrived.
class ScaledPicture extends StatefulWidget {
  const ScaledPicture({
    super.key,
    required this.isFullSize,
    required this.content,
    required this.child,
    this.isMoving = false,
  });

  final bool isFullSize;
  final bool isMoving;

  /// Equal for as long as the child looks the same.
  final Object content;
  final Widget child;

  @override
  State<ScaledPicture> createState() => _ScaledPictureState();
}

class _ScaledPictureState extends State<ScaledPicture>
    with SingleTickerProviderStateMixin {
  late final _picture = SnapshotController(allowSnapshotting: !_isText);
  late final Ticker _retake = createTicker(_takeAgain);
  Duration _retaken = Duration.zero; // on the ticker's clock
  Duration _changingUntil = Duration.zero;

  bool get _isText => widget.isFullSize && !widget.isMoving;

  @override
  void didUpdateWidget(ScaledPicture old) {
    super.didUpdateWidget(old);
    final isResizing = widget.isFullSize != old.isFullSize;
    final hasNewContent = widget.content != old.content;
    final isSame = !isResizing && !hasNewContent;
    if (isSame && widget.isMoving == old.isMoving) return;
    // A line at rest at full size stays text.
    if (!isResizing && !widget.isMoving && !_picture.allowSnapshotting) return;
    _picture.allowSnapshotting = true;
    if (isResizing || hasNewContent) {
      _picture.clear();
      _changingUntil = AppMotion.wake;
    } else {
      _changingUntil = Duration.zero;
    }
    _retaken = Duration.zero;
    _retake
      ..stop()
      ..start();
  }

  /// Retakes the picture for as long as the line is changing: while it grows,
  /// and while the line being sung is on its way, as its words go on filling.
  void _takeAgain(Duration elapsed) {
    final isFilling = widget.isFullSize && widget.isMoving;
    if (elapsed < _changingUntil || isFilling) {
      _retaken = elapsed;
      _picture.clear();
      return;
    }
    _retake.stop();
    if (_isText) {
      _picture.allowSnapshotting = false;
    } else if (_retaken > Duration.zero) {
      _picture.clear(); // once more, as it ended up
    }
  }

  @override
  void dispose() {
    _retake.dispose();
    _picture.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Bleed(
    room: _glowRoom,
    child: SnapshotWidget(
      controller: _picture,
      mode: SnapshotMode.forced,
      child: Padding(
        padding: const EdgeInsets.all(_glowRoom),
        child: widget.child,
      ),
    ),
  );
}
