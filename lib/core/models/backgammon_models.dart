enum PlayerColor {
  white,
  black;

  PlayerColor get opponent =>
      this == PlayerColor.white ? PlayerColor.black : PlayerColor.white;
}

enum WinType {
  normal,
  gammon,
  backgammon,
}

enum GamePhase {
  readyToRoll,
  rolling,
  playerTurn,
  aiThinking,
  aiAnimating,
  gameOver,
}

class BackgammonConstants {
  static const int totalPoints = 24;
  static const int checkersPerPlayer = 15;
  static const int barPoint = -1;
  static const int offPoint = 24;
}

class Move {
  const Move({
    required this.from,
    required this.to,
    required this.die,
    this.isHit = false,
  });

  /// -1 means Bar, 0..23 means board points (1..24).
  final int from;

  /// 0..23 means board points (1..24), 24 means Bear Off.
  final int to;

  final int die;
  final bool isHit;

  bool get isFromBar => from == BackgammonConstants.barPoint;
  bool get isToOff => to == BackgammonConstants.offPoint;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Move &&
        other.from == from &&
        other.to == to &&
        other.die == die &&
        other.isHit == isHit;
  }

  @override
  int get hashCode => Object.hash(from, to, die, isHit);
}

class BoardState {
  BoardState({
    required List<int> points,
    this.whiteBar = 0,
    this.blackBar = 0,
    this.whiteBorneOff = 0,
    this.blackBorneOff = 0,
  }) : points = List<int>.from(points);

  /// 24 points indexed 0..23.
  /// Positive = white checkers (User), moving 23 -> 0 (Home: 0..5).
  /// Negative = black checkers (AI), moving 0 -> 23 (Home: 18..23).
  final List<int> points;
  int whiteBar;
  int blackBar;
  int whiteBorneOff;
  int blackBorneOff;

  BoardState copy() {
    return BoardState(
      points: points,
      whiteBar: whiteBar,
      blackBar: blackBar,
      whiteBorneOff: whiteBorneOff,
      blackBorneOff: blackBorneOff,
    );
  }

  int barCount(PlayerColor player) =>
      player == PlayerColor.white ? whiteBar : blackBar;

  void addBar(PlayerColor player, int delta) {
    if (player == PlayerColor.white) {
      whiteBar += delta;
    } else {
      blackBar += delta;
    }
  }

  int borneOffCount(PlayerColor player) =>
      player == PlayerColor.white ? whiteBorneOff : blackBorneOff;

  void addBorneOff(PlayerColor player, int delta) {
    if (player == PlayerColor.white) {
      whiteBorneOff += delta;
    } else {
      blackBorneOff += delta;
    }
  }

  String serialize() {
    return '${points.join(",")}|$whiteBar:$blackBar|$whiteBorneOff:$blackBorneOff';
  }
}

class TurnSequence {
  const TurnSequence({
    required this.moves,
    required this.resultingBoard,
  });

  final List<Move> moves;
  final BoardState resultingBoard;
}

class GameResult {
  const GameResult({
    required this.winner,
    required this.winType,
    required this.pointsAwarded,
  });

  final PlayerColor winner;
  final WinType winType;
  final int pointsAwarded;
}

class PlayerStats {
  const PlayerStats({
    this.gamesPlayed = 0,
    this.wins = 0,
    this.losses = 0,
    this.gammons = 0,
    this.backgammons = 0,
  });

  final int gamesPlayed;
  final int wins;
  final int losses;
  final int gammons;
  final int backgammons;
}
