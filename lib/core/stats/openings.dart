/// Common openings by their first moves (UCI). The longest match wins.
const List<(List<String>, String)> kOpenings = <(List<String>, String)>[
  (<String>['e2e4'], "King's Pawn Opening"),
  (<String>['d2d4'], "Queen's Pawn Opening"),
  (<String>['c2c4'], 'English Opening'),
  (<String>['g1f3'], 'Réti Opening'),
  (<String>['f2f4'], "Bird's Opening"),
  (<String>['b2b3'], 'Nimzo-Larsen Attack'),
  (<String>['g2g3'], "King's Fianchetto"),
  (<String>['e2e4', 'e7e5'], 'Open Game'),
  (<String>['e2e4', 'c7c5'], 'Sicilian Defense'),
  (<String>['e2e4', 'e7e6'], 'French Defense'),
  (<String>['e2e4', 'c7c6'], 'Caro-Kann Defense'),
  (<String>['e2e4', 'd7d5'], 'Scandinavian Defense'),
  (<String>['e2e4', 'd7d6'], 'Pirc Defense'),
  (<String>['e2e4', 'g8f6'], "Alekhine's Defense"),
  (<String>['e2e4', 'g7g6'], 'Modern Defense'),
  (<String>['e2e4', 'b8c6'], 'Nimzowitsch Defense'),
  (<String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1b5'], 'Ruy Lopez'),
  (<String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4'], 'Italian Game'),
  (<String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'd2d4'], 'Scotch Game'),
  (<String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'b1c3'], 'Three Knights Game'),
  (
    <String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'b1c3', 'g8f6'],
    'Four Knights Game',
  ),
  (<String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'f8c5'], 'Giuoco Piano'),
  (
    <String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6'],
    'Two Knights Defense',
  ),
  (<String>['e2e4', 'e7e5', 'g1f3', 'g8f6'], 'Petrov Defense'),
  (<String>['e2e4', 'e7e5', 'g1f3', 'd7d6'], 'Philidor Defense'),
  (<String>['e2e4', 'e7e5', 'f2f4'], "King's Gambit"),
  (<String>['e2e4', 'e7e5', 'b1c3'], 'Vienna Game'),
  (<String>['e2e4', 'e7e5', 'f1c4'], "Bishop's Opening"),
  (<String>['e2e4', 'e7e5', 'd2d4'], 'Center Game'),
  (<String>['e2e4', 'c7c5', 'g1f3', 'd7d6'], 'Sicilian Defense'),
  (<String>['e2e4', 'c7c5', 'b1c3'], 'Sicilian, Closed'),
  (<String>['e2e4', 'c7c5', 'c2c3'], 'Sicilian, Alapin'),
  (<String>['e2e4', 'e7e6', 'd2d4', 'd7d5'], 'French Defense'),
  (<String>['e2e4', 'c7c6', 'd2d4', 'd7d5'], 'Caro-Kann Defense'),
  (<String>['d2d4', 'd7d5'], 'Closed Game'),
  (<String>['d2d4', 'd7d5', 'c2c4'], "Queen's Gambit"),
  (<String>['d2d4', 'd7d5', 'c2c4', 'e7e6'], "Queen's Gambit Declined"),
  (<String>['d2d4', 'd7d5', 'c2c4', 'd5c4'], "Queen's Gambit Accepted"),
  (<String>['d2d4', 'd7d5', 'c2c4', 'c7c6'], 'Slav Defense'),
  (<String>['d2d4', 'd7d5', 'c1f4'], 'London System'),
  (<String>['d2d4', 'g8f6', 'c1f4'], 'London System'),
  (<String>['d2d4', 'd7d5', 'g1f3', 'g8f6', 'c1f4'], 'London System'),
  (<String>['d2d4', 'g8f6'], 'Indian Defense'),
  (<String>['d2d4', 'g8f6', 'c2c4', 'g7g6'], "King's Indian Defense"),
  (
    <String>['d2d4', 'g8f6', 'c2c4', 'e7e6', 'b1c3', 'f8b4'],
    'Nimzo-Indian Defense',
  ),
  (
    <String>['d2d4', 'g8f6', 'c2c4', 'e7e6', 'g1f3', 'b7b6'],
    "Queen's Indian Defense",
  ),
  (
    <String>['d2d4', 'g8f6', 'c2c4', 'g7g6', 'b1c3', 'd7d5'],
    'Grünfeld Defense',
  ),
  (<String>['d2d4', 'g8f6', 'c2c4', 'c7c5'], 'Benoni Defense'),
  (<String>['d2d4', 'f7f5'], 'Dutch Defense'),
  (<String>['c2c4', 'e7e5'], 'English, Reversed Sicilian'),
  (<String>['c2c4', 'c7c5'], 'English, Symmetrical'),
];

/// The name of the opening the game started with, or null when the first
/// move isn't in the table.
String? openingName(List<String> moves) {
  String? best;
  int bestLen = 0;
  for (final (List<String> line, String name) in kOpenings) {
    if (line.length <= bestLen || line.length > moves.length) continue;
    bool match = true;
    for (int i = 0; i < line.length; i++) {
      if (moves[i] != line[i]) {
        match = false;
        break;
      }
    }
    if (match) {
      best = name;
      bestLen = line.length;
    }
  }
  return best;
}
