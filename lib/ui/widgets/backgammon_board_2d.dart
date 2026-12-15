import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/models/backgammon_models.dart';

class BackgammonBoard2D extends StatelessWidget {
  const BackgammonBoard2D({
    super.key,
    required this.board,
    required this.isPlayerTurn,
    required this.selectedSource,
    required this.movableSources,
    required this.legalTargets,
    required this.lastMovedTo,
    required this.onSelectPoint,
    required this.onSelectBar,
    required this.onSelectBearOff,
  });

  final BoardState board;
  final bool isPlayerTurn;
  final int? selectedSource;
  final Set<int> movableSources;
  final Set<int> legalTargets;
  final int? lastMovedTo;
  final ValueChanged<int> onSelectPoint;
  final VoidCallback onSelectBar;
  final VoidCallback onSelectBearOff;

  static const _topLeftIndices = [12, 13, 14, 15, 16, 17];
  static const _topRightIndices = [18, 19, 20, 21, 22, 23];
  static const _bottomLeftIndices = [11, 10, 9, 8, 7, 6];
  static const _bottomRightIndices = [5, 4, 3, 2, 1, 0];

  @override
  Widget build(BuildContext context) {
    final canBearOff = legalTargets.contains(BackgammonConstants.offPoint);
    final canSelectWhiteBar =
        isPlayerTurn && movableSources.contains(BackgammonConstants.barPoint);
    final isBarSelected = selectedSource == BackgammonConstants.barPoint;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 540;
          final aspect = isWide ? 1.32 : 1.06;
          final barWidth = isWide ? 36.0 : 28.0;
          final trayWidth = isWide ? 44.0 : 34.0;

          return Container(
            padding: EdgeInsets.all(isWide ? 12 : 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF6B4A2E), width: 2),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3A2518), Color(0xFF24160E)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xAA000000),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top rail point numbers
                _RailNumbersRow(
                  leftIndices: _topLeftIndices,
                  rightIndices: _topRightIndices,
                  barWidth: barWidth,
                  trayWidth: trayWidth,
                  barLabel: 'بار',
                  trayLabel: 'خروج',
                ),
                const SizedBox(height: 4),
                AspectRatio(
                  aspectRatio: aspect,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A120D),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF120B07)),
                    ),
                    child: Row(
                      children: [
                        // Left Half (13..18 top, 12..7 bottom)
                        Expanded(
                          child: _BoardHalf(
                            topIndices: _topLeftIndices,
                            bottomIndices: _bottomLeftIndices,
                            board: board,
                            isPlayerTurn: isPlayerTurn,
                            selectedSource: selectedSource,
                            movableSources: movableSources,
                            legalTargets: legalTargets,
                            lastMovedTo: lastMovedTo,
                            onSelectPoint: onSelectPoint,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Center Bar
                        _CenterBar(
                          width: barWidth,
                          whiteBar: board.whiteBar,
                          blackBar: board.blackBar,
                          isSelected: isBarSelected,
                          isSelectable: canSelectWhiteBar,
                          onTap: onSelectBar,
                        ),
                        const SizedBox(width: 4),
                        // Right Half (19..24 top, 6..1 bottom)
                        Expanded(
                          child: _BoardHalf(
                            topIndices: _topRightIndices,
                            bottomIndices: _bottomRightIndices,
                            board: board,
                            isPlayerTurn: isPlayerTurn,
                            selectedSource: selectedSource,
                            movableSources: movableSources,
                            legalTargets: legalTargets,
                            lastMovedTo: lastMovedTo,
                            onSelectPoint: onSelectPoint,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Bear-Off Tray
                        _BearOffColumn(
                          width: trayWidth,
                          whiteBorneOff: board.whiteBorneOff,
                          blackBorneOff: board.blackBorneOff,
                          canBearOffTarget: canBearOff,
                          onTapWhiteTray: onSelectBearOff,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // Bottom rail point numbers
                _RailNumbersRow(
                  leftIndices: _bottomLeftIndices,
                  rightIndices: _bottomRightIndices,
                  barWidth: barWidth,
                  trayWidth: trayWidth,
                  barLabel: '',
                  trayLabel: 'خانه',
                  accentTrayLabel: true,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RailNumbersRow extends StatelessWidget {
  const _RailNumbersRow({
    required this.leftIndices,
    required this.rightIndices,
    required this.barWidth,
    required this.trayWidth,
    required this.barLabel,
    required this.trayLabel,
    this.accentTrayLabel = false,
  });

  final List<int> leftIndices;
  final List<int> rightIndices;
  final double barWidth;
  final double trayWidth;
  final String barLabel;
  final String trayLabel;
  final bool accentTrayLabel;

  @override
  Widget build(BuildContext context) {
    Widget buildSix(List<int> indices) {
      return Expanded(
        child: Row(
          children: indices
              .map(
                (idx) => Expanded(
                  child: Center(
                    child: Text(
                      '${idx + 1}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB89F7D),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          buildSix(leftIndices),
          SizedBox(
            width: barWidth + 8,
            child: Center(
              child: Text(
                barLabel,
                style: const TextStyle(fontSize: 9, color: Color(0xFF8E775B)),
              ),
            ),
          ),
          buildSix(rightIndices),
          SizedBox(
            width: trayWidth + 4,
            child: Center(
              child: Text(
                trayLabel,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: accentTrayLabel
                      ? const Color(0xFFC5A467)
                      : const Color(0xFF8E775B),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardHalf extends StatelessWidget {
  const _BoardHalf({
    required this.topIndices,
    required this.bottomIndices,
    required this.board,
    required this.isPlayerTurn,
    required this.selectedSource,
    required this.movableSources,
    required this.legalTargets,
    required this.lastMovedTo,
    required this.onSelectPoint,
  });

  final List<int> topIndices;
  final List<int> bottomIndices;
  final BoardState board;
  final bool isPlayerTurn;
  final int? selectedSource;
  final Set<int> movableSources;
  final Set<int> legalTargets;
  final int? lastMovedTo;
  final ValueChanged<int> onSelectPoint;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF231912),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: topIndices
                  .map(
                    (idx) => Expanded(
                      child: _PointColumn(
                        index: idx,
                        isTop: true,
                        countSigned: board.points[idx],
                        isSelected: selectedSource == idx,
                        isMovable: isPlayerTurn && movableSources.contains(idx),
                        isLegalTarget: legalTargets.contains(idx),
                        isLastMovedTo: lastMovedTo == idx,
                        onTap: () => onSelectPoint(idx),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: bottomIndices
                  .map(
                    (idx) => Expanded(
                      child: _PointColumn(
                        index: idx,
                        isTop: false,
                        countSigned: board.points[idx],
                        isSelected: selectedSource == idx,
                        isMovable: isPlayerTurn && movableSources.contains(idx),
                        isLegalTarget: legalTargets.contains(idx),
                        isLastMovedTo: lastMovedTo == idx,
                        onTap: () => onSelectPoint(idx),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PointColumn extends StatelessWidget {
  const _PointColumn({
    required this.index,
    required this.isTop,
    required this.countSigned,
    required this.isSelected,
    required this.isMovable,
    required this.isLegalTarget,
    required this.isLastMovedTo,
    required this.onTap,
  });

  final int index;
  final bool isTop;
  final int countSigned;
  final bool isSelected;
  final bool isMovable;
  final bool isLegalTarget;
  final bool isLastMovedTo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PlayerColor? color = countSigned > 0
        ? PlayerColor.white
        : (countSigned < 0 ? PlayerColor.black : null);
    final count = countSigned.abs();
    final visibleCount = min(count, 5);
    final isDarkPoint = index % 2 == 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final checkerSize = min(
            constraints.maxWidth * 0.86,
            constraints.maxHeight / 5.1,
          );
          final step = checkerSize * 0.90;

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Triangular point
              Positioned.fill(
                child: CustomPaint(
                  painter: _TrianglePointPainter(
                    isTop: isTop,
                    isDark: isDarkPoint,
                    isLegalTarget: isLegalTarget,
                  ),
                ),
              ),

              // Stacked Checkers
              if (color != null)
                for (var i = 0; i < visibleCount; i++)
                  Positioned(
                    top: isTop ? 3 + i * step : null,
                    bottom: isTop ? null : 3 + i * step,
                    child: _CheckerDisk(
                      size: checkerSize,
                      color: color,
                      isSelected: (i == visibleCount - 1) && isSelected,
                      isMovable: (i == visibleCount - 1) && isMovable,
                      overflowLabel:
                          (count > 5 && i == visibleCount - 1) ? count : null,
                    ),
                  ),

              // Legal Target Indicator Dot
              if (isLegalTarget)
                Positioned(
                  top: isTop ? null : 6,
                  bottom: isTop ? 6 : null,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF2D16B),
                      border: Border.all(
                        color: const Color(0xFF14100D),
                        width: 2,
                      ),
                    ),
                  ),
                ),

              // Last AI move marker
              if (isLastMovedTo && !isLegalTarget)
                Positioned(
                  top: isTop ? null : 6,
                  bottom: isTop ? 6 : null,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xCCE5C158),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TrianglePointPainter extends CustomPainter {
  const _TrianglePointPainter({
    required this.isTop,
    required this.isDark,
    required this.isLegalTarget,
  });

  final bool isTop;
  final bool isDark;
  final bool isLegalTarget;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (isTop) {
      path
        ..moveTo(size.width * 0.06, 0)
        ..lineTo(size.width * 0.94, 0)
        ..lineTo(size.width * 0.5, size.height * 0.90)
        ..close();
    } else {
      path
        ..moveTo(size.width * 0.06, size.height)
        ..lineTo(size.width * 0.94, size.height)
        ..lineTo(size.width * 0.5, size.height * 0.10)
        ..close();
    }

    canvas.drawPath(
      path,
      Paint()..color = isDark ? const Color(0xFF5D2D1E) : const Color(0xFFD5BF98),
    );

    if (isLegalTarget) {
      canvas.drawPath(
        path,
        Paint()..color = const Color(0x40E5C158),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFE5C158)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF241811)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrianglePointPainter oldDelegate) {
    return oldDelegate.isLegalTarget != isLegalTarget ||
        oldDelegate.isDark != isDark ||
        oldDelegate.isTop != isTop;
  }
}

class _CheckerDisk extends StatelessWidget {
  const _CheckerDisk({
    required this.size,
    required this.color,
    this.isSelected = false,
    this.isMovable = false,
    this.overflowLabel,
  });

  final double size;
  final PlayerColor color;
  final bool isSelected;
  final bool isMovable;
  final int? overflowLabel;

  @override
  Widget build(BuildContext context) {
    final isWhite = color == PlayerColor.white;

    return AnimatedScale(
      duration: const Duration(milliseconds: 140),
      scale: isSelected ? 1.12 : 1.0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF5D77A)
                : isMovable
                    ? const Color(0xFFD4AF37)
                    : (isWhite
                        ? const Color(0xFFC2B08E)
                        : const Color(0xFF4C423B)),
            width: isSelected ? 2.4 : (isMovable ? 1.8 : 1.0),
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isWhite
                ? const [Color(0xFFFBF6EA), Color(0xFFCEBA93)]
                : const [Color(0xFF3B332E), Color(0xFF14100E)],
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0x88E5C158)
                  : const Color(0x99000000),
              blurRadius: isSelected ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.64,
              height: size * 0.64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isWhite
                      ? const Color(0x88BDA982)
                      : const Color(0x44D4AF37),
                  width: 1,
                ),
              ),
            ),
            if (overflowLabel != null)
              Text(
                '$overflowLabel',
                style: TextStyle(
                  fontSize: max(9.0, size * 0.36),
                  fontWeight: FontWeight.bold,
                  color: isWhite
                      ? const Color(0xFF2B1D14)
                      : const Color(0xFFE5C158),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CenterBar extends StatelessWidget {
  const _CenterBar({
    required this.width,
    required this.whiteBar,
    required this.blackBar,
    required this.isSelected,
    required this.isSelectable,
    required this.onTap,
  });

  final double width;
  final int whiteBar;
  final int blackBar;
  final bool isSelected;
  final bool isSelectable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSelectable ? onTap : null,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE5C158)
                : const Color(0xFF120C08),
            width: isSelected ? 1.8 : 1.0,
          ),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF332116), Color(0xFF271910), Color(0xFF332116)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (blackBar > 0)
              Container(
                width: width * 0.78,
                height: width * 0.78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1E1A17),
                  border: Border.all(color: const Color(0xFF4C423B)),
                ),
                child: Center(
                  child: Text(
                    '$blackBar',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE5C158),
                    ),
                  ),
                ),
              )
            else
              const SizedBox.shrink(),

            // Brass hinge accent
            Container(
              width: 6,
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                color: const Color(0x99D4AF37),
              ),
            ),

            if (whiteBar > 0)
              Container(
                width: width * 0.78,
                height: width * 0.78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF4EAD5),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFF5D77A)
                        : isSelectable
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFFC2B08E),
                    width: isSelected || isSelectable ? 2.0 : 1.0,
                  ),
                ),
                child: Center(
                  child: Text(
                    '$whiteBar',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2B1D14),
                    ),
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class _BearOffColumn extends StatelessWidget {
  const _BearOffColumn({
    required this.width,
    required this.whiteBorneOff,
    required this.blackBorneOff,
    required this.canBearOffTarget,
    required this.onTapWhiteTray,
  });

  final double width;
  final int whiteBorneOff;
  final int blackBorneOff;
  final bool canBearOffTarget;
  final VoidCallback onTapWhiteTray;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        children: [
          // AI (Black) Borne Off
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFF16100C),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF120C08)),
              ),
              child: LayoutBuilder(
                builder: (context, c) {
                  final chipH = max(2.5, (c.maxHeight - 20) / 17.5);
                  return Column(
                    children: [
                      Text(
                        '$blackBorneOff',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFA89B8C),
                        ),
                      ),
                      const SizedBox(height: 2),
                      for (var i = 0; i < blackBorneOff; i++)
                        Container(
                          height: chipH,
                          margin: const EdgeInsets.only(bottom: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A2420),
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(
                              color: const Color(0xFF4C423B),
                              width: 0.5,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Player (White) Borne Off
          Expanded(
            child: GestureDetector(
              onTap: canBearOffTarget ? onTapWhiteTray : null,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: canBearOffTarget
                      ? const Color(0x33D4AF37)
                      : const Color(0xFF16100C),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: canBearOffTarget
                        ? const Color(0xFFE5C158)
                        : const Color(0xFF120C08),
                    width: canBearOffTarget ? 1.8 : 1.0,
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final chipH = max(2.5, (c.maxHeight - 20) / 17.5);
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (var i = 0; i < whiteBorneOff; i++)
                          Container(
                            height: chipH,
                            margin: const EdgeInsets.only(top: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2E7CF),
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(
                                color: const Color(0xFFC2B08E),
                                width: 0.5,
                              ),
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          '$whiteBorneOff',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: canBearOffTarget
                                ? const Color(0xFFE5C158)
                                : const Color(0xFFF5EFE6),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
