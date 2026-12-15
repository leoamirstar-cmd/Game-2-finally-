import 'package:flutter/material.dart';

class Die2DWidget extends StatelessWidget {
  const Die2DWidget({
    super.key,
    required this.value,
    this.used = false,
    this.rolling = false,
    this.isAi = false,
  });

  final int value;
  final bool used;
  final bool rolling;
  final bool isAi;

  static const Map<int, Set<int>> _pipMap = {
    1: {4},
    2: {0, 8},
    3: {0, 4, 8},
    4: {0, 2, 6, 8},
    5: {0, 2, 4, 6, 8},
    6: {0, 2, 3, 5, 6, 8},
  };

  @override
  Widget build(BuildContext context) {
    final activePips = _pipMap[value] ?? const <int>{};

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: used ? 0.35 : 1.0,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: used ? 0.88 : 1.0,
        child: AnimatedRotation(
          duration: const Duration(milliseconds: 320),
          turns: rolling ? 1.0 : 0.0,
          child: Container(
            width: 42,
            height: 42,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isAi ? const Color(0x66D4AF37) : const Color(0xFFC8B898),
                width: 1.2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isAi
                    ? const [Color(0xFF2B2521), Color(0xFF1A1613)]
                    : const [Color(0xFFFBF6EC), Color(0xFFE2D3B5)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                if (!activePips.contains(index)) {
                  return const SizedBox.shrink();
                }
                return Center(
                  child: Container(
                    width: 6.5,
                    height: 6.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isAi
                          ? const Color(0xFFE5C158)
                          : const Color(0xFF2B1D14),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
