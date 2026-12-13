import 'package:flutter/material.dart';
import '../../core/models/backgammon_models.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  static const _upcomingItems = [
    (
      title: 'تخته خاتم‌کاری شیراز',
      subtitle: 'طرح چوب گردو و صدف سنتی',
    ),
    (
      title: 'ست مهره مرمر و فیروزه',
      subtitle: 'مهره‌های دست‌ساز کلکسیونی',
    ),
    (
      title: 'تاس استخوانی کلاسیک',
      subtitle: 'ظاهر عاج کهنه با نقاط طلایی',
    ),
  ];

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
              const Text(
                'تجهیزات و طرح‌های ویژه',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFC5A467),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'فروشگاه',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF5EFE6),
                ),
              ),
              const Divider(color: Color(0x26D4AF37), height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1612),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x33D4AF37)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0x26D4AF37),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.palette_outlined,
                            color: Color(0xFFE5C158),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'فروشگاه در حال آماده‌سازی است',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFF5EFE6),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'در نسخه‌های آینده می‌توانید تخته‌ها، مهره‌ها و طرح‌های مجلسی جدیدی را از این بخش تهیه کنید.',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 1.6,
                                  color: Color(0xFFB5A798),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0x26D4AF37), height: 28),
                    ..._upcomingItems.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_outlined,
                              size: 18,
                              color: Color(0xFFC5A467),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFE8DFD1),
                                    ),
                                  ),
                                  Text(
                                    item.subtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF8E8275),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  size: 14,
                                  color: Color(0xFF8E8275),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'به‌زودی',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF8E8275),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.stats,
    required this.muted,
    required this.onToggleMute,
    required this.onResetStats,
  });

  final PlayerStats stats;
  final bool muted;
  final VoidCallback onToggleMute;
  final VoidCallback onResetStats;

  @override
  Widget build(BuildContext context) {
    final winRate = stats.gamesPlayed > 0
        ? ((stats.wins / stats.gamesPlayed) * 100).round()
        : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'پروفایل و آمار آفلاین',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFC5A467),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'حساب کاربری',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF5EFE6),
                ),
              ),
              const Divider(color: Color(0x26D4AF37), height: 28),

              // Stats Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1612),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x33D4AF37)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0x26D4AF37),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.person_outline,
                            size: 28,
                            color: Color(0xFFE5C158),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'بازیکن مهمان',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFF5EFE6),
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'حساب ابری و ورود آنلاین در نسخه‌های بعدی فعال می‌شود',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFA89B8C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0x26D4AF37), height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: 'کل بازی‌ها',
                            value: '${stats.gamesPlayed}',
                          ),
                        ),
                        Expanded(
                          child: _StatTile(
                            label: 'تعداد برد',
                            value: '${stats.wins}',
                            accent: true,
                          ),
                        ),
                        Expanded(
                          child: _StatTile(
                            label: 'نرخ برد',
                            value: '$winRate٪',
                          ),
                        ),
                        Expanded(
                          child: _StatTile(
                            label: 'مارس',
                            value: '${stats.gammons}/${stats.backgammons}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Device Settings Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1612),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x33D4AF37)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تنظیمات دستگاه',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE8DFD1),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          muted
                              ? Icons.volume_off_outlined
                              : Icons.volume_up_outlined,
                          color: muted
                              ? const Color(0xFF8E8275)
                              : const Color(0xFFE5C158),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'افکت‌های صوتی بازی',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFF5EFE6),
                                ),
                              ),
                              Text(
                                'صدای پرتاب تاس و حرکت مهره‌های چوبی',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF8E8275),
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: onToggleMute,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFE5C158),
                            side: const BorderSide(color: Color(0x4DD4AF37)),
                          ),
                          child: Text(muted ? 'فعال کردن' : 'بی‌صدا کردن'),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0x1AD4AF37), height: 24),
                    Row(
                      children: [
                        const Icon(
                          Icons.refresh,
                          color: Color(0xFFA89B8C),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'پاک کردن آمار محلی',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFF5EFE6),
                                ),
                              ),
                              Text(
                                'بازگردانی تعداد برد و باخت‌ها به صفر',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF8E8275),
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: onResetStats,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD6CBC0),
                            side: const BorderSide(color: Color(0x26FFFFFF)),
                          ),
                          child: const Text('صفر کردن'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFFA89B8C)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: accent ? const Color(0xFFE5C158) : const Color(0xFFF5EFE6),
          ),
        ),
      ],
    );
  }
}
