import 'dart:math';
import '../models/backgammon_models.dart';
import '../rules/backgammon_engine.dart';

abstract class AIOpponent {
  TurnSequence chooseTurn(
    BoardState state,
    PlayerColor player,
    List<int> dice,
  );
}

class HeuristicAIOpponent implements AIOpponent {
  HeuristicAIOpponent({Random? rng}) : _rng = rng ?? Random();

  final Random _rng;

  @override
  TurnSequence chooseTurn(
    BoardState state,
    PlayerColor player,
    List<int> dice,
  ) {
    final sequences =
        BackgammonEngine.generateLegalTurnSequences(state, player, dice);
    if (sequences.isEmpty) {
      return TurnSequence(moves: const [], resultingBoard: state.copy());
    }

    final uniqueByBoard = <String, TurnSequence>{};
    for (final seq in sequences) {
      uniqueByBoard.putIfAbsent(seq.resultingBoard.serialize(), () => seq);
    }

    var bestSequence = sequences.first;
    var bestScore = double.negativeInfinity;

    for (final seq in uniqueByBoard.values) {
      final score = _evaluateBoard(seq.resultingBoard, player, seq);
      final jitter = _rng.nextDouble() * 0.05;
      if (score + jitter > bestScore) {
        bestScore = score + jitter;
        bestSequence = seq;
      }
    }

    return bestSequence;
  }

  double _evaluateBoard(
    BoardState board,
    PlayerColor player,
    TurnSequence sequence,
  ) {
    final opponent = player.opponent;
    var score = 0.0;

    if (board.borneOffCount(player) == BackgammonConstants.checkersPerPlayer) {
      return 100000.0;
    }

    score += board.borneOffCount(player) * 42.0;
    score += board.barCount(opponent) * 34.0;
    score -= board.barCount(player) * 45.0;

    final myPips = BackgammonEngine.getPipCount(board, player);
    final oppPips = BackgammonEngine.getPipCount(board, opponent);
    score += (oppPips - myPips) * 0.65;

    var consecutiveMade = 0;
    var maxPrime = 0;
    final isContactGame = _hasContact(board);

    for (var i = 0; i < BackgammonConstants.totalPoints; i++) {
      final count = BackgammonEngine.countCheckersAt(board, i, player);
      final isHomePoint = player == PlayerColor.white ? i <= 5 : i >= 18;
      final isOuterBarPoint =
          player == PlayerColor.white ? (i == 6 || i == 7) : (i == 16 || i == 17);

      if (count >= 2) {
        consecutiveMade += 1;
        if (consecutiveMade > maxPrime) maxPrime = consecutiveMade;

        if (isHomePoint) {
          score += 18.0;
        } else if (isOuterBarPoint) {
          score += 14.0;
        } else {
          score += 8.0;
        }

        if (count > 4 && !isHomePoint) {
          score -= (count - 4) * 3.5;
        }
      } else {
        consecutiveMade = 0;
      }

      if (count == 1) {
        if (isContactGame) {
          final dangerFactor = _countDirectShots(board, opponent, i);
          final homeDangerBonus = isHomePoint ? 1.35 : 1.0;
          score -= (11.0 + dangerFactor * 7.5) * homeDangerBonus;
        } else {
          score -= 2.0;
        }
      }
    }

    if (maxPrime >= 3) {
      score += maxPrime * 6.0;
    }

    final hits = sequence.moves.where((m) => m.isHit).length;
    score += hits * 10.0;

    return score;
  }

  bool _hasContact(BoardState board) {
    if (board.whiteBar > 0 || board.blackBar > 0) return true;

    var highestWhite = -1;
    var lowestBlack = BackgammonConstants.totalPoints;

    for (var i = 0; i < BackgammonConstants.totalPoints; i++) {
      if (board.points[i] > 0) highestWhite = i;
      if (board.points[i] < 0 && i < lowestBlack) lowestBlack = i;
    }

    return highestWhite > lowestBlack;
  }

  double _countDirectShots(
    BoardState board,
    PlayerColor opponent,
    int targetIndex,
  ) {
    var directAttackers = 0.0;
    for (var die = 1; die <= 6; die++) {
      final fromIndex =
          opponent == PlayerColor.black ? targetIndex - die : targetIndex + die;
      if (fromIndex >= 0 && fromIndex < BackgammonConstants.totalPoints) {
        if (BackgammonEngine.countCheckersAt(board, fromIndex, opponent) > 0) {
          directAttackers += 1.0;
        }
      } else if (board.barCount(opponent) > 0) {
        final barEntry = opponent == PlayerColor.black
            ? die - 1
            : BackgammonConstants.totalPoints - die;
        if (barEntry == targetIndex) {
          directAttackers += 1.5;
        }
      }
    }
    return directAttackers;
  }
}
