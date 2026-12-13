import 'package:flutter/material.dart';
import 'core/models/backgammon_models.dart';
import 'core/rules/backgammon_engine.dart';
import 'core/storage/stats_repository.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/store_and_account_screens.dart';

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
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainShellScreen(),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final StatsRepository _statsRepository = StatsRepository();

  int _selectedIndex = 0;
  bool _inGame = false;
  PlayerStats _stats = const PlayerStats();
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    final loadedStats = await _statsRepository.loadStats();
    final loadedMuted = await _statsRepository.loadMuted();
    if (!mounted) return;
    setState(() {
      _stats = loadedStats;
      _muted = loadedMuted;
    });
  }

  Future<void> _toggleMute() async {
    final next = !_muted;
    await _statsRepository.saveMuted(next);
    if (!mounted) return;
    setState(() {
      _muted = next;
    });
  }

  Future<void> _resetStats() async {
    const empty = PlayerStats();
    await _statsRepository.saveStats(empty);
    if (!mounted) return;
    setState(() {
      _stats = empty;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_inGame) {
      return _GameArenaPlaceholderScreen(
        onExit: () {
          setState(() {
            _inGame = false;
          });
        },
      );
    }

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            HomeScreen(
              stats: _stats,
              onStartOfflineBackgammon: () {
                setState(() {
                  _inGame = true;
                });
              },
            ),
            const StoreScreen(),
            AccountScreen(
              stats: _stats,
              muted: _muted,
              onToggleMute: _toggleMute,
              onResetStats: _resetStats,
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

class _GameArenaPlaceholderScreen extends StatelessWidget {
  const _GameArenaPlaceholderScreen({required this.onExit});

  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final initialBoard = BackgammonEngine.createInitialBoard();
    final startPips = BackgammonEngine.getPipCount(
      initialBoard,
      PlayerColor.white,
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: onExit,
                icon: const Icon(Icons.arrow_forward, color: Color(0xFFE5C158)),
                label: const Text(
                  'بازگشت به خانه',
                  style: TextStyle(color: Color(0xFFE5C158)),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1612),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0x40D4AF37)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'حالت آفلاین آماده اتصال است',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF5EFE6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'هسته قوانین تخته‌نرد با چیدمان ۱۵ مهره و امتیاز اولیه $startPips به منو متصل شد.\nدر فاز ۴ تخته تعاملی دو بعدی، تاس‌ها و بازی کامل در این صفحه قرار می‌گیرد.',
                      style: const TextStyle(
                        fontSize: 14,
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
    );
  }
}
