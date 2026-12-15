import 'package:flutter/material.dart';
import 'core/models/backgammon_models.dart';
import 'core/storage/stats_repository.dart';
import 'ui/screens/backgammon_game_screen.dart';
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

  Future<void> _recordGameResult(GameResult result) async {
    final isPlayerWin = result.winner == PlayerColor.white;
    final updated = PlayerStats(
      gamesPlayed: _stats.gamesPlayed + 1,
      wins: _stats.wins + (isPlayerWin ? 1 : 0),
      losses: _stats.losses + (isPlayerWin ? 0 : 1),
      gammons: _stats.gammons +
          (isPlayerWin && result.winType == WinType.gammon ? 1 : 0),
      backgammons: _stats.backgammons +
          (isPlayerWin && result.winType == WinType.backgammon ? 1 : 0),
    );
    await _statsRepository.saveStats(updated);
    if (!mounted) return;
    setState(() {
      _stats = updated;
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
      return BackgammonGameScreen(
        muted: _muted,
        onToggleMute: _toggleMute,
        onExitToMenu: () {
          setState(() {
            _inGame = false;
          });
        },
        onGameFinished: _recordGameResult,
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
