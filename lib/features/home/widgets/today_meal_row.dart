import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/menu_model.dart';
import '../../../models/attendance_record_model.dart';

// Katori background colors cycling through for different food items
const List<Color> _katoriColors = [
  Color(0xFFE8C066), // golden yellow — dal
  Color(0xFF7BAC5E), // green — sabzi
  Color(0xFFF4A553), // orange — curry
  Color(0xFFF8F4EC), // off-white — raita / dahi
  Color(0xFFD4522A), // red-orange — achar / chutney
  Color(0xFFB8975A), // warm brown — roti / mixed
  Color(0xFF6BAACD), // blue — rice / kheer
  Color(0xFFD4A0C0), // pink — sweet / halwa
];

class TodayMealRow extends StatefulWidget {
  final MenuModel? menu;
  final AttendanceRecordModel? attendance;
  final VoidCallback? onRateTap;

  const TodayMealRow({super.key, this.menu, this.attendance, this.onRateTap});

  @override
  State<TodayMealRow> createState() => _TodayMealRowState();
}

class _TodayMealRowState extends State<TodayMealRow>
    with SingleTickerProviderStateMixin {
  bool _showingLunch = true;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _switchMeal(bool toLunch) {
    if (_showingLunch == toLunch) return;
    _animCtrl.reverse().then((_) {
      setState(() => _showingLunch = toLunch);
      _animCtrl.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    const retroSurface = Color(0xFFFFFDF8);
    const retroGold = Color(0xFFD68B23);
    const retroCream = Color(0xFF2B2013);
    const retroSurface2 = Color(0xFFF1E7D4);
    const retroMuted = Color(0xFF8A7A62);

    // Prefer the explicit items list. If that's empty but the owner typed a
    // label (e.g. "Aaloo Gobhi, Dal, Roti"), split the label by comma so the
    // katoris still show up.
    List<String> resolveItems(List<String> itemsList, String label) {
      final trimmed = itemsList.where((e) => e.trim().isNotEmpty).toList();
      if (trimmed.isNotEmpty) return trimmed;
      // Fall back: split the label on commas
      final fromLabel = label
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      return fromLabel;
    }

    final morningLabel = widget.menu?.morningLabel ?? '';
    final eveningLabel = widget.menu?.eveningLabel ?? '';

    final items = _showingLunch
        ? resolveItems(widget.menu?.morningItems ?? [], morningLabel)
        : resolveItems(widget.menu?.eveningItems ?? [], eveningLabel);

    final status = _showingLunch
        ? (widget.attendance?.morningStatus ?? 'pending')
        : (widget.attendance?.eveningStatus ?? 'pending');

    final label = _showingLunch
        ? (morningLabel.isNotEmpty ? morningLabel : null)
        : (eveningLabel.isNotEmpty ? eveningLabel : null);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: retroSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0x172B2013), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2B2013),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aaj ka thali',
                style: GoogleFonts.fraunces(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: retroCream,
                ),
              ),
              if (widget.onRateTap != null)
                GestureDetector(
                  onTap: widget.onRateTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Check menu',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: retroGold,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(Icons.chevron_right,
                          size: 12, color: retroGold),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Lunch / Dinner pill switcher ──
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: retroSurface2,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTab('🌅 Lunch', true, retroGold, retroSurface2,
                    retroMuted),
                const SizedBox(width: 4),
                _buildTab('🌙 Dinner', false, retroGold, retroSurface2,
                    retroMuted),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Animated Thali ──
          FadeTransition(
            opacity: _fadeAnim,
            child: _ShahiThali(
              items: items,
              overallLabel: label,
              attendanceStatus: status,
              isMorning: _showingLunch,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String text, bool isLunch, Color activeGold,
      Color inactiveBg, Color inactiveFg) {
    final selected = _showingLunch == isLunch;
    return GestureDetector(
      onTap: () => _switchMeal(isLunch),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeGold : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: activeGold.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFF2A1B08) : inactiveFg,
          ),
        ),
      ),
    );
  }
}

/// The actual thali plate widget — adapts katori count to the item list
class _ShahiThali extends StatelessWidget {
  final List<String> items;
  final String? overallLabel;
  final String attendanceStatus;
  final bool isMorning;

  const _ShahiThali({
    required this.items,
    required this.overallLabel,
    required this.attendanceStatus,
    required this.isMorning,
  });

  @override
  Widget build(BuildContext context) {
    // Trim empty strings, take max 8 items
    final cleaned = items.where((e) => e.trim().isNotEmpty).take(8).toList();
    final count = cleaned.isEmpty ? 0 : cleaned.length;

    const plateSize = 260.0;
    const cx = plateSize / 2;
    const cy = plateSize / 2;

    // Katori placement radius based on count
    final double katoriRadius = count <= 3 ? 72.0 : 85.0;
    final double katoriSize = count <= 3 ? 66.0 : 58.0;

    // Status colors
    Color statusRingColor;
    String statusLabel;
    switch (attendanceStatus) {
      case 'ate':
        statusRingColor = const Color(0xFFD68B23);
        statusLabel = 'Khaya ✓';
        break;
      case 'leave':
        statusRingColor = const Color(0xFF5C7A3E);
        statusLabel = 'On Leave 🏖️';
        break;
      case 'skip':
        statusRingColor = const Color(0xFFC2492F);
        statusLabel = 'Skipped';
        break;
      default:
        statusRingColor = const Color(0xFFAE9C81);
        statusLabel = 'Pending';
    }

    return Column(
      children: [
        Center(
          child: SizedBox(
            width: plateSize,
            height: plateSize,
            child: Stack(
              children: [
                // Plate background
                CustomPaint(
                  size: const Size(plateSize, plateSize),
                  painter: _ShahiThaliBgPainter(),
                ),

                // Katoris
                if (count == 0)
                  // No items set — show empty plate message
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🍽️',
                            style: const TextStyle(fontSize: 36)),
                        const SizedBox(height: 6),
                        Text(
                          'Menu not set\nby owner yet',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: const Color(0xFF8A7A62),
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else ...[
                  // Arrange katoris equally spaced in a circle
                  ...List.generate(count, (i) {
                    final angle = (2 * math.pi * i / count) - math.pi / 2;
                    final x = cx + katoriRadius * math.cos(angle);
                    final y = cy + katoriRadius * math.sin(angle);

                    return Positioned(
                      left: x - katoriSize / 2,
                      top: y - katoriSize / 2,
                      child: _buildKatori(
                        label: cleaned[i],
                        color: _katoriColors[i % _katoriColors.length],
                        size: katoriSize,
                      ),
                    );
                  }),

                  // Centre piece
                  Positioned(
                    left: cx - 32,
                    top: cy - 32,
                    child: _buildCenterPiece(),
                  ),
                ],
              ],
            ),
          ),
        ),

        // ── Status legend ──
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusRingColor,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${isMorning ? "Lunch" : "Dinner"} · $statusLabel',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: statusRingColor,
              ),
            ),
          ],
        ),
        if (count > 0) ...[
          const SizedBox(height: 4),
          Text(
            '$count items in today\'s thali',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: const Color(0xFFAE9C81),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildKatori(
      {required String label, required Color color, required double size}) {
    final bool isLight = color.computeLuminance() > 0.55;
    final textColor =
        isLight ? const Color(0xFF3A2609) : const Color(0xFFFFFDF8);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: const Color(0xFFB8975A),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.6),
            blurRadius: 4,
            offset: const Offset(-2, -2),
          ),
        ],
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: textColor,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 2,
            ),
          ],
        ),
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildCenterPiece() {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0xFFFAF0D8), Color(0xFFEDD9B0)],
          center: Alignment(-0.3, -0.3),
          radius: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x202B2013),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Text('🫓', style: TextStyle(fontSize: 28)),
    );
  }
}

/// Draws the shahi brass thali base plate
class _ShahiThaliBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.width / 2;
    final rimR = outerR - 2;
    final plateR = outerR - 13;
    final grooveR = plateR - 9;

    // Drop shadow
    canvas.drawCircle(
      Offset(cx, cy + 6),
      outerR,
      Paint()
        ..color = const Color(0x30B8975A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Outer brass rim
    canvas.drawCircle(
      Offset(cx, cy),
      rimR,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFFEDD06A),
            Color(0xFFB8975A),
            Color(0xFFC9A55E),
            Color(0xFF8B6A30),
          ],
          stops: [0.0, 0.4, 0.7, 1.0],
          center: Alignment(-0.3, -0.3),
          radius: 0.9,
        ).createShader(
            Rect.fromCircle(center: Offset(cx, cy), radius: outerR)),
    );

    // Inner plate surface
    canvas.drawCircle(
      Offset(cx, cy),
      plateR,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFFFEFAF0),
            Color(0xFFF8EDD5),
            Color(0xFFEDD9B0),
            Color(0xFFDFC485),
          ],
          stops: [0.0, 0.4, 0.75, 1.0],
          center: Alignment(-0.25, -0.25),
          radius: 0.85,
        ).createShader(
            Rect.fromCircle(center: Offset(cx, cy), radius: plateR)),
    );

    // Inner groove ring
    canvas.drawCircle(
      Offset(cx, cy),
      grooveR,
      Paint()
        ..color = const Color(0xFFB8975A).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Shine highlight arcs
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx - 10, cy - 10), radius: outerR * 0.55),
      math.pi + 0.3,
      0.9,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: outerR * 0.82),
      math.pi + 0.5,
      0.7,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
