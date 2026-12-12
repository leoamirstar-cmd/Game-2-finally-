import 'package:flutter/material.dart';

void main() {
  runApp(const NardRoyalApp());
}

class NardRoyalApp extends StatelessWidget {
  const NardRoyalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تخته‌نرد اصیل',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF110E0C),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFFE5C158),
          surface: Color(0xFF1B1612),
        ),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainShellScreen(),
      ),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: const [
            _PlaceholderPage(
              subtitle: 'باشگاه بازی‌های رومیزی اصیل',
              title: 'تخته‌نرد شاهانه',
              body: 'پوسته نسخه اندروید با موفقیت روی گوشی شما اجرا شد.\nدر فازهای بعدی تخته دو بعدی و هوش مصنوعی کامل به این بخش اضافه می‌شوند.',
              icon: Icons.casino_outlined,
            ),
            _PlaceholderPage(
              subtitle: 'تجهیزات و طرح‌های ویژه',
              title: 'فروشگاه',
              body: 'بخش فروشگاه در نسخه‌های بعدی فعال می‌شود.',
              icon: Icons.storefront_outlined,
            ),
            _PlaceholderPage(
              subtitle: 'پروفایل و آمار آفلاین',
              title: 'حساب کاربری',
              body: 'آمار بازی‌ها و تنظیمات صوتی در این بخش نمایش داده خواهند شد.',
              icon: Icons.person_outline,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0x33D4AF37), width: 1),
          ),
        ),
        child: NavigationBar(
          backgroundColor: const Color(0xFF171310),
          indicatorColor: const Color(0x28D4AF37),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Color(0xFFA89B8C)),
              selectedIcon: Icon(Icons.home, color: Color(0xFFE5C158)),
              label: 'خانه',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined, color: Color(0xFFA89B8C)),
              selectedIcon: Icon(Icons.storefront, color: Color(0xFFE5C158)),
              label: 'فروشگاه',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: Color(0xFFA89B8C)),
              selectedIcon: Icon(Icons.person, color: Color(0xFFE5C158)),
              label: 'حساب کاربری',
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.subtitle,
    required this.title,
    required this.body,
    required this.icon,
  });

  final String subtitle;
  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFC5A467),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              color: Color(0xFFF5EFE6),
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Color(0x26D4AF37), height: 32),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1B1612),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0x33D4AF37)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: const Color(0xFFE5C158), size: 32),
                const SizedBox(height: 14),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: Color(0xFFD6CBC0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
