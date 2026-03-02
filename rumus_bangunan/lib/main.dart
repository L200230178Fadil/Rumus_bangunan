import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const VolumeCalculatorApp());
}

class VolumeCalculatorApp extends StatelessWidget {
  const VolumeCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulator Volume',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A1A2E),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<Map<String, dynamic>> _shapes = [
    {
      'name': 'Kubus',
      'icon': Icons.crop_square_rounded,
      'color': const Color(0xFF6C63FF),
      'gradient': [const Color(0xFF6C63FF), const Color(0xFF3F3D97)],
    },
    {
      'name': 'Tabung',
      'icon': Icons.circle_outlined,
      'color': const Color(0xFF00BFA5),
      'gradient': [const Color(0xFF00BFA5), const Color(0xFF00796B)],
    },
    {
      'name': 'Kerucut',
      'icon': Icons.change_history_rounded,
      'color': const Color(0xFFFF6584),
      'gradient': [const Color(0xFFFF6584), const Color(0xFFC2185B)],
    },
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onShapeSelected(int index) {
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
      _animController.reset();
      _animController.forward();
    }
  }

  Widget _buildCalculatorPage() {
    switch (_selectedIndex) {
      case 0:
        return KubusCalculator(key: const ValueKey(0));
      case 1:
        return TabungCalculator(key: const ValueKey(1));
      case 2:
        return KerucutCalculator(key: const ValueKey(2));
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final shape = _shapes[_selectedIndex];
    final gradient = shape['gradient'] as List<Color>;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kalkulator',
                    style: TextStyle(
                      color: Color(0xFF888899),
                      fontSize: 14,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Volume Bangun Ruang',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Shape Selector
                  Row(
                    children: List.generate(_shapes.length, (i) {
                      final s = _shapes[i];
                      final isSelected = _selectedIndex == i;
                      final g = s['gradient'] as List<Color>;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _onShapeSelected(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? LinearGradient(colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight)
                                  : null,
                              color: isSelected ? null : const Color(0xFF1E1E30),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: isSelected
                                  ? [BoxShadow(color: g[0].withOpacity(0.4), blurRadius: 16, spreadRadius: 0, offset: const Offset(0, 4))]
                                  : [],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  s['icon'] as IconData,
                                  color: isSelected ? Colors.white : const Color(0xFF666680),
                                  size: 22,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  s['name'] as String,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : const Color(0xFF666680),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: _buildCalculatorPage(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== KUBUS ====================
class KubusCalculator extends StatefulWidget {
  const KubusCalculator({super.key});

  @override
  State<KubusCalculator> createState() => _KubusCalculatorState();
}

class _KubusCalculatorState extends State<KubusCalculator> {
  final _sisiController = TextEditingController();
  double? _result;
  String _formula = 'V = s³';

  void _calculate() {
    final s = double.tryParse(_sisiController.text);
    if (s != null && s > 0) {
      setState(() {
        _result = s * s * s;
        _formula = 'V = $s³ = ${_result!.toStringAsFixed(2)} cm³';
      });
    }
  }

  void _reset() {
    _sisiController.clear();
    setState(() {
      _result = null;
      _formula = 'V = s³';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _ShapeVisual3D(shapeType: 'kubus', color: const Color(0xFF6C63FF)),
          const SizedBox(height: 24),
          _FormulaCard(formula: 'V = s³', description: 's = sisi kubus', color: const Color(0xFF6C63FF)),
          const SizedBox(height: 20),
          _InputField(
            controller: _sisiController,
            label: 'Sisi (s)',
            hint: 'Masukkan panjang sisi',
            unit: 'cm',
            color: const Color(0xFF6C63FF),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'Hitung',
                  icon: Icons.calculate_rounded,
                  gradient: const [Color(0xFF6C63FF), Color(0xFF3F3D97)],
                  onTap: _calculate,
                ),
              ),
              const SizedBox(width: 12),
              _ResetButton(onTap: _reset),
            ],
          ),
          if (_result != null) ...[
            const SizedBox(height: 20),
            _ResultCard(result: _result!, formula: _formula, color: const Color(0xFF6C63FF)),
          ],
        ],
      ),
    );
  }
}

// ==================== TABUNG ====================
class TabungCalculator extends StatefulWidget {
  const TabungCalculator({super.key});

  @override
  State<TabungCalculator> createState() => _TabungCalculatorState();
}

class _TabungCalculatorState extends State<TabungCalculator> {
  final _jariController = TextEditingController();
  final _tinggiController = TextEditingController();
  double? _result;
  String _formula = 'V = π × r² × t';

  void _calculate() {
    final r = double.tryParse(_jariController.text);
    final t = double.tryParse(_tinggiController.text);
    if (r != null && t != null && r > 0 && t > 0) {
      setState(() {
        _result = pi * r * r * t;
        _formula = 'V = π × $r² × $t = ${_result!.toStringAsFixed(2)} cm³';
      });
    }
  }

  void _reset() {
    _jariController.clear();
    _tinggiController.clear();
    setState(() {
      _result = null;
      _formula = 'V = π × r² × t';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _ShapeVisual3D(shapeType: 'tabung', color: const Color(0xFF00BFA5)),
          const SizedBox(height: 24),
          _FormulaCard(formula: 'V = π × r² × t', description: 'r = jari-jari, t = tinggi', color: const Color(0xFF00BFA5)),
          const SizedBox(height: 20),
          _InputField(
            controller: _jariController,
            label: 'Jari-jari (r)',
            hint: 'Masukkan jari-jari',
            unit: 'cm',
            color: const Color(0xFF00BFA5),
          ),
          const SizedBox(height: 14),
          _InputField(
            controller: _tinggiController,
            label: 'Tinggi (t)',
            hint: 'Masukkan tinggi tabung',
            unit: 'cm',
            color: const Color(0xFF00BFA5),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'Hitung',
                  icon: Icons.calculate_rounded,
                  gradient: const [Color(0xFF00BFA5), Color(0xFF00796B)],
                  onTap: _calculate,
                ),
              ),
              const SizedBox(width: 12),
              _ResetButton(onTap: _reset),
            ],
          ),
          if (_result != null) ...[
            const SizedBox(height: 20),
            _ResultCard(result: _result!, formula: _formula, color: const Color(0xFF00BFA5)),
          ],
        ],
      ),
    );
  }
}

// ==================== KERUCUT ====================
class KerucutCalculator extends StatefulWidget {
  const KerucutCalculator({super.key});

  @override
  State<KerucutCalculator> createState() => _KerucutCalculatorState();
}

class _KerucutCalculatorState extends State<KerucutCalculator> {
  final _jariController = TextEditingController();
  final _tinggiController = TextEditingController();
  double? _result;
  String _formula = 'V = ⅓ × π × r² × t';

  void _calculate() {
    final r = double.tryParse(_jariController.text);
    final t = double.tryParse(_tinggiController.text);
    if (r != null && t != null && r > 0 && t > 0) {
      setState(() {
        _result = (1 / 3) * pi * r * r * t;
        _formula = 'V = ⅓ × π × $r² × $t = ${_result!.toStringAsFixed(2)} cm³';
      });
    }
  }

  void _reset() {
    _jariController.clear();
    _tinggiController.clear();
    setState(() {
      _result = null;
      _formula = 'V = ⅓ × π × r² × t';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _ShapeVisual3D(shapeType: 'kerucut', color: const Color(0xFFFF6584)),
          const SizedBox(height: 24),
          _FormulaCard(formula: 'V = ⅓ × π × r² × t', description: 'r = jari-jari alas, t = tinggi', color: const Color(0xFFFF6584)),
          const SizedBox(height: 20),
          _InputField(
            controller: _jariController,
            label: 'Jari-jari (r)',
            hint: 'Masukkan jari-jari alas',
            unit: 'cm',
            color: const Color(0xFFFF6584),
          ),
          const SizedBox(height: 14),
          _InputField(
            controller: _tinggiController,
            label: 'Tinggi (t)',
            hint: 'Masukkan tinggi kerucut',
            unit: 'cm',
            color: const Color(0xFFFF6584),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'Hitung',
                  icon: Icons.calculate_rounded,
                  gradient: const [Color(0xFFFF6584), Color(0xFFC2185B)],
                  onTap: _calculate,
                ),
              ),
              const SizedBox(width: 12),
              _ResetButton(onTap: _reset),
            ],
          ),
          if (_result != null) ...[
            const SizedBox(height: 20),
            _ResultCard(result: _result!, formula: _formula, color: const Color(0xFFFF6584)),
          ],
        ],
      ),
    );
  }
}

// ==================== SHARED WIDGETS ====================

class _ShapeVisual3D extends StatelessWidget {
  final String shapeType;
  final Color color;

  const _ShapeVisual3D({required this.shapeType, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(80, 80),
          painter: _ShapePainter(shapeType: shapeType, color: color),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  final String shapeType;
  final Color color;

  _ShapePainter({required this.shapeType, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = color.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;

    if (shapeType == 'kubus') {
      final front = Path()
        ..moveTo(cx - 22, cy - 10)
        ..lineTo(cx + 18, cy - 10)
        ..lineTo(cx + 18, cy + 30)
        ..lineTo(cx - 22, cy + 30)
        ..close();
      canvas.drawPath(front, fillPaint);
      canvas.drawPath(front, paint);

      final top = Path()
        ..moveTo(cx - 22, cy - 10)
        ..lineTo(cx - 4, cy - 30)
        ..lineTo(cx + 36, cy - 30)
        ..lineTo(cx + 18, cy - 10)
        ..close();
      canvas.drawPath(top, fillPaint);
      canvas.drawPath(top, paint);

      final right = Path()
        ..moveTo(cx + 18, cy - 10)
        ..lineTo(cx + 36, cy - 30)
        ..lineTo(cx + 36, cy + 10)
        ..lineTo(cx + 18, cy + 30)
        ..close();
      canvas.drawPath(right, fillPaint);
      canvas.drawPath(right, paint);
    } else if (shapeType == 'tabung') {
      final topOval = Rect.fromCenter(center: Offset(cx, cy - 15), width: 50, height: 18);
      final botOval = Rect.fromCenter(center: Offset(cx, cy + 5), width: 50, height: 18);

      final body = Path()
        ..moveTo(cx - 25, cy - 15)
        ..lineTo(cx - 25, cy + 5)
        ..addArc(botOval, pi, pi)
        ..lineTo(cx + 25, cy - 15)
        ..arcTo(topOval, 0, -pi, false);
      canvas.drawPath(body, fillPaint);
      canvas.drawPath(body, paint);

      canvas.drawOval(topOval, fillPaint);
      canvas.drawOval(topOval, paint);
    } else if (shapeType == 'kerucut') {
      final baseOval = Rect.fromCenter(center: Offset(cx, cy + 22), width: 54, height: 18);

      final cone = Path()
        ..moveTo(cx, cy - 28)
        ..lineTo(cx - 27, cy + 22)
        ..arcTo(baseOval, pi, pi, false)
        ..close();
      canvas.drawPath(cone, fillPaint);
      canvas.drawPath(cone, paint);

      canvas.drawOval(baseOval, fillPaint);
      canvas.drawOval(baseOval, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FormulaCard extends StatelessWidget {
  final String formula;
  final String description;
  final Color color;

  const _FormulaCard({required this.formula, required this.description, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            formula,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(color: Color(0xFF888899), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String unit;
  final Color color;

  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFBBBBCC),
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF444455)),
            filled: true,
            fillColor: const Color(0xFF1E1E30),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: color.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: color.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: color, width: 1.5),
            ),
            suffixText: unit,
            suffixStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: gradient[0].withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}

class _ResetButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ResetButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E30),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF333350)),
        ),
        child: const Icon(Icons.refresh_rounded, color: Color(0xFF888899), size: 22),
      ),
    );
  }
}

class _ResultCard extends StatefulWidget {
  final double result;
  final String formula;
  final Color color;

  const _ResultCard({required this.result, required this.formula, required this.color});

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _scaleAnim = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.color.withOpacity(0.2), widget.color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: widget.color.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_rounded, color: widget.color, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Hasil Perhitungan',
                  style: TextStyle(color: Color(0xFFBBBBCC), fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${widget.result.toStringAsFixed(4)} cm³',
              style: TextStyle(
                color: widget.color,
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.formula,
                style: const TextStyle(color: Color(0xFF888899), fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}