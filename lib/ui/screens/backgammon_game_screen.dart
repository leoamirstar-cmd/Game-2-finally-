import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/ai/ai_opponent.dart';
import '../../core/audio/sound_manager.dart';
import '../../core/models/backgammon_models.dart';
import '../../core/rules/backgammon_engine.dart';
import '../widgets/backgammon_board_2d.dart';
import '../widgets/dice_2d_widget.dart';

class BackgammonGameScreen extends StatefulWidget {
  const BackgammonGameScreen({
    super.key,
    required this.muted,
    required this.onToggleMute,
    required this.onExitToMenu,
    required this.onGameFinished,
  });

  final bool muted;
  final VoidCallback onToggleMute;
  final VoidCallback onExitToMenu;
  final ValueChanged<GameResult> onGameFinished;

  @override
  State<BackgammonGameScreen> createState() => _BackgammonGameScreenState();
}

class _TurnSnapshot {
  const _TurnSnapshot({
    required this.board,
    required this.remainingDice,
  });

  final BoardState board;
  final List<int> remainingDice;
}

class _BackgammonGameScreenState extends State<BackgammonGameScreen> {
  final AIOpponent _aiOpponent = HeuristicAIOpponent();
  late final SoundManager _soundManager;
  final List<Timer> _timers = [];

  BoardState _board = BackgammonEngine.createInitialBoard();
  GamePhase _phase = GamePhase.readyToRoll;
  List<int> _currentDice = const [3, 5];
  List<int> _remainingDice = const [];
  PlayerColor _turnOwner = PlayerColor.white;
  int? _selectedSource;
  List<_TurnSnapshot> _turnHistory = [];
  String _statusMessage = 'برای شروع بازی، تاس بریزید';
  int? _lastMovedTo;
  GameResult? _gameResult;

  @override
  void initState() {
    super.initState();
    _soundManager = SoundManager(muted: widget.muted);
  }

  @override
  void didUpdateWidget(covariant BackgammonGameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.muted != widget.muted) {
      _soundManager.setMuted(widget.muted);
    }
  }

  @override
  void dispose() {
    _cancelAllTimers();
    _soundManager.dispose();
    super.dispose();
  }

  void _cancelAllTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  void _schedule(int ms, VoidCallback fn) {
    final timer = Timer(Duration(milliseconds: ms), () {
      if (!mounted) return;
      fn();
    });
    _timers.add(timer);
  }

  List<Move> get _legalImmediateMoves {
    if (_phase != GamePhase.playerTurn || _turnOwner != PlayerColor.white) {
      return const [];
    }
    return BackgammonEngine.getLegalImmediateMoves(
      _board,
      PlayerColor.white,
      _remainingDice,
    );
  }

  Set<int> get _movableSources =>
      _legalImmediateMoves.map((m) => m.from).toSet();

  Map<int, List<Move>> get _legalTargetsMap {
    if (_selectedSource == null) return const {};
    return BackgammonEngine.getLegalTargetsForSource(
      _legalImmediateMoves,
      _selectedSource!,
    );
  }

  Set<int> get _legalTargetSet => _legalTargetsMap.keys.toSet();

  List<({int value, bool used})> get _displayDiceList {
    final expanded =
        BackgammonEngine.expandDiceRoll(_currentDice[0], _currentDice[1]);
    final remainingCopy = List<int>.from(_remainingDice);
    return expanded.map((val) {
      final idx = remainingCopy.indexOf(val);
      if (idx != -1) {
        remainingCopy.removeAt(idx);
        return (value: val, used: false);
      }
      return (value: val, used: true);
    }).toList();
  }

  void _finishWithResult(GameResult result) {
    setState(() {
      _gameResult = result;
      _phase = GamePhase.gameOver;
      _selectedSource = null;
    });
    _soundManager.playVictory(result.winner == PlayerColor.white);
    widget.onGameFinished(result);
    _showGameOverDialog(result);
  }

  void _handlePlayerRoll() {
    if (_phase != GamePhase.readyToRoll || _turnOwner != PlayerColor.white) {
      return;
    }

    final rolled = BackgammonEngine.rollTwoDice();
    final expanded = BackgammonEngine.expandDiceRoll(rolled[0], rolled[1]);
    _soundManager.playDiceRoll();

    setState(() {
      _phase = GamePhase.rolling;
      _lastMovedTo = null;
      _currentDice = rolled;
      _remainingDice = expanded;
      _turnHistory = [];
      _selectedSource = null;
    });

    _schedule(420, () {
      final immediate = BackgammonEngine.getLegalImmediateMoves(
        _board,
        PlayerColor.white,
        expanded,
      );
      if (immediate.isEmpty) {
        setState(() {
          _remainingDice = const [];
          _statusMessage = 'حرکت قانونی ندارید · نوبت به حریف می‌رسد';
        });
        _schedule(1150, () => _startAiTurn(_board));
        return;
      }

      setState(() {
        _phase = GamePhase.playerTurn;
        if (_board.whiteBar > 0) {
          _selectedSource = BackgammonConstants.barPoint;
          _statusMessage = 'مهره روی بار را به خانه طلایی وارد کنید';
        } else {
          _statusMessage = rolled[0] == rolled[1]
              ? 'جفت ${rolled[0]}! چهار حرکت دارید'
              : 'مهره خود را انتخاب و به خانه طلایی منتقل کنید';
        }
      });
    });
  }

  void _executePlayerMove(Move move) {
    final snapshot = _TurnSnapshot(
      board: _board.copy(),
      remainingDice: List<int>.from(_remainingDice),
    );

    final nextBoard =
        BackgammonEngine.applyMove(_board, PlayerColor.white, move);
    final nextRemaining = List<int>.from(_remainingDice)..remove(move.die);

    if (move.isHit) {
      _soundManager.playHit();
    } else if (move.isToOff) {
      _soundManager.playBearOff();
    } else {
      _soundManager.playCheckerMove();
    }

    final result = BackgammonEngine.checkGameResult(nextBoard);
    if (result != null) {
      setState(() {
        _turnHistory = [..._turnHistory, snapshot];
        _board = nextBoard;
        _remainingDice = nextRemaining;
        _selectedSource = null;
        _lastMovedTo = move.to;
      });
      _finishWithResult(result);
      return;
    }

    final moreMoves = BackgammonEngine.getLegalImmediateMoves(
      nextBoard,
      PlayerColor.white,
      nextRemaining,
    );

    setState(() {
      _turnHistory = [..._turnHistory, snapshot];
      _board = nextBoard;
      _remainingDice = nextRemaining;
      _lastMovedTo = move.to;
      if (moreMoves.isEmpty) {
        _selectedSource = null;
        _statusMessage = 'حرکات شما کامل شد · «تأیید نوبت» یا «بازگشت» را بزنید';
      } else if (nextBoard.whiteBar > 0) {
        _selectedSource = BackgammonConstants.barPoint;
        _statusMessage = 'مهره بعدی روی بار را وارد کنید';
      } else {
        _selectedSource = null;
        _statusMessage = 'حرکت بعدی را انجام دهید';
      }
    });
  }

  void _handleSelectPoint(int index) {
    if (_phase != GamePhase.playerTurn || _turnOwner != PlayerColor.white) {
      return;
    }

    final targetsMap = _legalTargetsMap;
    if (_selectedSource != null && targetsMap.containsKey(index)) {
      final candidates = List<Move>.from(targetsMap[index]!)
        ..sort((a, b) => a.die.compareTo(b.die));
      _executePlayerMove(candidates.first);
      return;
    }

    if (_selectedSource == index) {
      setState(() => _selectedSource = null);
      return;
    }

    if (_movableSources.contains(index)) {
      setState(() => _selectedSource = index);
    }
  }

  void _handleSelectBar() {
    if (_phase != GamePhase.playerTurn || _turnOwner != PlayerColor.white) {
      return;
    }
    if (_movableSources.contains(BackgammonConstants.barPoint)) {
      setState(() {
        _selectedSource = _selectedSource == BackgammonConstants.barPoint
            ? null
            : BackgammonConstants.barPoint;
      });
    }
  }

  void _handleSelectBearOff() {
    if (_phase != GamePhase.playerTurn || _turnOwner != PlayerColor.white) {
      return;
    }
    final targetsMap = _legalTargetsMap;
    if (_selectedSource != null &&
        targetsMap.containsKey(BackgammonConstants.offPoint)) {
      final candidates =
          List<Move>.from(targetsMap[BackgammonConstants.offPoint]!)
            ..sort((a, b) => a.die.compareTo(b.die));
      _executePlayerMove(candidates.first);
    }
  }

  void _handleUndo() {
    if (_phase != GamePhase.playerTurn || _turnHistory.isEmpty) return;
    final prev = _turnHistory.last;
    setState(() {
      _turnHistory = _turnHistory.sublist(0, _turnHistory.length - 1);
      _board = prev.board;
      _remainingDice = prev.remainingDice;
      _selectedSource =
          prev.board.whiteBar > 0 ? BackgammonConstants.barPoint : null;
      _lastMovedTo = null;
      _statusMessage = 'حرکت قبلی بازگردانده شد';
    });
  }

  void _handleConfirmTurn() {
    if (_phase != GamePhase.playerTurn || _legalImmediateMoves.isNotEmpty) {
      return;
    }
    _startAiTurn(_board);
  }

  void _startAiTurn(BoardState boardForAi) {
    final rolled = BackgammonEngine.rollTwoDice();
    final expanded = BackgammonEngine.expandDiceRoll(rolled[0], rolled[1]);
    _soundManager.playDiceRoll();

    setState(() {
      _turnOwner = PlayerColor.black;
      _phase = GamePhase.aiThinking;
      _selectedSource = null;
      _turnHistory = [];
      _lastMovedTo = null;
      _currentDice = rolled;
      _remainingDice = expanded;
      _statusMessage = 'نوبت حریف است؛ در حال پرتاب تاس...';
    });

    _schedule(650, () {
      final sequence =
          _aiOpponent.chooseTurn(boardForAi, PlayerColor.black, expanded);
      if (sequence.moves.isEmpty) {
        setState(() {
          _remainingDice = const [];
          _statusMessage = 'حریف حرکت قانونی ندارد · نوبت شماست';
        });
        _schedule(950, () {
          setState(() {
            _turnOwner = PlayerColor.white;
            _phase = GamePhase.readyToRoll;
            _statusMessage = 'تاس بریزید';
          });
        });
        return;
      }

      setState(() {
        _phase = GamePhase.aiAnimating;
        _statusMessage = 'حریف در حال حرکت مهره‌هاست...';
      });

      var stepBoard = boardForAi.copy();
      final stepRemaining = List<int>.from(expanded);

      for (var i = 0; i < sequence.moves.length; i++) {
        final move = sequence.moves[i];
        final isLast = i == sequence.moves.length - 1;
        _schedule(i * 580, () {
          stepBoard =
              BackgammonEngine.applyMove(stepBoard, PlayerColor.black, move);
          stepRemaining.remove(move.die);

          if (move.isHit) {
            _soundManager.playHit();
          } else if (move.isToOff) {
            _soundManager.playBearOff();
          } else {
            _soundManager.playCheckerMove();
          }

          setState(() {
            _board = stepBoard;
            _remainingDice = List<int>.from(stepRemaining);
            _lastMovedTo = move.to;
          });

          final result = BackgammonEngine.checkGameResult(stepBoard);
          if (result != null) {
            _finishWithResult(result);
            return;
          }

          if (isLast) {
            _schedule(550, () {
              setState(() {
                _lastMovedTo = null;
                _turnOwner = PlayerColor.white;
                _phase = GamePhase.readyToRoll;
                _remainingDice = const [];
                _statusMessage = 'نوبت شماست · تاس بریزید';
              });
            });
          }
        });
      }
    });
  }

  void _handleNewGame() {
    _cancelAllTimers();
    setState(() {
      _board = BackgammonEngine.createInitialBoard();
      _phase = GamePhase.readyToRoll;
      _turnOwner = PlayerColor.white;
      _remainingDice = const [];
      _turnHistory = [];
      _selectedSource = null;
      _lastMovedTo = null;
      _gameResult = null;
      _statusMessage = 'بازی جدید آماده است · تاس بریزید';
    });
  }

  void _showRulesDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B1612),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0x40D4AF37)),
          ),
          title: const Text(
            'قوانین تخته‌نرد استاندارد',
            style: TextStyle(
              color: Color(0xFFF5EFE6),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _RuleLine('مهره‌های عاجی شما از خانه ۲۴ به سمت خانه ۱ (پایین راست) حرکت می‌کنند.'),
                _RuleLine('خانه حریف با ۲ مهره یا بیشتر بسته است و نمی‌توانید روی آن بنشینید.'),
                _RuleLine('اگر روی تک‌مهره حریف فرود بیایید، زده شده و به بار میانی می‌رود.'),
                _RuleLine('تا زمانی که مهره‌ای روی بار دارید، ابتدا باید آن را وارد تخته کنید.'),
                _RuleLine('آوردن جفت به معنی ۴ حرکت با عدد آن تاس است.'),
                _RuleLine('در صورت امکان باید از هر دو تاس استفاده کنید؛ اگر فقط یکی ممکن بود، تاس بزرگ‌تر اجباری است.'),
                _RuleLine('پس از جمع شدن همه مهره‌ها در ۶ خانه آخر، می‌توانید آن‌ها را از تخته خارج کنید.'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'متوجه شدم',
                style: TextStyle(color: Color(0xFFE5C158)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showGameOverDialog(GameResult result) {
    final winText = switch (result.winType) {
      WinType.backgammon => 'پیروزی مارس دوطرفه (۳ امتیاز)',
      WinType.gammon => 'پیروزی مارس (۲ امتیاز)',
      WinType.normal => 'پیروزی عادی (۱ امتیاز)',
    };

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1B1612),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0x55D4AF37)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0x26D4AF37),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.emoji_events_outlined,
                  color: Color(0xFFE5C158),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                result.winner == PlayerColor.white
                    ? 'شما برنده شدید!'
                    : 'حریف برنده شد',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF5EFE6),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                winText,
                style: const TextStyle(fontSize: 13, color: Color(0xFFC2B6A8)),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _handleNewGame();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: const Color(0xFF14100D),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'بازی دوباره',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _cancelAllTimers();
                    widget.onExitToMenu();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD6CBC0),
                    side: const BorderSide(color: Color(0x26FFFFFF)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('بازگشت به خانه'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerPips = BackgammonEngine.getPipCount(_board, PlayerColor.white);
    final aiPips = BackgammonEngine.getPipCount(_board, PlayerColor.black);
    final playerTurnCompleted =
        _phase == GamePhase.playerTurn && _legalImmediateMoves.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1511),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x33D4AF37)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            _cancelAllTimers();
                            widget.onExitToMenu();
                          },
                          icon: const Icon(
                            Icons.arrow_forward,
                            size: 18,
                            color: Color(0xFFD6CBC0),
                          ),
                          label: const Text(
                            'بازگشت',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFD6CBC0),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            _PipIndicator(
                              label: 'شما',
                              pips: playerPips,
                              isWhite: true,
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                '·',
                                style: TextStyle(color: Color(0x55D4AF37)),
                              ),
                            ),
                            _PipIndicator(
                              label: 'حریف',
                              pips: aiPips,
                              isWhite: false,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: _showRulesDialog,
                              icon: const Icon(
                                Icons.help_outline,
                                size: 20,
                                color: Color(0xFFA89B8C),
                              ),
                              tooltip: 'قوانین',
                            ),
                            IconButton(
                              onPressed: widget.onToggleMute,
                              icon: Icon(
                                widget.muted
                                    ? Icons.volume_off_outlined
                                    : Icons.volume_up_outlined,
                                size: 20,
                                color: widget.muted
                                    ? const Color(0xFFA89B8C)
                                    : const Color(0xFFE5C158),
                              ),
                              tooltip: 'صدا',
                            ),
                            IconButton(
                              onPressed: _handleNewGame,
                              icon: const Icon(
                                Icons.refresh,
                                size: 20,
                                color: Color(0xFFA89B8C),
                              ),
                              tooltip: 'بازی جدید',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Status Banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF181310),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x0DFFFFFF)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _statusMessage,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFE8DFD1),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _turnOwner == PlayerColor.white
                              ? 'نوبت شما'
                              : 'نوبت حریف',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE5C158),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 2D Backgammon Board
                  BackgammonBoard2D(
                    board: _board,
                    isPlayerTurn: _phase == GamePhase.playerTurn &&
                        _turnOwner == PlayerColor.white,
                    selectedSource: _selectedSource,
                    movableSources: _movableSources,
                    legalTargets: _legalTargetSet,
                    lastMovedTo: _lastMovedTo,
                    onSelectPoint: _handleSelectPoint,
                    onSelectBar: _handleSelectBar,
                    onSelectBearOff: _handleSelectBearOff,
                  ),
                  const SizedBox(height: 10),

                  // Bottom Dice & Action Controls
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1511),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0x33D4AF37)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Dice row
                        if (_phase == GamePhase.readyToRoll &&
                            _remainingDice.isEmpty)
                          const Text(
                            'تاس‌ها آماده پرتاب هستند',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF8E8275),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            children: _displayDiceList
                                .map(
                                  (d) => Die2DWidget(
                                    value: d.value,
                                    used: d.used,
                                    rolling: _phase == GamePhase.rolling,
                                    isAi: _turnOwner == PlayerColor.black,
                                  ),
                                )
                                .toList(),
                          ),

                        // Action Buttons
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_phase == GamePhase.playerTurn &&
                                _turnHistory.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: OutlinedButton.icon(
                                  onPressed: _handleUndo,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFE8DFD1),
                                    side: const BorderSide(
                                      color: Color(0x26FFFFFF),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.undo, size: 16),
                                  label: const Text(
                                    'بازگشت',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            if (_phase == GamePhase.readyToRoll &&
                                _turnOwner == PlayerColor.white)
                              FilledButton(
                                onPressed: _handlePlayerRoll,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFD4AF37),
                                  foregroundColor: const Color(0xFF14100D),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'پرتاب تاس',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            if (playerTurnCompleted)
                              FilledButton.icon(
                                onPressed: _handleConfirmTurn,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFD4AF37),
                                  foregroundColor: const Color(0xFF14100D),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text(
                                  'تأیید نوبت',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            if (_gameResult != null &&
                                _phase == GamePhase.gameOver)
                              FilledButton(
                                onPressed: _handleNewGame,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFD4AF37),
                                  foregroundColor: const Color(0xFF14100D),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'بازی دوباره',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
        ),
      ),
    );
  }
}

class _PipIndicator extends StatelessWidget {
  const _PipIndicator({
    required this.label,
    required this.pips,
    required this.isWhite,
  });

  final String label;
  final int pips;
  final bool isWhite;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isWhite ? const Color(0xFFF2E7CF) : const Color(0xFF26211E),
            border: Border.all(
              color: isWhite
                  ? const Color(0xFFC2B08E)
                  : const Color(0xFF4C423B),
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$label: $pips',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFFE8DFD1),
          ),
        ),
      ],
    );
  }
}

class _RuleLine extends StatelessWidget {
  const _RuleLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        '• $text',
        style: const TextStyle(
          fontSize: 13,
          height: 1.6,
          color: Color(0xFFD6CBC0),
        ),
      ),
    );
  }
}
