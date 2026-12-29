import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Liquid-glass surface: clear centre, slight frost, strong edge refraction
/// and a specular rim, with no colour tint. Falls back to a plain blur when
/// shader backdrop filters are unavailable.
class LiquidGlass extends StatefulWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.refraction = 16,
    this.enabled = true,
  });

  final Widget child;
  final BorderRadius borderRadius;

  /// Edge displacement in logical pixels; larger bends the backdrop more.
  final double refraction;
  final bool enabled;

  static Future<ui.FragmentProgram>? _program;
  static Future<ui.FragmentProgram> _load() => _program ??=
      ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> {
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    if (ui.ImageFilter.isShaderFilterSupported) {
      LiquidGlass._load().then((program) {
        if (mounted) setState(() => _shader = program.fragmentShader());
      }, onError: (Object _, StackTrace __) {});
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final radius = widget.borderRadius.topLeft.x;
    Widget face = widget.child;
    if (_shader != null) {
      face = _LiquidGlassFilter(
        shader: _shader!,
        radius: radius,
        refraction: widget.refraction,
        dpr: MediaQuery.devicePixelRatioOf(context),
        dark: Theme.of(context).brightness == Brightness.dark,
        child: face,
      );
    } else {
      face = BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: face,
      );
    }
    return ClipRRect(borderRadius: widget.borderRadius, child: face);
  }
}

class _LiquidGlassFilter extends SingleChildRenderObjectWidget {
  const _LiquidGlassFilter({
    required this.shader,
    required this.radius,
    required this.refraction,
    required this.dpr,
    required this.dark,
    required super.child,
  });
  final ui.FragmentShader shader;
  final double radius, refraction, dpr;
  final bool dark;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLiquidGlass(shader, radius, refraction, dpr, dark);
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderLiquidGlass renderObject,
  ) => renderObject.update(shader, radius, refraction, dpr, dark);
}

class _RenderLiquidGlass extends RenderProxyBox {
  _RenderLiquidGlass(
    this.shader,
    this.radius,
    this.refraction,
    this.dpr,
    this.dark,
  );
  ui.FragmentShader shader;
  double radius, refraction, dpr;
  bool dark;

  void update(
    ui.FragmentShader nextShader,
    double nextRadius,
    double nextRefraction,
    double nextDpr,
    bool nextDark,
  ) {
    shader = nextShader;
    radius = nextRadius;
    refraction = nextRefraction;
    dpr = nextDpr;
    dark = nextDark;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => true;
  @override
  BackdropFilterLayer? get layer => super.layer as BackdropFilterLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    final origin = localToGlobal(Offset.zero);
    // Uniform order matches liquid_glass.frag after the engine-supplied
    // uSize (2 floats): uOrigin, uRegionSize, uDpr, uRadius, uDark,
    // uRefraction.
    final values = <double>[
      origin.dx * dpr,
      origin.dy * dpr,
      size.width * dpr,
      size.height * dpr,
      dpr,
      radius,
      dark ? 1 : 0,
      refraction,
    ];
    for (var i = 0; i < values.length; i++) {
      shader.setFloat(i + 2, values[i]);
    }
    (layer ??= BackdropFilterLayer()).filter = ui.ImageFilter.shader(shader);
    context.pushLayer(layer!, super.paint, offset);
  }
}
