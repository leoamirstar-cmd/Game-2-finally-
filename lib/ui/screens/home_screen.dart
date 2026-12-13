import 'package:flutter/material.dart';
import '../../core/models/backgammon_models.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.stats,
    required this.onStartOfflineBackgammon,
  });

  final PlayerStats stats;
  final VoidCallback onStartOfflineBackgammon;

  void _openModeSelection(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1B1612),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _ModeSelectionSheet(
          onSelectOffline: () {
            Navigator.of(sheetContext).pop();
            onStartOfflineBackgammon();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'باشگاه بازی‌های رومیزی اصیل',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFC5A467),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'تخته‌نرد شاهانه',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF5EFE6),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${stats.wins} برد · ${stats.gamesPlayed} بازی',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFA89B8C),
                    ),
                  ),
                ],
              ),
              const Divider(color: Color(0x26D4AF37), height: 28),

              // Section Header
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'بازی‌های در دسترس',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFE8DFD1),
                    ),
                  ),
                  Text(
                    'نسخه دو بعدی کلاسیک',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFA89B8C),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Featured Backgammon Card
              Material(
                color: const Color(0xFF1B1612),
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openModeSelection(context),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0x38D4AF37)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Crafted 2D Artwork Banner
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CustomPaint(
                                painter: _LuxuryBoardArtPainter(),
                              ),
                              Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x001B1612),
                                      Color(0x551B1612),
                                      Color(0xFF1B1612),
                                    ],
                                    stops: [0.0, 0.65, 1.0],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'تخته‌نرد',
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFF5EFE6),
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'گرافیک دو بعدی · قوانین کامل · آفلاین',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFFB5A798),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD4AF37),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'شروع بازی',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF14100D),
                                          ),
                                        ),
                                        SizedBox(width: 4),
                                        Icon(
                                          Icons.chevron_right,
                                          size: 18,
                                          color: Color(0xFF14100D),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'رقابت روی تخته چوبی سنتی با چیدمان استاندارد، تاس جفت، زدن مهره، بار، مارس و خروج کامل مهره‌ها بدون نیاز به اینترنت.',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.7,
                                  color: Color(0xFFC2B6A8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeSelectionSheet extends StatefulWidget {
  const _ModeSelectionSheet({required this.onSelectOffline});

  final VoidCallback onSelectOffline;

  @override
  State<_ModeSelectionSheet> createState() => _ModeSelectionSheetState();
}

class _ModeSelectionSheetState extends State<_ModeSelectionSheet> {
  bool _showOnlineNotice = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0x40D4AF37),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'انتخاب حالت تخته‌نرد',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF5EFE6),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'نحوه بازی خود را مشخص کنید',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA89B8C),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Color(0xFFA89B8C)),
                  tooltip: 'بستن',
                ),
              ],
            ),
            const Divider(color: Color(0x26D4AF37), height: 24),

            // Offline Option (Active)
            Material(
              color: const Color(0xFF241C14),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: widget.onSelectOffline,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x66D4AF37)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0x26D4AF37),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          color: Color(0xFFE5C158),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'بازی آفلاین',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFF5EFE6),
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'رقابت در برابر هوش مصنوعی بدون اینترنت',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFC2B6A8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: Color(0xFFE5C158),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Online Option (Upcoming)
            Material(
              color: const Color(0xFF15110E),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() {
                    _showOnlineNotice = true;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x1AFFFFFF)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0x0DFFFFFF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.public,
                          color: Color(0xFF8E8275),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'بازی آنلاین',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFD6CBC0),
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'رقابت با بازیکنان دیگر · به‌زودی فعال می‌شود',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8E8275),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.lock_outline,
                        size: 20,
                        color: Color(0xFF6F655B),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (_showOnlineNotice) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF241C14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x33D4AF37)),
                ),
                child: const Text(
                  'بخش بازی آنلاین در نسخه‌های بعدی اضافه خواهد شد. فعلاً می‌توانید بازی آفلاین را با تمام قوانین استاندارد تجربه کنید.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: Color(0xFFE5C158),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LuxuryBoardArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Rich dark walnut table surface
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2E1F15), Color(0xFF1A120D)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final marginX = size.width * 0.08;
    final marginY = size.height * 0.1;
    final boardRect = Rect.fromLTWH(
      marginX,
      marginY,
      size.width - marginX * 2,
      size.height - marginY * 2,
    );

    // Outer inlaid wooden frame
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect, const Radius.circular(12)),
      Paint()..color = const Color(0xFF3E2819),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect, const Radius.circular(12)),
      Paint()
        ..color = const Color(0x55D4AF37)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final innerRect = boardRect.deflate(10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(6)),
      Paint()..color = const Color(0xFF1E1510),
    );

    final barWidth = innerRect.width * 0.06;
    final halfWidth = (innerRect.width - barWidth) / 2;

    // Draw 24 classic triangular points
    for (var half = 0; half < 2; half++) {
      final startX = innerRect.left + half * (halfWidth + barWidth);
      final ptWidth = halfWidth / 6;

      for (var i = 0; i < 6; i++) {
        final x = startX + i * ptWidth;
        final isDark = (i + half) % 2 == 0;
        final topPaint = Paint()
          ..color = isDark ? const Color(0xFF602C1D) : const Color(0xFFD5BE96);
        final botPaint = Paint()
          ..color = isDark ? const Color(0xFFD5BE96) : const Color(0xFF602C1D);

        final topTri = Path()
          ..moveTo(x + 1, innerRect.top)
          ..lineTo(x + ptWidth - 1, innerRect.top)
          ..lineTo(x + ptWidth / 2, innerRect.top + innerRect.height * 0.41)
          ..close();
        canvas.drawPath(topTri, topPaint);

        final botTri = Path()
          ..moveTo(x + 1, innerRect.bottom)
          ..lineTo(x + ptWidth - 1, innerRect.bottom)
          ..lineTo(x + ptWidth / 2, innerRect.bottom - innerRect.height * 0.41)
          ..close();
        canvas.drawPath(botTri, botPaint);
      }
    }

    // Center Bar + Brass Hinges
    final barRect = Rect.fromLTWH(
      innerRect.left + halfWidth,
      innerRect.top,
      barWidth,
      innerRect.height,
    );
    canvas.drawRect(barRect, Paint()..color = const Color(0xFF332014));
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(barRect.center.dx, barRect.top + innerRect.height * 0.25),
        width: barWidth * 0.55,
        height: 12,
      ),
      Paint()..color = const Color(0xFFD4AF37),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(barRect.center.dx, barRect.top + innerRect.height * 0.75),
        width: barWidth * 0.55,
        height: 12,
      ),
      Paint()..color = const Color(0xFFD4AF37),
    );

    // Sample decorative ivory & ebony checkers
    final radius = (halfWidth / 6) * 0.36;
    void drawChecker(Offset c, bool white) {
      canvas.drawCircle(
        c + const Offset(0, 2),
        radius,
        Paint()..color = const Color(0x77000000),
      );
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..color = white ? const Color(0xFFF3E9D2) : const Color(0xFF231E1B),
      );
      canvas.drawCircle(
        c,
        radius * 0.7,
        Paint()
          ..color = white ? const Color(0xFFB9A682) : const Color(0x44D4AF37)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    final ptW = halfWidth / 6;
    for (var k = 0; k < 3; k++) {
      drawChecker(
        Offset(innerRect.left + ptW * 0.5, innerRect.top + radius + 4 + k * radius * 1.85),
        true,
      );
      drawChecker(
        Offset(
          innerRect.right - ptW * 0.5,
          innerRect.bottom - radius - 4 - k * radius * 1.85,
        ),
        false,
      );
    }

    // Two resting dice in center-right
    final diceCenter = Offset(innerRect.left + halfWidth * 0.5, innerRect.center.dy);
    for (var d = 0; d < 2; d++) {
      final center = diceCenter + Offset(d == 0 ? -16 : 16, d == 0 ? -4 : 6);
      final dieRect = Rect.fromCenter(center: center, width: 20, height: 20);
      canvas.drawRRect(
        RRect.fromRectAndRadius(dieRect, const Radius.circular(4)),
        Paint()..color = const Color(0xFFF5ECD8),
      );
      canvas.drawCircle(center, 2.1, Paint()..color = const Color(0xFF2B1D14));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
