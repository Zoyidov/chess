import 'chess_engine.dart';

/// A text in the app's three languages.
class Tri {
  const Tri(this.uz, this.ru, this.en);
  final String uz;
  final String ru;
  final String en;

  /// Picks by language code: `uz`, `ru` or anything else for English.
  String pick(String code) => switch (code) {
    'uz' => uz,
    'ru' => ru,
    _ => en,
  };
}

enum LessonTopic { opening, middlegame, endgame }

enum LessonStepKind {
  /// Read and look at the board.
  info,

  /// Play the given moves; the opponent's replies are played for you.
  line,

  /// Give checkmate in one move.
  mate,
}

/// One screen of a lesson.
class LessonStep {
  const LessonStep.info({
    required this.text,
    required this.fen,
    this.highlight = const <String>[],
  }) : kind = LessonStepKind.info,
       line = const <String>[];

  /// [line] is UCI plies, student and opponent alternating, starting with
  /// the student. A student ply may list alternatives separated by `|`.
  const LessonStep.line({
    required this.text,
    required this.fen,
    required this.line,
    this.highlight = const <String>[],
  }) : kind = LessonStepKind.line;

  const LessonStep.mate({
    required this.text,
    required this.fen,
    this.highlight = const <String>[],
  }) : kind = LessonStepKind.mate,
       line = const <String>[];

  final LessonStepKind kind;
  final Tri text;
  final String fen;
  final List<String> line;

  /// Square names to highlight, e.g. `e4`.
  final List<String> highlight;

  bool get isExercise => kind != LessonStepKind.info;

  /// Number of moves the student plays in a [LessonStepKind.line] step.
  int get studentMoves => (line.length + 1) ~/ 2;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.topic,
    required this.title,
    required this.summary,
    required this.steps,
    this.xp = 40,
  });

  final String id;
  final LessonTopic topic;
  final Tri title;
  final Tri summary;
  final List<LessonStep> steps;
  final int xp;

  int get exerciseCount => steps.where((s) => s.isExercise).length;
}

/// XP earned for a finished lesson.
int lessonXp(Lesson lesson, {required int mistakes, required int hints}) =>
    (lesson.xp - mistakes * 5 - hints * 5).clamp(lesson.xp ~/ 4, lesson.xp);

/// Accepted student moves for ply [ply] of a line step.
List<String> acceptedMoves(LessonStep step, int ply) =>
    ply < step.line.length ? step.line[ply].split('|') : const <String>[];

/// Whether [move] matches an accepted UCI move. A promotion written without a
/// piece is taken as a queen, which is what the board plays.
bool lessonMoveMatches(ChessMove move, String expected) {
  if (move.uci == expected) return true;
  return expected.length == 4 &&
      move.promotion == ChessPieceType.queen &&
      move.uci.substring(0, 4) == expected;
}

/// A checkmating move in [fen], or null.
ChessMove? findMateInOne(String fen) {
  final ChessPosition pos = ChessPosition.fromFen(fen);
  for (final ChessMove m in pos.legalMoves) {
    if (pos.makeMove(m).isCheckmate) return m;
  }
  return null;
}

const String _start = kStartFen;

/// Built-in course. Every exercise is checked by `test/lessons_test.dart`.
const List<Lesson> kLessons = <Lesson>[
  // ---------------------------------------------------------------- opening
  Lesson(
    id: 'opening-centre',
    topic: LessonTopic.opening,
    title: Tri('Markazni egallash', 'Захват центра', 'Control the centre'),
    summary: Tri(
      'Birinchi yurishlardan markaz uchun kurashing.',
      'Боритесь за центр с первых ходов.',
      'Fight for the centre from the first move.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: _start,
        highlight: <String>['d4', 'e4', 'd5', 'e5'],
        text: Tri(
          'Markazdagi to‘rt katak (d4, e4, d5, e5) eng muhim joy. Markazdagi donalar ko‘proq katakni nazorat qiladi va tez harakatlanadi.',
          'Четыре центральных поля (d4, e4, d5, e5) самые важные. Фигуры в центре контролируют больше полей и быстрее перебрасываются.',
          'The four central squares (d4, e4, d5, e5) matter most. Pieces in the centre control more squares and move around faster.',
        ),
      ),
      LessonStep.line(
        fen: _start,
        line: <String>['e2e4|d2d4'],
        highlight: <String>['e4', 'd4'],
        text: Tri(
          'Markazni egallang: piyodani e4 yoki d4 ga ikki katak yuring.',
          'Займите центр: пойдите пешкой на два поля, на e4 или d4.',
          'Take the centre: push a pawn two squares to e4 or d4.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'opening-develop',
    topic: LessonTopic.opening,
    title: Tri('Donalarni chiqarish', 'Развитие фигур', 'Develop your pieces'),
    summary: Tri(
      'Ot va fillarni tez o‘yinga olib kiring.',
      'Быстро вводите в игру коней и слонов.',
      'Bring knights and bishops into play quickly.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2',
        highlight: <String>['g1', 'b1', 'f1', 'c1'],
        text: Tri(
          'Debyutda avval otlar va fillarni chiqaring. Bitta donani bekorga ikki marta yurmang va farzinni erta olib chiqmang.',
          'В дебюте сначала выводите коней и слонов. Не ходите одной фигурой дважды без нужды и не выводите ферзя рано.',
          'In the opening, bring out knights and bishops first. Don’t move one piece twice without a reason, and keep the queen back early on.',
        ),
      ),
      LessonStep.line(
        fen: 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq e6 0 2',
        line: <String>['g1f3', 'b8c6', 'f1c4|f1b5'],
        text: Tri(
          'Otni f3 ga chiqarib e5 piyodasiga hujum qiling, keyin filni c4 yoki b5 ga chiqaring.',
          'Выведите коня на f3 с атакой пешки e5, затем слона на c4 или b5.',
          'Play the knight to f3 to hit the e5 pawn, then bring the bishop to c4 or b5.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'opening-italian',
    topic: LessonTopic.opening,
    title: Tri('Italyancha partiya', 'Итальянская партия', 'The Italian Game'),
    summary: Tri(
      'Klassik debyut: markaz va f7 nuqtasiga bosim.',
      'Классический дебют: центр и давление на f7.',
      'A classic opening: the centre and pressure on f7.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen:
            'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3',
        highlight: <String>['c4', 'f7'],
        text: Tri(
          'Italyancha partiya: 1.e4 e5 2.Nf3 Nc6 3.Bc4. Oq fil qora shohning eng zaif nuqtasi f7 ga qaraydi.',
          'Итальянская партия: 1.e4 e5 2.Nf3 Nc6 3.Bc4. Белый слон нацелен на самое слабое поле чёрных, f7.',
          'The Italian Game: 1.e4 e5 2.Nf3 Nc6 3.Bc4. White’s bishop aims at Black’s weakest square, f7.',
        ),
      ),
      LessonStep.line(
        fen: _start,
        line: <String>['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4'],
        text: Tri(
          'Endi o‘zingiz o‘ynang: e4, keyin Nf3, keyin Bc4. Qora javoblarni men yuraman.',
          'Теперь сыграйте сами: e4, затем Nf3 и Bc4. Ответы чёрных я сделаю сам.',
          'Now play it yourself: e4, then Nf3, then Bc4. I’ll play Black’s replies.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'opening-castle',
    topic: LessonTopic.opening,
    title: Tri('Rokirovka', 'Рокировка', 'Castling'),
    summary: Tri(
      'Shohni xavfsiz joyga yashiring.',
      'Спрячьте короля в безопасное место.',
      'Tuck your king away safely.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: 'r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4',
        highlight: <String>['e1', 'g1', 'h1', 'f1'],
        text: Tri(
          'Rokirovkada shoh rok tomonga ikki katak yuradi, rok esa shohning ustidan sakrab o‘tadi. Shoh va rok oldin yurmagan, oradagi kataklar bo‘sh va hujum ostida bo‘lmasligi kerak.',
          'При рокировке король идёт на два поля к ладье, а ладья перепрыгивает через него. Король и ладья не должны были ходить, а поля между ними свободны и не под боем.',
          'When castling, the king moves two squares towards a rook and the rook jumps over it. Neither may have moved, and the squares between must be empty and not attacked.',
        ),
      ),
      LessonStep.line(
        fen: 'r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4',
        line: <String>['e1g1'],
        highlight: <String>['e1', 'g1'],
        text: Tri(
          'Qisqa rokirovka qiling: shohni g1 ga yuring.',
          'Сделайте короткую рокировку: поставьте короля на g1.',
          'Castle short: move the king to g1.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'opening-scholar',
    topic: LessonTopic.opening,
    title: Tri(
      'Bolalar matidan himoya',
      'Защита от детского мата',
      'Stop the Scholar’s Mate',
    ),
    summary: Tri(
      'Erta hujumni to‘xtatishni o‘rganing.',
      'Научитесь отражать раннюю атаку.',
      'Learn to stop an early attack.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen:
            'r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 3 3',
        highlight: <String>['h5', 'c4', 'f7'],
        text: Tri(
          'Oq farzin va fil f7 ga hujum qilmoqda. Himoya qilinmasa, Qxf7 mat bo‘ladi.',
          'Белые ферзь и слон бьют по f7. Без защиты последует Qxf7, мат.',
          'White’s queen and bishop both hit f7. Without a defence, Qxf7 is checkmate.',
        ),
      ),
      LessonStep.line(
        fen:
            'r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 3 3',
        line: <String>['g7g6|d8e7|d8f6'],
        highlight: <String>['f7'],
        text: Tri(
          'Qora bilan f7 ni himoya qiling: g6, Qe7 yoki Qf6.',
          'Защитите f7 за чёрных: g6, Qe7 или Qf6.',
          'Defend f7 as Black: g6, Qe7 or Qf6.',
        ),
      ),
    ],
  ),

  // -------------------------------------------------------------- middlegame
  Lesson(
    id: 'tactics-fork',
    topic: LessonTopic.middlegame,
    title: Tri('Vilka', 'Вилка', 'The fork'),
    summary: Tri(
      'Bir yurishda ikki narsaga hujum qiling.',
      'Атакуйте две цели одним ходом.',
      'Attack two targets with one move.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: 'r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1',
        highlight: <String>['c7', 'e8', 'a8'],
        text: Tri(
          'Vilka – bitta dona bir vaqtda ikki narsaga hujum qiladi. Raqib faqat bittasini qutqara oladi. Otlar vilkaga ayniqsa usta.',
          'Вилка: одна фигура атакует сразу две цели, и соперник спасёт только одну. Кони особенно хороши в вилках.',
          'A fork is one piece attacking two targets at once, so only one can be saved. Knights are especially good at it.',
        ),
      ),
      LessonStep.line(
        fen: 'r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1',
        line: <String>['b5c7', 'e8d7', 'c7a8'],
        text: Tri(
          'Ot bilan shohga shax bering va rokka hujum qiling, keyin rokni oling.',
          'Дайте конём шах с атакой ладьи, а затем заберите ладью.',
          'Check the king with the knight while hitting the rook, then take the rook.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'tactics-pin',
    topic: LessonTopic.middlegame,
    title: Tri('Bog‘lash', 'Связка', 'The pin'),
    summary: Tri(
      'Donani shohga bog‘lab, yurolmas qilib qo‘ying.',
      'Свяжите фигуру с королём, чтобы она не могла ходить.',
      'Pin a piece to its king so it can’t move.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: '4k3/8/2n5/8/8/8/8/4KB2 w - - 0 1',
        highlight: <String>['b5', 'c6', 'e8'],
        text: Tri(
          'Bog‘lashda dona o‘z orqasidagi shohni yopib turadi. U yursa shoh hujum ostida qoladi, shuning uchun yura olmaydi.',
          'При связке фигура закрывает собой короля. Если она уйдёт, король окажется под ударом, поэтому ходить ей нельзя.',
          'In a pin, a piece shields its king. If it moved, the king would be attacked, so it can’t move.',
        ),
      ),
      LessonStep.line(
        fen: '4k3/8/2n5/8/8/8/8/4KB2 w - - 0 1',
        line: <String>['f1b5'],
        text: Tri(
          'Filni shunday qo‘yingki, c6 dagi ot e8 dagi shohga bog‘lansin.',
          'Поставьте слона так, чтобы конь c6 оказался связан с королём e8.',
          'Place the bishop so the knight on c6 is pinned to the king on e8.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'tactics-skewer',
    topic: LessonTopic.middlegame,
    title: Tri('Sanchish', 'Сквозной удар', 'The skewer'),
    summary: Tri(
      'Shohga hujum qilib, orqasidagi donani yutib oling.',
      'Атакуйте короля и выиграйте фигуру за ним.',
      'Attack the king and win the piece behind it.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: '4q3/8/8/4k3/8/8/8/R6K w - - 0 1',
        highlight: <String>['e5', 'e8'],
        text: Tri(
          'Sanchish bog‘lashning teskarisi: oldindagi qimmat dona (shoh) qochishga majbur, orqasidagi dona esa olinadi.',
          'Сквозной удар обратен связке: ценная фигура впереди (король) обязана уйти, и фигура за ней теряется.',
          'A skewer is a reverse pin: the valuable piece in front (the king) must move, and the piece behind it is lost.',
        ),
      ),
      LessonStep.line(
        fen: '4q3/8/8/4k3/8/8/8/R6K w - - 0 1',
        line: <String>['a1e1', 'e5d5', 'e1e8'],
        text: Tri(
          'Rok bilan e-chiziqdan shax bering, shoh qochgach farzinni oling.',
          'Дайте ладьёй шах по линии e, а когда король уйдёт, заберите ферзя.',
          'Check along the e-file with the rook, then take the queen once the king steps away.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'tactics-discovered',
    topic: LessonTopic.middlegame,
    title: Tri('Ochiq shax', 'Вскрытый шах', 'Discovered check'),
    summary: Tri(
      'Bir dona yurib, ikkinchisining hujumini oching.',
      'Отойдите одной фигурой и откройте удар другой.',
      'Move one piece to unleash another.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: '4k3/8/8/2q5/4N3/8/8/4R2K w - - 0 1',
        highlight: <String>['e1', 'e4', 'e8'],
        text: Tri(
          'e4 dagi ot rokning yo‘lini to‘sib turibdi. Ot ketsa, rok shohga shax beradi, ot esa shu payt boshqa narsani olishi mumkin.',
          'Конь e4 загораживает ладью. Когда он уйдёт, ладья даст шах, а конь тем временем может что-то забрать.',
          'The knight on e4 blocks the rook. When it moves, the rook gives check, and the knight is free to grab something.',
        ),
      ),
      LessonStep.line(
        fen: '4k3/8/8/2q5/4N3/8/8/4R2K w - - 0 1',
        line: <String>['e4c5'],
        text: Tri(
          'Ot bilan farzinni oling: rok bir vaqtda shohga shax beradi.',
          'Заберите конём ферзя: ладья одновременно объявит шах.',
          'Take the queen with the knight: the rook gives check at the same time.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'tactics-back-rank',
    topic: LessonTopic.middlegame,
    title: Tri(
      'Orqa qator mati',
      'Мат по последней горизонтали',
      'Back-rank mate',
    ),
    summary: Tri(
      'O‘z piyodalari bilan qamalgan shohni mat qiling.',
      'Поставьте мат королю, запертому своими пешками.',
      'Mate a king trapped by its own pawns.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: '6k1/5ppp/8/8/8/8/8/3R2K1 w - - 0 1',
        highlight: <String>['f7', 'g7', 'h7', 'g8'],
        text: Tri(
          'Qora shohning oldidagi piyodalar unga chiqish yo‘lini yopib qo‘ygan. Oxirgi qatorga chiqqan rok yoki farzin mat qiladi.',
          'Пешки перед чёрным королём отрезали ему выход. Ладья или ферзь на последней горизонтали ставят мат.',
          'The pawns in front of Black’s king block its escape. A rook or queen on the back rank gives mate.',
        ),
      ),
      LessonStep.mate(
        fen: '6k1/5ppp/8/8/8/8/8/3R2K1 w - - 0 1',
        text: Tri(
          'Bir yurishda mat qiling.',
          'Поставьте мат в один ход.',
          'Checkmate in one move.',
        ),
      ),
    ],
  ),

  // ---------------------------------------------------------------- endgame
  Lesson(
    id: 'endgame-queen-mate',
    topic: LessonTopic.endgame,
    title: Tri('Farzin bilan mat', 'Мат ферзём', 'Mate with the queen'),
    summary: Tri(
      'Shoh va farzin bilan mat qilishni o‘rganing.',
      'Научитесь матовать королём и ферзём.',
      'Learn to mate with king and queen.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: 'k7/7Q/1K6/8/8/8/8/8 w - - 0 1',
        highlight: <String>['a8', 'b6'],
        text: Tri(
          'Shoh va farzin raqib shohini chetga siqib, mat qiladi. Shoh farzinni himoya qilsa, farzin raqib shohining yoniga ham bora oladi.',
          'Король и ферзь прижимают короля соперника к краю и ставят мат. Если ферзь защищён королём, он может встать вплотную к королю соперника.',
          'King and queen push the enemy king to the edge and mate it. When your king guards the queen, the queen can stand right next to the enemy king.',
        ),
      ),
      LessonStep.mate(
        fen: 'k7/7Q/1K6/8/8/8/8/8 w - - 0 1',
        text: Tri(
          'Farzin bilan bir yurishda mat qiling.',
          'Поставьте мат ферзём в один ход.',
          'Mate with the queen in one move.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'endgame-ladder',
    topic: LessonTopic.endgame,
    title: Tri('Ikki rok bilan mat', 'Мат двумя ладьями', 'The rook ladder'),
    summary: Tri(
      'Roklar navbatma-navbat shohni chetga haydaydi.',
      'Ладьи по очереди оттесняют короля к краю.',
      'Rooks take turns pushing the king to the edge.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: '7k/1R6/8/8/8/8/8/R5K1 w - - 0 1',
        highlight: <String>['b7', 'a1'],
        text: Tri(
          'Bir rok shohni bir qatordan o‘tkazmaydi, ikkinchisi keyingi qatordan shax beradi. Bu “narvon” usuli.',
          'Одна ладья отрезает короля по горизонтали, другая даёт шах на следующей. Это «лесенка».',
          'One rook cuts the king off along a rank while the other checks on the next one. This is the “ladder”.',
        ),
      ),
      LessonStep.mate(
        fen: '7k/1R6/8/8/8/8/8/R5K1 w - - 0 1',
        text: Tri(
          'Ikkinchi rok bilan mat qiling.',
          'Поставьте мат второй ладьёй.',
          'Mate with the second rook.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'endgame-promotion',
    topic: LessonTopic.endgame,
    title: Tri(
      'Piyodani farzinga aylantirish',
      'Превращение пешки',
      'Promote a pawn',
    ),
    summary: Tri(
      'Oxirgi qatorga yetgan piyoda yangi donaga aylanadi.',
      'Пешка на последней горизонтали превращается в фигуру.',
      'A pawn that reaches the last rank becomes a new piece.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: '8/4P3/8/8/8/8/k7/4K3 w - - 0 1',
        highlight: <String>['e7', 'e8'],
        text: Tri(
          'Piyoda oxirgi qatorga yetganda farzin, rok, fil yoki otga aylanadi. Ko‘pincha eng kuchli dona – farzin tanlanadi.',
          'Дойдя до последней горизонтали, пешка превращается в ферзя, ладью, слона или коня. Чаще всего выбирают ферзя.',
          'When a pawn reaches the last rank it becomes a queen, rook, bishop or knight. Usually the queen is the best choice.',
        ),
      ),
      LessonStep.line(
        fen: '8/4P3/8/8/8/8/k7/4K3 w - - 0 1',
        line: <String>['e7e8q'],
        text: Tri(
          'Piyodani e8 ga yuring va farzin oling.',
          'Пройдите пешкой на e8 и получите ферзя.',
          'Push the pawn to e8 and make a queen.',
        ),
      ),
    ],
  ),
  Lesson(
    id: 'endgame-stalemate',
    topic: LessonTopic.endgame,
    title: Tri('Patdan saqlaning', 'Осторожно, пат', 'Avoid stalemate'),
    summary: Tri(
      'G‘alabani durangga aylantirib yubormang.',
      'Не упустите победу в ничью.',
      'Don’t let a win slip into a draw.',
    ),
    steps: <LessonStep>[
      LessonStep.info(
        fen: 'k7/8/2K5/8/8/8/8/1Q6 w - - 0 1',
        highlight: <String>['a8'],
        text: Tri(
          'Pat – navbat kelgan tomonda shax yo‘q, lekin qonuniy yurish ham yo‘q. Bu durang. Masalan, bu yerda Qb6 pat bo‘ladi.',
          'Пат: у стороны, чей ход, нет шаха, но нет и ни одного хода. Это ничья. Например, здесь Qb6 — пат.',
          'Stalemate: the side to move is not in check but has no legal move. It’s a draw. Here, for example, Qb6 would be stalemate.',
        ),
      ),
      LessonStep.mate(
        fen: 'k7/8/2K5/8/8/8/8/1Q6 w - - 0 1',
        text: Tri(
          'Pat qilmasdan, bir yurishda mat qiling.',
          'Поставьте мат в один ход, не допустив пата.',
          'Give mate in one without stalemating.',
        ),
      ),
    ],
  ),
];

List<Lesson> lessonsOf(LessonTopic topic) =>
    kLessons.where((l) => l.topic == topic).toList();
