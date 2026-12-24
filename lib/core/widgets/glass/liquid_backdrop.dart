import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Loads the lens shader once at startup.
abstract final class LiquidGlass {
  static ui.FragmentProgram? _program;

  static Future<void> load() async {
    if (!ui.ImageFilter.isShaderFilterSupported) return;
    try {
      _program = await ui.FragmentProgram.fromAsset(
        'shaders/liquid_glass.frag',
      );
    } on Exception catch (error) {
      // Cards then fall back to a plain blur.
      debugPrint('Liquid glass shader is unavailable: $error');
    }
  }
}

/// Shows what is behind [child] as if through a thick piece of glass.
class LiquidBackdrop extends StatefulWidget {
  const LiquidBackdrop({
    super.key,
    required this.radius,
    required this.frost,
    required this.tint,
    required this.child,
  });

  final double radius;
  final double frost;
  final double tint;
  final Widget child;

  @override
  State<LiquidBackdrop> createState() => _LiquidBackdropState();
}

class _LiquidBackdropState extends State<LiquidBackdrop> {
  final ui.FragmentShader? _shader = LiquidGlass._program?.fragmentShader();

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: shader == null
          ? BackdropFilter(
              filter: ui.ImageFilter.blur(
                sigmaX: widget.frost,
                sigmaY: widget.frost,
              ),
              child: ColoredBox(
                color: Colors.white.withValues(alpha: widget.tint),
                child: widget.child,
              ),
            )
          : _Lens(
              lens: _LensSpec(
                shader: shader,
                radius: widget.radius,
                frost: widget.frost,
                tint: widget.tint,
              ),
              child: widget.child,
            ),
    );
  }
}

@immutable
class _LensSpec {
  const _LensSpec({
    required this.shader,
    required this.radius,
    required this.frost,
    required this.tint,
  });

  final ui.FragmentShader shader;
  final double radius;
  final double frost;
  final double tint;

  ui.ImageFilter toFilter(Rect rect, double scale) {
    // The engine fills the first two floats with the backdrop size.
    shader
      ..setFloat(2, rect.left)
      ..setFloat(3, rect.top)
      ..setFloat(4, rect.width)
      ..setFloat(5, rect.height)
      ..setFloat(6, radius * scale)
      ..setFloat(7, scale)
      ..setFloat(8, frost)
      ..setFloat(9, tint);
    return ui.ImageFilter.shader(shader);
  }
}

class _Lens extends SingleChildRenderObjectWidget {
  const _Lens({required this.lens, required super.child});

  final _LensSpec lens;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLens(lens);

  @override
  void updateRenderObject(BuildContext context, _RenderLens renderObject) {
    renderObject.lens = lens;
  }
}

class _RenderLens extends RenderProxyBox {
  _RenderLens(this._lens);

  _LensSpec _lens;
  set lens(_LensSpec value) {
    _lens = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final layer = (this.layer as _LensLayer?) ?? _LensLayer();
    layer
      ..lens = _lens
      ..bounds = offset & size;
    context.pushLayer(layer, super.paint, offset);
    this.layer = layer;
  }
}

/// The shader needs the card's position on screen. Resolving it while the scene
/// is built keeps it right during scrolling and page transitions, which move
/// layers without repainting them.
class _LensLayer extends ContainerLayer {
  late _LensSpec lens;
  late Rect bounds;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    final toScreen = _transformToScreen();
    engineLayer = builder.pushBackdropFilter(
      lens.toFilter(
        MatrixUtils.transformRect(toScreen, bounds),
        toScreen.getMaxScaleOnAxis(),
      ),
      oldLayer: engineLayer as ui.BackdropFilterEngineLayer?,
    );
    addChildrenToScene(builder);
    builder.pop();
  }

  Matrix4 _transformToScreen() {
    final chain = <ContainerLayer>[this];
    for (var layer = parent; layer != null; layer = layer.parent) {
      chain.add(layer);
    }
    final transform = Matrix4.identity();
    for (var i = chain.length - 1; i > 0; i--) {
      chain[i].applyTransform(chain[i - 1], transform);
    }
    return transform;
  }
}
