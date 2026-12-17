import 'chess_engine.dart';
import 'lessons.dart';

/// A named opening taught move by move, which the AI can also play.
class ChessOpening {
  const ChessOpening({
    required this.id,
    required this.name,
    required this.summary,
    required this.side,
    required this.moves,
    required this.notes,
  });

  final String id;
  final Tri name;
  final Tri summary;

  /// The side whose opening this is; practice is played from this side.
  final PieceSide side;

  /// UCI plies from the start position.
  final List<String> moves;

  /// One comment for each ply in [moves].
  final List<Tri> notes;

  /// The position before ply [ply] (0 is the start position).
  String fenAt(int ply) {
    ChessPosition pos = ChessPosition.fromFen(kStartFen);
    for (int i = 0; i < ply && i < moves.length; i++) {
      pos = pos.makeMove(pos.parseMove(moves[i])!);
    }
    return pos.fen;
  }

  /// A practice lesson: the student plays this opening's side and the
  /// other side's replies are played for them.
  Lesson toLesson() {
    final bool black = side == PieceSide.black;
    return Lesson(
      id: 'opening-book-$id',
      topic: LessonTopic.opening,
      title: name,
      summary: summary,
      xp: 30,
      steps: <LessonStep>[
        LessonStep.line(
          fen: black ? fenAt(1) : kStartFen,
          line: black ? moves.sublist(1) : moves,
          text: const Tri(
            'Debyutni o‘zingiz o‘ynang. Raqib javoblarini men yuraman.',
            'Сыграйте дебют сами. Ответы соперника я сделаю сам.',
            'Play the opening yourself. I’ll play the other side’s replies.',
          ),
        ),
      ],
    );
  }
}

/// The book move for the next ply of [opening] after [played], or null
/// when the game has left the opening or the opening is over.
String? openingBookMove(ChessOpening? opening, List<String> played) {
  if (opening == null || played.length >= opening.moves.length) return null;
  for (int i = 0; i < played.length; i++) {
    if (played[i] != opening.moves[i]) return null;
  }
  return opening.moves[played.length];
}

ChessOpening? openingById(String? id) {
  for (final ChessOpening o in kOpenings) {
    if (o.id == id) return o;
  }
  return null;
}

/// Popular openings. Every line is checked by `test/openings_test.dart`.
const List<ChessOpening> kOpenings = <ChessOpening>[
  ChessOpening(
    id: 'italian',
    name: Tri('Italyancha partiya', 'Итальянская партия', 'Italian Game'),
    summary: Tri(
      'Tez rivojlanish va f7 ga bosim.',
      'Быстрое развитие и давление на f7.',
      'Quick development and pressure on f7.',
    ),
    side: PieceSide.white,
    moves: <String>[
      'e2e4',
      'e7e5',
      'g1f3',
      'b8c6',
      'f1c4',
      'f8c5',
      'c2c3',
      'g8f6',
      'd2d4',
    ],
    notes: <Tri>[
      Tri(
        'Oq markazni egallaydi va fil hamda farzga yo‘l ochadi.',
        'Белые занимают центр и открывают путь слону и ферзю.',
        'White takes the centre and frees the bishop and queen.',
      ),
      Tri(
        'Qora ham markazda teng turadi.',
        'Чёрные тоже стоят в центре.',
        'Black claims the centre too.',
      ),
      Tri(
        'Ot e5 piyodaga hujum qiladi va rivojlanadi.',
        'Конь нападает на пешку e5 и развивается.',
        'The knight attacks e5 and develops.',
      ),
      Tri(
        'Qora ot bilan e5 ni himoya qiladi.',
        'Чёрные защищают e5 конём.',
        'Black defends e5 with the knight.',
      ),
      Tri(
        'Italyancha fil: u qoraning eng zaif nuqtasi f7 ga qaraydi.',
        'Итальянский слон смотрит на самое слабое поле чёрных, f7.',
        'The Italian bishop eyes Black’s weakest square, f7.',
      ),
      Tri(
        'Qora ham filini faol joyga chiqaradi va f2 ga qaraydi.',
        'Чёрные тоже выводят слона активно и смотрят на f2.',
        'Black also develops the bishop actively, eyeing f2.',
      ),
      Tri(
        'c3 piyodasi d4 yurishini tayyorlaydi.',
        'Пешка c3 готовит ход d4.',
        'c3 prepares the d4 push.',
      ),
      Tri(
        'Qora e4 ga bosim qiladi va rokirovkaga tayyorlanadi.',
        'Чёрные давят на e4 и готовят рокировку.',
        'Black hits e4 and gets ready to castle.',
      ),
      Tri(
        'Oq katta markaz quradi. Bu Juoko Piano deb ataladi.',
        'Белые строят большой центр. Это Джуоко пиано.',
        'White builds a big centre. This is the Giuoco Piano.',
      ),
    ],
  ),
  ChessOpening(
    id: 'ruy-lopez',
    name: Tri('Ispancha partiya', 'Испанская партия', 'Ruy Lopez'),
    summary: Tri(
      'e5 ni himoya qilayotgan otga bosim.',
      'Давление на коня, защищающего e5.',
      'Pressure on the knight that guards e5.',
    ),
    side: PieceSide.white,
    moves: <String>[
      'e2e4',
      'e7e5',
      'g1f3',
      'b8c6',
      'f1b5',
      'a7a6',
      'b5a4',
      'g8f6',
      'e1g1',
      'f8e7',
    ],
    notes: <Tri>[
      Tri(
        'Oq markazni egallaydi.',
        'Белые занимают центр.',
        'White takes the centre.',
      ),
      Tri(
        'Qora markazda javob beradi.',
        'Чёрные отвечают в центре.',
        'Black answers in the centre.',
      ),
      Tri(
        'Ot e5 ga hujum qiladi.',
        'Конь нападает на e5.',
        'The knight attacks e5.',
      ),
      Tri(
        'Qora e5 ni ot bilan himoya qiladi.',
        'Чёрные защищают e5 конём.',
        'Black defends e5 with the knight.',
      ),
      Tri(
        'Ispancha fil: e5 ni himoya qilayotgan otga bosim qiladi.',
        'Испанский слон давит на коня, который защищает e5.',
        'The Spanish bishop pressures the knight that guards e5.',
      ),
      Tri(
        'Qora filni so‘raydi: chekinasizmi yoki almashasizmi?',
        'Чёрные спрашивают слона: отступить или разменяться?',
        'Black asks the bishop: retreat or trade?',
      ),
      Tri(
        'Fil a4 ga chekinadi va bosimni saqlaydi.',
        'Слон отходит на a4 и сохраняет давление.',
        'The bishop steps back to a4 and keeps the pressure.',
      ),
      Tri(
        'Qora rivojlanadi va e4 ga hujum qiladi.',
        'Чёрные развиваются и нападают на e4.',
        'Black develops and attacks e4.',
      ),
      Tri(
        'Oq rokirovka qiladi: shoh xavfsiz, ruh markazga yaqin.',
        'Белые рокируют: король в безопасности, ладья ближе к центру.',
        'White castles: the king is safe and the rook comes closer.',
      ),
      Tri(
        'Qora filni chiqaradi va rokirovkaga tayyorlanadi.',
        'Чёрные выводят слона и готовят рокировку.',
        'Black develops the bishop and prepares to castle.',
      ),
    ],
  ),
  ChessOpening(
    id: 'sicilian',
    name: Tri('Sitsiliya himoyasi', 'Сицилианская защита', 'Sicilian Defence'),
    summary: Tri(
      'e4 ga qarshi eng mashhur va keskin javob.',
      'Самый популярный и острый ответ на e4.',
      'The most popular and sharpest answer to e4.',
    ),
    side: PieceSide.black,
    moves: <String>[
      'e2e4',
      'c7c5',
      'g1f3',
      'd7d6',
      'd2d4',
      'c5d4',
      'f3d4',
      'g8f6',
      'b1c3',
      'a7a6',
    ],
    notes: <Tri>[
      Tri(
        'Oq e4 bilan boshlaydi.',
        'Белые начинают e4.',
        'White starts with e4.',
      ),
      Tri(
        'Sitsiliya: qora d4 ni yon tomondan nazorat qiladi.',
        'Сицилианская: чёрные контролируют d4 с фланга.',
        'The Sicilian: Black controls d4 from the side.',
      ),
      Tri(
        'Oq rivojlanadi va d4 ni tayyorlaydi.',
        'Белые развиваются и готовят d4.',
        'White develops and prepares d4.',
      ),
      Tri(
        'd6 e5 katagini nazorat qiladi va filga yo‘l ochadi.',
        'd6 контролирует e5 и открывает слона.',
        'd6 covers e5 and frees the bishop.',
      ),
      Tri(
        'Oq markazni ochadi.',
        'Белые вскрывают центр.',
        'White opens the centre.',
      ),
      Tri(
        'Qora almashadi: chetdagi piyoda markaziy piyodaga almashdi.',
        'Чёрные меняют фланговую пешку на центральную.',
        'Black trades a side pawn for a centre pawn.',
      ),
      Tri(
        'Oq ot bilan qaytarib oladi.',
        'Белые бьют обратно конём.',
        'White takes back with the knight.',
      ),
      Tri(
        'Qora rivojlanadi va e4 ga hujum qiladi.',
        'Чёрные развиваются и нападают на e4.',
        'Black develops and attacks e4.',
      ),
      Tri(
        'Oq e4 ni ot bilan himoya qiladi.',
        'Белые защищают e4 конём.',
        'White defends e4 with the knight.',
      ),
      Tri(
        'Naydorf: a6 b5 katagini nazorat qiladi va qanotda o‘yinni tayyorlaydi.',
        'Найдорф: a6 контролирует b5 и готовит игру на фланге.',
        'The Najdorf: a6 covers b5 and prepares queenside play.',
      ),
    ],
  ),
  ChessOpening(
    id: 'french',
    name: Tri('Fransuz himoyasi', 'Французская защита', 'French Defence'),
    summary: Tri(
      'Mustahkam qurilma va d5 bilan markazga zarba.',
      'Прочная позиция и удар по центру ходом d5.',
      'A solid setup that strikes the centre with d5.',
    ),
    side: PieceSide.black,
    moves: <String>[
      'e2e4',
      'e7e6',
      'd2d4',
      'd7d5',
      'b1c3',
      'g8f6',
      'c1g5',
      'f8e7',
    ],
    notes: <Tri>[
      Tri(
        'Oq e4 bilan boshlaydi.',
        'Белые начинают e4.',
        'White starts with e4.',
      ),
      Tri(
        'Fransuz: e6 d5 yurishini tayyorlaydi.',
        'Французская: e6 готовит d5.',
        'The French: e6 prepares d5.',
      ),
      Tri(
        'Oq ikki piyoda bilan markazni egallaydi.',
        'Белые занимают центр двумя пешками.',
        'White takes the centre with two pawns.',
      ),
      Tri(
        'Qora e4 piyodasiga zarba beradi.',
        'Чёрные бьют по пешке e4.',
        'Black strikes at the e4 pawn.',
      ),
      Tri(
        'Oq e4 ni ot bilan himoya qiladi.',
        'Белые защищают e4 конём.',
        'White defends e4 with the knight.',
      ),
      Tri(
        'Qora rivojlanadi va e4 ga yana bosim qiladi.',
        'Чёрные развиваются и снова давят на e4.',
        'Black develops and adds pressure on e4.',
      ),
      Tri(
        'Oq fil f6 dagi otni bog‘laydi.',
        'Белый слон связывает коня f6.',
        'White’s bishop pins the knight on f6.',
      ),
      Tri(
        'Qora bog‘lanishni fil bilan yechadi.',
        'Чёрные снимают связку слоном.',
        'Black breaks the pin with the bishop.',
      ),
    ],
  ),
  ChessOpening(
    id: 'queens-gambit',
    name: Tri('Farzin gambiti', 'Ферзевый гамбит', 'Queen’s Gambit'),
    summary: Tri(
      'Oq markaz uchun piyodani taklif qiladi.',
      'Белые предлагают пешку за центр.',
      'White offers a pawn for the centre.',
    ),
    side: PieceSide.white,
    moves: <String>[
      'd2d4',
      'd7d5',
      'c2c4',
      'e7e6',
      'b1c3',
      'g8f6',
      'c1g5',
      'f8e7',
    ],
    notes: <Tri>[
      Tri(
        'Oq farz piyodasi bilan markazni egallaydi.',
        'Белые занимают центр ферзевой пешкой.',
        'White takes the centre with the queen’s pawn.',
      ),
      Tri(
        'Qora d5 bilan javob beradi.',
        'Чёрные отвечают d5.',
        'Black answers with d5.',
      ),
      Tri(
        'Gambit: c4 piyodasi d5 ni markazdan chalg‘itmoqchi.',
        'Гамбит: пешка c4 хочет отвлечь d5 из центра.',
        'The gambit: c4 tries to lure d5 away from the centre.',
      ),
      Tri(
        'Rad etilgan gambit: qora d5 ni e6 bilan mustahkamlaydi.',
        'Отказанный гамбит: чёрные укрепляют d5 ходом e6.',
        'Gambit declined: Black supports d5 with e6.',
      ),
      Tri(
        'Oq d5 ga bosimni oshiradi.',
        'Белые усиливают давление на d5.',
        'White adds pressure on d5.',
      ),
      Tri(
        'Qora d5 ni himoya qiladi va rivojlanadi.',
        'Чёрные защищают d5 и развиваются.',
        'Black guards d5 and develops.',
      ),
      Tri(
        'Fil otni bog‘laydi va d5 himoyachisini zaiflashtiradi.',
        'Слон связывает коня и ослабляет защиту d5.',
        'The bishop pins the knight, a defender of d5.',
      ),
      Tri(
        'Qora bog‘lanishni yechadi va rokirovkaga tayyorlanadi.',
        'Чёрные снимают связку и готовят рокировку.',
        'Black breaks the pin and prepares to castle.',
      ),
    ],
  ),
  ChessOpening(
    id: 'caro-kann',
    name: Tri('Karo-Kann himoyasi', 'Защита Каро — Канн', 'Caro-Kann Defence'),
    summary: Tri(
      'Mustahkam himoya, oq maydon fili erkin qoladi.',
      'Надёжная защита, белопольный слон остаётся свободным.',
      'A solid defence that keeps the light bishop free.',
    ),
    side: PieceSide.black,
    moves: <String>[
      'e2e4',
      'c7c6',
      'd2d4',
      'd7d5',
      'b1c3',
      'd5e4',
      'c3e4',
      'c8f5',
    ],
    notes: <Tri>[
      Tri(
        'Oq e4 bilan boshlaydi.',
        'Белые начинают e4.',
        'White starts with e4.',
      ),
      Tri(
        'Karo-Kann: c6 d5 ni tayyorlaydi.',
        'Каро — Канн: c6 готовит d5.',
        'The Caro-Kann: c6 prepares d5.',
      ),
      Tri(
        'Oq markazni egallaydi.',
        'Белые занимают центр.',
        'White takes the centre.',
      ),
      Tri(
        'Qora e4 ga zarba beradi.',
        'Чёрные бьют по e4.',
        'Black strikes at e4.',
      ),
      Tri(
        'Oq e4 ni ot bilan himoya qiladi.',
        'Белые защищают e4 конём.',
        'White defends e4 with the knight.',
      ),
      Tri(
        'Qora markazda almashadi.',
        'Чёрные меняются в центре.',
        'Black trades in the centre.',
      ),
      Tri(
        'Oq ot bilan qaytarib oladi.',
        'Белые бьют обратно конём.',
        'White takes back with the knight.',
      ),
      Tri(
        'Fil otga hujum qiladi va piyodalar zanjiridan tashqariga chiqadi.',
        'Слон нападает на коня и выходит за цепь пешек.',
        'The bishop hits the knight and gets outside the pawn chain.',
      ),
    ],
  ),
  ChessOpening(
    id: 'london',
    name: Tri('London tizimi', 'Лондонская система', 'London System'),
    summary: Tri(
      'Oddiy va ishonchli qurilma: d4, Bf4, e3.',
      'Простая и надёжная схема: d4, Bf4, e3.',
      'A simple, reliable setup: d4, Bf4, e3.',
    ),
    side: PieceSide.white,
    moves: <String>[
      'd2d4',
      'd7d5',
      'c1f4',
      'g8f6',
      'e2e3',
      'e7e6',
      'g1f3',
      'c7c5',
      'c2c3',
      'b8c6',
    ],
    notes: <Tri>[
      Tri(
        'Oq d4 bilan boshlaydi.',
        'Белые начинают d4.',
        'White starts with d4.',
      ),
      Tri(
        'Qora markazda teng turadi.',
        'Чёрные стоят в центре.',
        'Black holds the centre.',
      ),
      Tri(
        'London fili: e3 dan oldin f4 ga chiqadi.',
        'Лондонский слон выходит на f4 до хода e3.',
        'The London bishop comes to f4 before e3.',
      ),
      Tri('Qora rivojlanadi.', 'Чёрные развиваются.', 'Black develops.'),
      Tri(
        'e3 d4 ni mustahkamlaydi va ikkinchi filga yo‘l ochadi.',
        'e3 укрепляет d4 и открывает второго слона.',
        'e3 supports d4 and frees the other bishop.',
      ),
      Tri(
        'Qora ham mustahkam turadi.',
        'Чёрные тоже играют надёжно.',
        'Black stays solid too.',
      ),
      Tri(
        'Ot rivojlanadi va e5 ni nazorat qiladi.',
        'Конь развивается и контролирует e5.',
        'The knight develops and covers e5.',
      ),
      Tri(
        'Qora d4 ga zarba beradi.',
        'Чёрные бьют по d4.',
        'Black strikes at d4.',
      ),
      Tri(
        'c3 bilan oq piyodalar uchburchagini quradi.',
        'Ходом c3 белые строят пешечный треугольник.',
        'With c3 White builds the pawn triangle.',
      ),
      Tri(
        'Qora d4 ga bosimni oshiradi.',
        'Чёрные усиливают давление на d4.',
        'Black adds pressure on d4.',
      ),
    ],
  ),
  ChessOpening(
    id: 'scandinavian',
    name: Tri(
      'Skandinaviya himoyasi',
      'Скандинавская защита',
      'Scandinavian Defence',
    ),
    summary: Tri(
      'Qora darhol e4 ga zarba beradi.',
      'Чёрные сразу бьют по e4.',
      'Black hits e4 straight away.',
    ),
    side: PieceSide.black,
    moves: <String>[
      'e2e4',
      'd7d5',
      'e4d5',
      'd8d5',
      'b1c3',
      'd5a5',
      'd2d4',
      'g8f6',
    ],
    notes: <Tri>[
      Tri(
        'Oq e4 bilan boshlaydi.',
        'Белые начинают e4.',
        'White starts with e4.',
      ),
      Tri(
        'Skandinaviya: qora darhol e4 ga hujum qiladi.',
        'Скандинавская: чёрные сразу атакуют e4.',
        'The Scandinavian: Black attacks e4 at once.',
      ),
      Tri('Oq piyodani oladi.', 'Белые берут пешку.', 'White takes the pawn.'),
      Tri(
        'Qora farz bilan qaytarib oladi.',
        'Чёрные бьют обратно ферзём.',
        'Black takes back with the queen.',
      ),
      Tri(
        'Oq farzga hujum qilib rivojlanadi.',
        'Белые развиваются с темпом, нападая на ферзя.',
        'White develops by attacking the queen.',
      ),
      Tri(
        'Farz a5 ga chekinadi va e1-a5 diagonalida turadi.',
        'Ферзь отходит на a5, на диагональ e1–a5.',
        'The queen steps to a5, on the e1–a5 diagonal.',
      ),
      Tri(
        'Oq markazni egallaydi.',
        'Белые занимают центр.',
        'White takes the centre.',
      ),
      Tri('Qora rivojlanadi.', 'Чёрные развиваются.', 'Black develops.'),
    ],
  ),
  ChessOpening(
    id: 'kings-indian',
    name: Tri(
      'Qirol hindcha himoyasi',
      'Староиндийская защита',
      'King’s Indian',
    ),
    summary: Tri(
      'Qora markazni beradi, keyin unga hujum qiladi.',
      'Чёрные уступают центр, а потом атакуют его.',
      'Black gives up the centre, then attacks it.',
    ),
    side: PieceSide.black,
    moves: <String>[
      'd2d4',
      'g8f6',
      'c2c4',
      'g7g6',
      'b1c3',
      'f8g7',
      'e2e4',
      'd7d6',
      'g1f3',
      'e8g8',
    ],
    notes: <Tri>[
      Tri(
        'Oq d4 bilan boshlaydi.',
        'Белые начинают d4.',
        'White starts with d4.',
      ),
      Tri(
        'Qora ot bilan e4 ni nazorat qiladi.',
        'Чёрные контролируют e4 конём.',
        'Black covers e4 with the knight.',
      ),
      Tri(
        'Oq markazni kengaytiradi.',
        'Белые расширяют центр.',
        'White grows the centre.',
      ),
      Tri(
        'g6 filni uzun diagonalga tayyorlaydi.',
        'g6 готовит слона на длинную диагональ.',
        'g6 prepares the bishop for the long diagonal.',
      ),
      Tri(
        'Oq rivojlanadi va e4 ni tayyorlaydi.',
        'Белые развиваются и готовят e4.',
        'White develops and prepares e4.',
      ),
      Tri(
        'Fil uzun diagonalda markazga qaraydi.',
        'Слон на длинной диагонали смотрит в центр.',
        'The bishop on the long diagonal eyes the centre.',
      ),
      Tri(
        'Oq katta piyoda markazini quradi.',
        'Белые строят большой пешечный центр.',
        'White builds a big pawn centre.',
      ),
      Tri(
        'd6 keyingi e5 zarbasini tayyorlaydi.',
        'd6 готовит удар e5.',
        'd6 prepares the e5 break.',
      ),
      Tri('Oq rivojlanadi.', 'Белые развиваются.', 'White develops.'),
      Tri(
        'Qora rokirovka qiladi: shoh xavfsiz, endi markazga hujum.',
        'Чёрные рокируют: король в безопасности, дальше удар по центру.',
        'Black castles: the king is safe, next comes the centre attack.',
      ),
    ],
  ),
  ChessOpening(
    id: 'english',
    name: Tri('Ingliz boshlanishi', 'Английское начало', 'English Opening'),
    summary: Tri(
      'Oq markazni chetdan, c4 bilan nazorat qiladi.',
      'Белые контролируют центр с фланга ходом c4.',
      'White controls the centre from the side with c4.',
    ),
    side: PieceSide.white,
    moves: <String>[
      'c2c4',
      'e7e5',
      'b1c3',
      'g8f6',
      'g2g3',
      'd7d5',
      'c4d5',
      'f6d5',
      'f1g2',
    ],
    notes: <Tri>[
      Tri(
        'Ingliz: c4 d5 katagini nazorat qiladi.',
        'Английское: c4 контролирует d5.',
        'The English: c4 covers d5.',
      ),
      Tri(
        'Qora markazni egallaydi.',
        'Чёрные занимают центр.',
        'Black takes the centre.',
      ),
      Tri(
        'Ot d5 ga yana bosim qiladi.',
        'Конь ещё сильнее давит на d5.',
        'The knight adds pressure on d5.',
      ),
      Tri('Qora rivojlanadi.', 'Чёрные развиваются.', 'Black develops.'),
      Tri(
        'g3 filni uzun diagonalga tayyorlaydi.',
        'g3 готовит слона на длинную диагональ.',
        'g3 prepares the bishop for the long diagonal.',
      ),
      Tri(
        'Qora markazga zarba beradi.',
        'Чёрные бьют в центр.',
        'Black strikes in the centre.',
      ),
      Tri('Oq almashadi.', 'Белые меняются.', 'White trades.'),
      Tri(
        'Qora ot bilan qaytarib oladi.',
        'Чёрные бьют обратно конём.',
        'Black takes back with the knight.',
      ),
      Tri(
        'Fil uzun diagonalda d5 dagi otga bosim qiladi.',
        'Слон на длинной диагонали давит на коня d5.',
        'The bishop on the long diagonal presses the knight on d5.',
      ),
    ],
  ),
];
