import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:lune/ui/pages/player_screen/widgets/bleed.dart';
import 'package:lune/ui/shared/theme/app_motion.dart';

// What a line may paint outside itself: the glow around the letters being sung.
const _glowRoom = 48.0;

/// A line that can be scaled without its letters shifting about.
///
/// Scaled text is drawn letter by letter onto whole pixels, which spaces it
/// unevenly. So the line is drawn once at full size, and that picture is
/// scaled. The line being sung is drawn as text once it has grown.
class ScaledPicture extends StatefulWidget {
  const ScaledPicture({
    super.key,
    required this.isFullSize,
    required this.content,
    required this.child,
  });

  final bool isFullSize;

  /// Equal for as long as the child looks the same.
  final Object content;
  final Widget child;

  @override
  State<ScaledPicture> createState() => _ScaledPictureState();
}

class _ScaledPictureState extends State<ScaledPicture>
    with SingleTickerProviderStateMixin {
  late final _picture = SnapshotController(
    allowSnapshotting: !widget.isFullSize,
  );
  late final Ticker _retake = createTicker(_takeAgain);

  @override
  void didUpdateWidget(ScaledPicture old) {
    super.didUpdateWidget(old);
    final isResizing = widget.isFullSize != old.isFullSize;
    if (!isResizing && widget.content == old.content) return;
    // A line at full size stays text.
    if (!isResizing && !_picture.allowSnapshotting) return;
    _picture
      ..allowSnapshotting = true
      ..clear();
    _retake
      ..stop()
      ..start();
  }

  /// The picture is retaken on each frame for as long as the line is changing.
  void _takeAgain(Duration elapsed) {
    if (elapsed < AppMotion.wake) return _picture.clear();
    _retake.stop();
    _picture.allowSnapshotting = !widget.isFullSize;
    _picture.clear();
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
