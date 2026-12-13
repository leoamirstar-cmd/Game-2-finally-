import 'package:flutter_test/flutter_test.dart';
import 'package:nard_royal/core/ai/ai_opponent.dart';
import 'package:nard_royal/core/models/backgammon_models.dart';
import 'package:nard_royal/core/rules/backgammon_engine.dart';

void main() {
  group('BackgammonEngine Rules', () {
    test('initial board has 15 checkers and 167 pips per player', () {
      final board = BackgammonEngine.createInitialBoard();

      var whiteCount = 0;
      var blackCount = 0;
      for (var i = 0; i < BackgammonConstants.totalPoints; i++) {
        whiteCount +=
            BackgammonEngine.countCheckersAt(board, i, PlayerColor.white);
        blackCount +=
            BackgammonEngine.countCheckersAt(board, i, PlayerColor.black);
      }

      expect(whiteCount, 15);
      expect(blackCount, 15);
      expect(BackgammonEngine.getPipCount(board, PlayerColor.white), 167);
      expect(BackgammonEngine.getPipCount(board, PlayerColor.black), 167);
    });

    test('player with checker on bar must re-enter before moving other checkers',
        () {
      final board = BackgammonEngine.createInitialBoard();
      board.points[23] = 1;
      board.whiteBar = 1;

      final moves = BackgammonEngine.getLegalImmediateMoves(
        board,
        PlayerColor.white,
        [3, 4],
      );

      expect(moves, isNotEmpty);
      expect(moves.every((m) => m.isFromBar), isTrue);
    });

    test('doubles expand into 4 moves and execute all 4 when legal', () {
      final board = BackgammonEngine.createInitialBoard();
      final sequences = BackgammonEngine.generateLegalTurnSequences(
        board,
        PlayerColor.white,
        [6, 6, 6, 6],
      );

      expect(sequences, isNotEmpty);
      expect(sequences.first.moves.length, 4);
    });

    test('must use both dice if an ordering allows both', () {
      final points = List<int>.filled(BackgammonConstants.totalPoints, 0);
      points[10] = 1; // White at index 10
      points[7] = -2; // Index 7 blocked (10 - 3 blocked)
      // 10 - 5 = 5 (open), then 5 - 3 = 2 (open) -> must play 5 first to use both!
      final board = BoardState(points: points);

      final immediate = BackgammonEngine.getLegalImmediateMoves(
        board,
        PlayerColor.white,
        [3, 5],
      );

      expect(immediate.length, 1);
      expect(immediate.first.die, 5);
      expect(immediate.first.to, 5);
    });

    test('must play higher die when only one of two unequal dice is playable', () {
      final points = List<int>.filled(BackgammonConstants.totalPoints, 0);
      points[10] = 1; // White at index 10
      points[2] = -2; // Blocks second move in both orders (10-3-5=2 and 10-5-3=2)
      final board = BoardState(points: points);

      final immediate = BackgammonEngine.getLegalImmediateMoves(
        board,
        PlayerColor.white,
        [3, 5],
      );

      expect(immediate.length, 1);
      expect(immediate.first.die, 5);
    });

    test('bearing off allows over-roll only when no higher home checker exists',
        () {
      final points = List<int>.filled(BackgammonConstants.totalPoints, 0);
      points[2] = 2; // Point 3
      points[18] = -2;
      final board = BoardState(
        points: points,
        whiteBorneOff: 13,
      );

      final sequences = BackgammonEngine.generateLegalTurnSequences(
        board,
        PlayerColor.white,
        [5, 6],
      );

      expect(sequences.first.moves.length, 2);
      final result =
          BackgammonEngine.checkGameResult(sequences.first.resultingBoard);
      expect(result, isNotNull);
      expect(result!.winner, PlayerColor.white);
      expect(result.winType, WinType.gammon);
      expect(result.pointsAwarded, 2);
    });

    test('detects backgammon when opponent remains in winner home board', () {
      final points = List<int>.filled(BackgammonConstants.totalPoints, 0);
      points[0] = 1;
      points[4] = -1; // Black inside white home board
      final board = BoardState(
        points: points,
        whiteBorneOff: 14,
      );

      final sequences = BackgammonEngine.generateLegalTurnSequences(
        board,
        PlayerColor.white,
        [1, 2],
      );

      final result =
          BackgammonEngine.checkGameResult(sequences.first.resultingBoard);
      expect(result, isNotNull);
      expect(result!.winType, WinType.backgammon);
      expect(result.pointsAwarded, 3);
    });

    test('AI chooses valid maximal turn sequence', () {
      final board = BackgammonEngine.createInitialBoard();
      final ai = HeuristicAIOpponent();
      final turn = ai.chooseTurn(board, PlayerColor.black, [6, 1]);

      expect(turn.moves.length, 2);
    });
  });
}
