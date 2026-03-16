import 'dart:math';
import 'package:flutter/material.dart';

class Offset3D {
  final double x, y, z;
  const Offset3D(this.x, this.y, this.z);
}

enum ShapeKind { octahedron, tetrahedron }

class Shape3D {
  double x, y, z, vx, vy, rx, ry, rz, drx, dry;
  final Color color;
  final ShapeKind kind;
  final double size;

  static const _palette = [
    Color(0xFFF97316),
    Color(0xFF3B82F6),
    Color(0xFF22C55E),
    Color(0xFFA855F7),
    Color(0xFFEF4444),
    Color(0xFFFBBF24),
    Color(0xFF06B6D4),
    Color(0xFFEC4899),
  ];

  Shape3D(Random rng)
    : x = (rng.nextDouble() - 0.5) * 12,
      y = (rng.nextDouble() - 0.5) * 14,
      z = (rng.nextDouble() - 0.5) * 4 - 2,
      vx = (rng.nextDouble() - 0.5) * 0.015,
      vy = (rng.nextDouble() - 0.5) * 0.012,
      rx = rng.nextDouble() * pi * 2,
      ry = rng.nextDouble() * pi * 2,
      rz = 0,
      drx = (rng.nextDouble() - 0.5) * 0.02,
      dry = (rng.nextDouble() - 0.5) * 0.018,
      color = _palette[rng.nextInt(_palette.length)],
      kind = rng.nextBool() ? ShapeKind.octahedron : ShapeKind.tetrahedron,
      size = 0.35 + rng.nextDouble() * 0.45;

  void tick() {
    x += vx;
    y += vy;
    rx += drx;
    ry += dry;
    if (x > 7) x = -7;
    if (x < -7) x = 7;
    if (y > 9) y = -9;
    if (y < -9) y = 9;
  }

  static Offset3D _rotX(Offset3D p, double a) =>
      Offset3D(p.x, p.y * cos(a) - p.z * sin(a), p.y * sin(a) + p.z * cos(a));
  static Offset3D _rotY(Offset3D p, double a) =>
      Offset3D(p.x * cos(a) + p.z * sin(a), p.y, -p.x * sin(a) + p.z * cos(a));

  Offset project(Offset3D pt, Size s) {
    const fov = 500.0, camZ = 8.0;
    final w = _rotY(_rotX(pt, rx), ry);
    final dz = camZ - (w.z + z);
    if (dz <= 0) return const Offset(-9999, -9999);
    final sc = fov / dz * (s.shortestSide / 300);
    return Offset(s.width / 2 + (w.x + x) * sc, s.height / 2 - (w.y + y) * sc);
  }
}

class GlowDot {
  double x, y, z, opacity, dOpacity;
  GlowDot(Random rng)
    : x = (rng.nextDouble() - 0.5) * 14,
      y = (rng.nextDouble() - 0.5) * 16,
      z = (rng.nextDouble() - 0.5) * 3 - 3,
      opacity = rng.nextDouble(),
      dOpacity = (rng.nextDouble() * 0.005 + 0.002) * (rng.nextBool() ? 1 : -1);

  void tick() {
    opacity += dOpacity;
    if (opacity > 0.6 || opacity < 0.05) dOpacity = -dOpacity;
  }
}

class PremiumBackgroundPainter extends CustomPainter {
  final List<Shape3D> shapes;
  final List<GlowDot> dots;
  final double t;

  PremiumBackgroundPainter({
    required this.shapes,
    required this.dots,
    required this.t,
  });

  static const _oV = [
    Offset3D(1, 0, 0),
    Offset3D(-1, 0, 0),
    Offset3D(0, 1, 0),
    Offset3D(0, -1, 0),
    Offset3D(0, 0, 1),
    Offset3D(0, 0, -1),
  ];
  static const _oF = [
    [0, 2, 4],
    [0, 4, 3],
    [0, 3, 5],
    [0, 5, 2],
    [1, 4, 2],
    [1, 3, 4],
    [1, 5, 3],
    [1, 2, 5],
  ];

  static final _tV = [
    Offset3D(0, 1, 0),
    Offset3D(2 * sqrt(2.0) / 3, -1.0 / 3, 0),
    Offset3D(-sqrt(2.0) / 3, -1.0 / 3, sqrt(2.0 / 3)),
    Offset3D(-sqrt(2.0) / 3, -1.0 / 3, -sqrt(2.0 / 3)),
  ];
  static const _tF = [
    [0, 1, 2],
    [0, 2, 3],
    [0, 3, 1],
    [1, 3, 2],
  ];

  Offset _proj(Offset3D p, Size s) {
    const fov = 500.0, camZ = 8.0;
    final dz = camZ - p.z;
    if (dz <= 0) return const Offset(-9999, -9999);
    final sc = fov / dz * (s.shortestSide / 300);
    return Offset(s.width / 2 + p.x * sc, s.height / 2 - p.y * sc);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0A0D12),
    );


    // Checklist for Phase 6: Final Polish & Debugging
    // - [x] Fix syntax errors in `WorkerListScreen` (Slidable child issues)
    // - [x] Restore missing `_AttendanceBar` on `DashboardScreen`
    // - [x] Apply `PremiumBackground` to all detail and edit screens
    // - [x] Resolve all remaining compilation errors (Syntax, Brackets, Imports)
    // - [x] Final build verification (flutter analyze)
    // - [x] Summary card and slidable fixes
    // - [ ] Final build stabilization

    for (final sh in shapes) {
      final verts = sh.kind == ShapeKind.octahedron ? _oV : _tV;
      final faces = sh.kind == ShapeKind.octahedron ? _oF : _tF;

      final scaled = verts
          .map((v) => Offset3D(v.x * sh.size, v.y * sh.size, v.z * sh.size))
          .toList();
      final proj = scaled.map((v) => sh.project(v, size)).toList();

      for (final face in faces) {
        final p0 = proj[face[0]], p1 = proj[face[1]], p2 = proj[face[2]];
        final cross =
            (p1.dx - p0.dx) * (p2.dy - p0.dy) -
            (p1.dy - p0.dy) * (p2.dx - p0.dx);
        if (cross > 0) continue;

        final v0 = scaled[face[0]], v1 = scaled[face[1]], v2 = scaled[face[2]];
        final ex = v1.x - v0.x, ey = v1.y - v0.y, ez = v1.z - v0.z;
        final fx = v2.x - v0.x, fy = v2.y - v0.y, fz = v2.z - v0.z;
        var nx = ey * fz - ez * fy,
            ny = ez * fx - ex * fz,
            nz = ex * fy - ey * fx;
        final nl = sqrt(nx * nx + ny * ny + nz * nz);
        if (nl > 0) {
          nx /= nl;
          ny /= nl;
          nz /= nl;
        }
        final path = Path()
          ..moveTo(p0.dx, p0.dy)
          ..lineTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..close();

        final c = sh.color;
        canvas.drawPath(
          path,
          Paint()
            ..color = Color.fromARGB(
              140,
              (c.r * 255.0).round().clamp(0, 255),
              (c.g * 255.0).round().clamp(0, 255),
              (c.b * 255.0).round().clamp(0, 255),
            )
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = c.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8,
        );
      }
    }

    final dp = Paint();
    for (final d in dots) {
      const fov = 500.0, camZ = 8.0;
      final dz = camZ - d.z;
      if (dz <= 0) continue;
      final sc = fov / dz * (size.shortestSide / 300);
      final sx = size.width / 2 + d.x * sc;
      final sy = size.height / 2 - d.y * sc;
      dp.color = const Color(0xFFF97316).withValues(alpha: d.opacity * 0.4);
      canvas.drawCircle(Offset(sx, sy), 2.5, dp);
    }

    final bp = Paint()
      ..color = const Color(0xFFF97316).withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const hw = 7.0, hh = 9.0, hd = 4.0;
    final corners = <Offset3D>[
      for (var sx in [-1, 1])
        for (var sy in [-1, 1])
          for (var sz in [-1, 1]) Offset3D(sx * hw, sy * hh, sz * hd - 2),
    ];
    const edges = [
      [0, 1],
      [2, 3],
      [4, 5],
      [6, 7],
      [0, 2],
      [1, 3],
      [4, 6],
      [5, 7],
      [0, 4],
      [1, 5],
      [2, 6],
      [3, 7],
    ];
    for (final e in edges) {
      canvas.drawLine(
        _proj(corners[e[0]], size),
        _proj(corners[e[1]], size),
        bp,
      );
    }
  }

  @override
  bool shouldRepaint(PremiumBackgroundPainter old) => true;
}

class PremiumBackground extends StatefulWidget {
  final Widget child;
  const PremiumBackground({super.key, required this.child});

  @override
  State<PremiumBackground> createState() => _PremiumBackgroundState();
}

class _PremiumBackgroundState extends State<PremiumBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<Shape3D> _shapes;
  late List<GlowDot> _dots;
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _shapes = List.generate(10, (_) => Shape3D(_rng));
    _dots = List.generate(60, (_) => GlowDot(_rng));
    _ctrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat()
          ..addListener(() {
            for (final s in _shapes) {
              s.tick();
            }
            for (final d in _dots) {
              d.tick();
            }
            setState(() {});
          });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.35,
            child: CustomPaint(
              painter: PremiumBackgroundPainter(
                shapes: _shapes,
                dots: _dots,
                t: _ctrl.value,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
