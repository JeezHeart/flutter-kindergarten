import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class LetterTracingGame extends StatefulWidget {
  const LetterTracingGame({Key? key}) : super(key: key);

  @override
  State<LetterTracingGame> createState() => _LetterTracingGameState();
}

class _LetterTracingGameState extends State<LetterTracingGame> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final List<String> _letters = List.generate(26, (i) => String.fromCharCode(65 + i));

  int _currentIndex = 0;
  final List<Offset> _userPoints = [];
  bool _isChecking = false;
  bool _lastTraceGood = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String get _currentLetter => _letters[_currentIndex];

  Future<void> _playSound(String sound) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('audio/sounds/$sound.mp3'));
    } catch (_) {}
  }

  void _clearDrawing() {
    setState(() {
      _userPoints.clear();
      _lastTraceGood = false;
    });
  }

  void _nextLetter() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _letters.length;
      _userPoints.clear();
      _lastTraceGood = false;
    });
  }

  void _previousLetter() {
    setState(() {
      _currentIndex = (_currentIndex - 1) % _letters.length;
      if (_currentIndex < 0) _currentIndex += _letters.length;
      _userPoints.clear();
      _lastTraceGood = false;
    });
  }

  void _onPanStart(DragStartDetails details, BoxConstraints constraints) {
    final localPos = _toCanvasSpace(details.localPosition, constraints);
    setState(() {
      _userPoints
        ..clear()
        ..add(localPos);
      _lastTraceGood = false;
    });
  }

  void _onPanUpdate(DragUpdateDetails details, BoxConstraints constraints) {
    final localPos = _toCanvasSpace(details.localPosition, constraints);
    setState(() {
      _userPoints.add(localPos);
    });
  }

  Offset _toCanvasSpace(Offset pos, BoxConstraints constraints) {
    final w = constraints.maxWidth;
    final h = constraints.maxHeight;
    return Offset(pos.dx / w, pos.dy / h);
  }

  List<Offset> _buildIdealPath(String letter) {
    final List<Offset> points = [];
    const int steps = 40;
    const double padding = 0.15;
    const double width = 1 - 2 * padding;
    const double height = 1 - 2 * padding;

    if (letter == 'A') {
      // Simple triangle A: left bottom -> top -> right bottom
      final left = Offset(padding + width * 0.2, padding + height * 0.85);
      final top = Offset(padding + width * 0.5, padding + height * 0.15);
      final right = Offset(padding + width * 0.8, padding + height * 0.85);

      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = left.dx + (top.dx - left.dx) * t;
        final y = left.dy + (top.dy - left.dy) * t;
        points.add(Offset(x, y));
      }

      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = top.dx + (right.dx - top.dx) * t;
        final y = top.dy + (right.dy - top.dy) * t;
        points.add(Offset(x, y));
      }

      // Crossbar in the middle
      final barLeft = Offset(padding + width * 0.32, padding + height * 0.5);
      final barRight = Offset(padding + width * 0.68, padding + height * 0.5);
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = barLeft.dx + (barRight.dx - barLeft.dx) * t;
        final y = barLeft.dy + (barRight.dy - barLeft.dy) * t;
        points.add(Offset(x, y));
      }
    } else if (letter == 'B') {
      // Vertical spine
      final top = Offset(padding + width * 0.25, padding + height * 0.15);
      final bottom = Offset(padding + width * 0.25, padding + height * 0.85);
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = top.dx;
        final y = top.dy + (bottom.dy - top.dy) * t;
        points.add(Offset(x, y));
      }

      // Upper bump (semi-circle)
      final cx1 = padding + width * 0.25;
      final cy1 = padding + height * 0.35;
      final r1x = width * 0.23;
      final r1y = height * 0.17;
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final angle = pi * t - pi / 2; // semi-circle
        final x = cx1 + r1x * cos(angle);
        final y = cy1 + r1y * sin(angle);
        points.add(Offset(x, y));
      }

      // Lower bump (semi-circle)
      final cx2 = padding + width * 0.25;
      final cy2 = padding + height * 0.7;
      final r2x = width * 0.25;
      final r2y = height * 0.18;
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final angle = pi * t - pi / 2;
        final x = cx2 + r2x * cos(angle);
        final y = cy2 + r2y * sin(angle);
        points.add(Offset(x, y));
      }
    } else {
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final angle = 2 * pi * t;
        final cx = 0.5;
        final cy = 0.5;
        final rx = width * 0.35;
        final ry = height * 0.35;
        final x = cx + rx * cos(angle);
        final y = cy + ry * sin(angle);
        points.add(Offset(x, y));
      }
    }

    return points;
  }

  bool _isTraceGood(List<Offset> ideal, List<Offset> user) {
    if (ideal.isEmpty || user.isEmpty) return false;
    const double tolerance = 0.08;
    int inside = 0;

    for (final u in user) {
      double minDist = double.infinity;
      for (final i in ideal) {
        final d = (i - u).distance;
        if (d < minDist) minDist = d;
        if (minDist <= tolerance) break;
      }
      if (minDist <= tolerance) inside++;
    }

    final ratio = inside / user.length;
    return ratio > 0.7;
  }

  void _checkTrace() async {
    if (_isChecking || _userPoints.length < 10) return;
    setState(() {
      _isChecking = true;
    });

    final ideal = _buildIdealPath(_currentLetter);
    final good = _isTraceGood(ideal, _userPoints);

    if (good) {
      await _playSound('correct');
    } else {
      await _playSound('wrong');
    }

    setState(() {
      _lastTraceGood = good;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          '✏️ Letter Tracing',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFB2DFDB), Color(0xFFE0F2F1)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _previousLetter,
                  icon: const Icon(Icons.chevron_left),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    'Trace: \'$_currentLetter${_currentLetter.toLowerCase()}\'',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _nextLetter,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_lastTraceGood)
              const Text(
                'Great tracing!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              )
            else
              const SizedBox(height: 22),
            const SizedBox(height: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      onPanStart: (d) => _onPanStart(d, constraints),
                      onPanUpdate: (d) => _onPanUpdate(d, constraints),
                      onPanEnd: (_) => _checkTrace(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          painter: _LetterTracingPainter(
                            letter: _currentLetter,
                            userPoints: _userPoints,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _clearDrawing,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Clear'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _isChecking ? null : _checkTrace,
                    icon: const Icon(Icons.check),
                    label: const Text('Check'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LetterTracingPainter extends CustomPainter {
  final String letter;
  final List<Offset> userPoints;

  _LetterTracingPainter({
    required this.letter,
    required this.userPoints,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final idealPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final userPaint = Paint()
      ..color = Colors.teal
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final ideal = _buildIdealPathForSize(letter, size);
    for (int i = 0; i < ideal.length - 1; i++) {
      canvas.drawLine(ideal[i], ideal[i + 1], idealPaint);
    }

    for (int i = 0; i < userPoints.length - 1; i++) {
      final p1 = Offset(userPoints[i].dx * size.width, userPoints[i].dy * size.height);
      final p2 = Offset(userPoints[i + 1].dx * size.width, userPoints[i + 1].dy * size.height);
      canvas.drawLine(p1, p2, userPaint);
    }
  }

  List<Offset> _buildIdealPathForSize(String letter, Size size) {
    final normalized = _LetterTracingGameState()._buildIdealPath(letter);
    return normalized
        .map((p) => Offset(p.dx * size.width, p.dy * size.height))
        .toList(growable: false);
  }

  @override
  bool shouldRepaint(covariant _LetterTracingPainter oldDelegate) {
    return oldDelegate.letter != letter || oldDelegate.userPoints != userPoints;
  }
}

class ColoringBookGame extends StatefulWidget {
  const ColoringBookGame({Key? key}) : super(key: key);

  @override
  State<ColoringBookGame> createState() => _ColoringBookGameState();
}

class _ColorRegion {
  final Rect rect;
  final Color? color;

  const _ColorRegion({required this.rect, this.color});

  _ColorRegion copyWith({Rect? rect, Color? color}) {
    return _ColorRegion(
      rect: rect ?? this.rect,
      color: color ?? this.color,
    );
  }
}

class _ColoringBookGameState extends State<ColoringBookGame> {
  final List<Color> _palette = const [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.pink,
    Colors.brown,
  ];

  Color _selectedColor = Colors.red;
  late List<_ColorRegion> _regions;

  @override
  void initState() {
    super.initState();
    _regions = [];
  }

  void _handleTapDown(TapDownDetails details) {
    final pos = details.localPosition;
    setState(() {
      for (int i = 0; i < _regions.length; i++) {
        if (_regions[i].rect.contains(pos)) {
          _regions[i] = _regions[i].copyWith(color: _selectedColor);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        title: const Text(
          '🎨 Coloring Book',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE0F7), Color(0xFFFFF3E0)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            const Text(
              'Tap a color, then tap an area to fill it!',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            // Palette
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _palette
                    .map(
                      (c) => GestureDetector(
                        onTap: () => setState(() => _selectedColor = c),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColor == c
                                  ? Colors.black
                                  : Colors.white,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (_regions.isEmpty) {
                      final double w = constraints.maxWidth;
                      final double h = constraints.maxHeight;
                      final double cellW = w / 3;
                      final double cellH = h / 3;

                      _regions = [];
                      for (int row = 0; row < 3; row++) {
                        for (int col = 0; col < 3; col++) {
                          final rect = Rect.fromLTWH(
                            col * cellW + 8,
                            row * cellH + 8,
                            cellW - 16,
                            cellH - 16,
                          );
                          _regions.add(_ColorRegion(rect: rect));
                        }
                      }
                    }

                    return GestureDetector(
                      onTapDown: (d) => _handleTapDown(d),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: CustomPaint(
                          painter: _ColoringBookPainter(regions: _regions),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColoringBookPainter extends CustomPainter {
  final List<_ColorRegion> regions;

  _ColoringBookPainter({required this.regions});

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final region in regions) {
      final fillPaint = Paint()
        ..color = region.color ?? Colors.transparent
        ..style = PaintingStyle.fill;

      canvas.drawRect(region.rect, fillPaint);
      canvas.drawRect(region.rect, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ColoringBookPainter oldDelegate) {
    return oldDelegate.regions != regions;
  }
}
