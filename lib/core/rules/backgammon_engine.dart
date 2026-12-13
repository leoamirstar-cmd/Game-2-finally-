import 'dart:math';
import '../models/backgammon_models.dart';

class BackgammonEngine {
  static final Random _defaultRng = Random();

  static BoardState createInitialBoard() {
    final points = List<int>.filled(BackgammonConstants.totalPoints, 0);

    // White (Player) moves 23 -> 0 (Home board: 0..5)
    points[23] = 2; // Point 24
    points[12] = 5; // Point 13
    points[7] = 3; // Point 8
    points[5] = 5; // Point 6

    // Black (AI) moves 0 -> 23 (Home board: 18..23)
    points[0] = -2; // Point 1
    points[11] = -5; // Point 12
    points[16] = -3; // Point 17
    points[18] = -5; // Point 19

    return BoardState(points: points);
  }

  static int countCheckersAt(
    BoardState state,
    int index,
    PlayerColor player,
  ) {
    final val = state.points[index];
    if (player == PlayerColor.white) {
      return val > 0 ? val : 0;
    }
    return val < 0 ? -val : 0;
  }

  static bool isPointBlocked(
    BoardState state,
    int index,
    PlayerColor player,
  ) {
    return countCheckersAt(state, index, player.opponent) >= 2;
  }

  static bool isPointBlot(
    BoardState state,
    int index,
    PlayerColor player,
  ) {
    return countCheckersAt(state, index, player.opponent) == 1;
  }

  static int getPipCount(BoardState state, PlayerColor player) {
    var pips = 0;
    for (var i = 0; i < BackgammonConstants.totalPoints; i++) {
      final count = countCheckersAt(state, i, player);
      if (count > 0) {
        final distance =
            player == PlayerColor.white ? i + 1 : BackgammonConstants.totalPoints - i;
        pips += count * distance;
      }
    }
    pips += state.barCount(player) * 25;
    return pips;
  }

  static bool isAllInHomeBoard(BoardState state, PlayerColor player) {
    if (state.barCount(player) > 0) return false;
    if (player == PlayerColor.white) {
      for (var i = 6; i < BackgammonConstants.totalPoints; i++) {
        if (state.points[i] > 0) return false;
      }
      return true;
    }
    for (var i = 0; i < 18; i++) {
      if (state.points[i] < 0) return false;
    }
    return true;
  }

  static bool _hasCheckerFurtherFromExit(
    BoardState state,
    PlayerColor player,
    int fromIndex,
  ) {
    if (player == PlayerColor.white) {
      for (var i = fromIndex + 1; i <= 5; i++) {
        if (state.points[i] > 0) return true;
      }
      return false;
    }
    for (var i = 18; i < fromIndex; i++) {
      if (state.points[i] < 0) return true;
    }
    return false;
  }

  static List<Move> getSingleLegalMovesForDie(
    BoardState state,
    PlayerColor player,
    int die,
  ) {
    final moves = <Move>[];
    final dir = player == PlayerColor.white ? -1 : 1;

    // Rule 1: Mandatory re-entry from Bar before any board checker can move.
    if (state.barCount(player) > 0) {
      final entryIndex = player == PlayerColor.white
          ? BackgammonConstants.totalPoints - die
          : die - 1;
      if (!isPointBlocked(state, entryIndex, player)) {
        moves.add(
          Move(
            from: BackgammonConstants.barPoint,
            to: entryIndex,
            die: die,
            isHit: isPointBlot(state, entryIndex, player),
          ),
        );
      }
      return moves;
    }

    final canBearOff = isAllInHomeBoard(state, player);

    for (var i = 0; i < BackgammonConstants.totalPoints; i++) {
      if (countCheckersAt(state, i, player) == 0) continue;

      final targetIndex = i + dir * die;

      if (targetIndex >= 0 && targetIndex < BackgammonConstants.totalPoints) {
        if (!isPointBlocked(state, targetIndex, player)) {
          moves.add(
            Move(
              from: i,
              to: targetIndex,
              die: die,
              isHit: isPointBlot(state, targetIndex, player),
            ),
          );
        }
      } else if (canBearOff) {
        final distanceToExit =
            player == PlayerColor.white ? i + 1 : BackgammonConstants.totalPoints - i;
        if (die == distanceToExit) {
          moves.add(
            Move(
              from: i,
              to: BackgammonConstants.offPoint,
              die: die,
            ),
          );
        } else if (die > distanceToExit &&
            !_hasCheckerFurtherFromExit(state, player, i)) {
          moves.add(
            Move(
              from: i,
              to: BackgammonConstants.offPoint,
              die: die,
            ),
          );
        }
      }
    }

    return moves;
  }

  static BoardState applyMove(
    BoardState state,
    PlayerColor player,
    Move move,
  ) {
    final next = state.copy();
    final sign = player == PlayerColor.white ? 1 : -1;
    final opponent = player.opponent;

    if (move.isFromBar) {
      next.addBar(player, -1);
    } else {
      next.points[move.from] -= sign;
    }

    if (move.isToOff) {
      next.addBorneOff(player, 1);
    } else {
      if (isPointBlot(next, move.to, player)) {
        next.points[move.to] = 0;
        next.addBar(opponent, 1);
      }
      next.points[move.to] += sign;
    }

    return next;
  }

  static String _serializeStateAndDice(
    BoardState state,
    List<int> remainingDice,
  ) {
    final sorted = List<int>.from(remainingDice)..sort();
    return '${state.serialize()}|${sorted.join(",")}';
  }

  /// Generates all maximal legal turn sequences obeying official Backgammon rules:
  /// 1. Must use as many dice as legally possible.
  /// 2. If two unequal dice exist and only one can be played, must play the higher die.
  static List<TurnSequence> generateLegalTurnSequences(
    BoardState initialState,
    PlayerColor player,
    List<int> dice,
  ) {
    if (dice.isEmpty) {
      return [TurnSequence(moves: const [], resultingBoard: initialState.copy())];
    }

    final allSequences = <TurnSequence>[];
    final visitedStates = <String>{};

    void dfs(BoardState currentState, List<int> remainingDice, List<Move> path) {
      final stateKey = _serializeStateAndDice(currentState, remainingDice);
      if (!visitedStates.add(stateKey)) return;

      if (remainingDice.isEmpty ||
          currentState.borneOffCount(player) == BackgammonConstants.checkersPerPlayer) {
        allSequences.add(
          TurnSequence(
            moves: List<Move>.unmodifiable(path),
            resultingBoard: currentState,
          ),
        );
        return;
      }

      final uniqueDice = remainingDice.toSet();
      var anyMoveFound = false;

      for (final die in uniqueDice) {
        final legalMoves = getSingleLegalMovesForDie(currentState, player, die);
        if (legalMoves.isEmpty) continue;

        anyMoveFound = true;
        final dieIdx = remainingDice.indexOf(die);
        final nextRemaining = List<int>.from(remainingDice)..removeAt(dieIdx);

        for (final move in legalMoves) {
          final nextBoard = applyMove(currentState, player, move);
          dfs(nextBoard, nextRemaining, [...path, move]);
        }
      }

      if (!anyMoveFound) {
        allSequences.add(
          TurnSequence(
            moves: List<Move>.unmodifiable(path),
            resultingBoard: currentState,
          ),
        );
      }
    }

    dfs(initialState, dice, const []);

    if (allSequences.isEmpty) {
      return [TurnSequence(moves: const [], resultingBoard: initialState.copy())];
    }

    var maxMoves = 0;
    for (final seq in allSequences) {
      if (seq.moves.length > maxMoves) {
        maxMoves = seq.moves.length;
      }
    }

    var maximal = allSequences.where((seq) => seq.moves.length == maxMoves).toList();

    if (maxMoves == 1 && dice.length == 2 && dice[0] != dice[1]) {
      final higherDie = max(dice[0], dice[1]);
      final hasHigher = maximal.any((seq) => seq.moves.first.die == higherDie);
      if (hasHigher) {
        maximal = maximal.where((seq) => seq.moves.first.die == higherDie).toList();
      }
    }

    return maximal;
  }

  static List<Move> getLegalImmediateMoves(
    BoardState state,
    PlayerColor player,
    List<int> remainingDice,
  ) {
    final sequences = generateLegalTurnSequences(state, player, remainingDice);
    final seen = <Move>{};
    final validMoves = <Move>[];

    for (final seq in sequences) {
      if (seq.moves.isEmpty) continue;
      final first = seq.moves.first;
      if (seen.add(first)) {
        validMoves.add(first);
      }
    }

    return validMoves;
  }

  static Map<int, List<Move>> getLegalTargetsForSource(
    List<Move> legalMoves,
    int source,
  ) {
    final map = <int, List<Move>>{};
    for (final move in legalMoves) {
      if (move.from == source) {
        map.putIfAbsent(move.to, () => <Move>[]).add(move);
      }
    }
    return map;
  }

  static List<int> rollTwoDice([Random? rng]) {
    final random = rng ?? _defaultRng;
    return [random.nextInt(6) + 1, random.nextInt(6) + 1];
  }

  static List<int> expandDiceRoll(int d1, int d2) {
    return d1 == d2 ? [d1, d1, d1, d1] : [d1, d2];
  }

  static GameResult? checkGameResult(BoardState state) {
    for (final winner in PlayerColor.values) {
      if (state.borneOffCount(winner) == BackgammonConstants.checkersPerPlayer) {
        final loser = winner.opponent;
        if (state.borneOffCount(loser) > 0) {
          return GameResult(
            winner: winner,
            winType: WinType.normal,
            pointsAwarded: 1,
          );
        }

        var inWinnerHome = state.barCount(loser) > 0;
        if (!inWinnerHome) {
          if (winner == PlayerColor.white) {
            for (var i = 0; i <= 5; i++) {
              if (state.points[i] < 0) {
                inWinnerHome = true;
                break;
              }
            }
          } else {
            for (var i = 18; i <= 23; i++) {
              if (state.points[i] > 0) {
                inWinnerHome = true;
                break;
              }
            }
          }
        }

        return inWinnerHome
            ? GameResult(
                winner: winner,
                winType: WinType.backgammon,
                pointsAwarded: 3,
              )
            : GameResult(
                winner: winner,
                winType: WinType.gammon,
                pointsAwarded: 2,
              );
      }
    }

    return null;
  }
}
