import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Takes up [room] less on every side than its child, which spills over.
class Bleed extends SingleChildRenderObjectWidget {
  const Bleed({super.key, required this.room, required super.child});

  final double room;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBleed(room);
}

class _RenderBleed extends RenderShiftedBox {
  _RenderBleed(this._room) : super(null);
  final double _room;

  @override
  void performLayout() {
    final spill = Offset(_room, _room);
    child!.layout(
      constraints.copyWith(
        minWidth: constraints.minWidth + _room * 2,
        maxWidth: constraints.maxWidth + _room * 2,
      ),
      parentUsesSize: true,
    );
    (child!.parentData! as BoxParentData).offset = -spill;
    size = constraints.constrain(
      Size(child!.size.width - _room * 2, child!.size.height - _room * 2),
    );
  }
}
