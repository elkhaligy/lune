import 'package:flutter/material.dart';

// The neck is narrow where it meets the button and flares into the bubble.
const _neckHalfWidth = 14.0;
const _flareHalfWidth = 34.0;

/// A rounded box with a neck reaching up out of its top edge, so that it
/// looks poured out of the button the neck touches.
class BubbleShape extends ShapeBorder {
  const BubbleShape({required this.neckX, required this.neckHeight});

  static const _radius = 24.0;

  final double neckX; // from the box's left edge
  final double neckHeight;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final x = rect.left + neckX;
    final top = rect.top;
    final end = top - neckHeight;
    final neck = Path()
      ..moveTo(x - _flareHalfWidth, top + 1)
      ..cubicTo(
        x - _neckHalfWidth,
        top + 1,
        x - _neckHalfWidth,
        top - neckHeight * .4,
        x - _neckHalfWidth,
        end,
      )
      ..lineTo(x + _neckHalfWidth, end)
      ..cubicTo(
        x + _neckHalfWidth,
        top - neckHeight * .4,
        x + _neckHalfWidth,
        top + 1,
        x + _flareHalfWidth,
        top + 1,
      )
      ..close();
    final box = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(_radius)));
    return Path.combine(PathOperation.union, box, neck);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double factor) => this;
}
