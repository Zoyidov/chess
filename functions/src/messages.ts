/**
 * Notification texts and the decision of who gets which notification.
 * Pure functions, so they can be tested without Firebase.
 */

export type Locale = "uz" | "ru" | "en";

/** Matches PushType in lib/core/notifications/push_notifications.dart. */
export type PushType =
  | "invite"
  | "turn"
  | "gameOver"
  | "friendRequest"
  | "friendAccepted";

export interface Push {
  /** Who gets it. */
  uid: string;
  type: PushType;
  gameId?: string;
  /** Builds the title and body in the device's language. */
  text: (locale: Locale) => { title: string; body: string };
  /**
   * False for pushes that only matter for a moment (a move was played);
   * the rest are also kept in the player's in-app notification list.
   */
  feed?: boolean;
  /** For the in-app list: what tapping it opens, when not [type]. */
  feedKind?: "follow";
  /** For the in-app list: the player who caused it. */
  from?: string;
}

export const LOCALES: Locale[] = ["uz", "ru", "en"];

/** users/{uid}/notifications/{id}: one push, kept for the in-app list. */
export function feedEntry(p: Push): Record<string, unknown> | null {
  if (p.feed === false) return null;
  const text: Record<string, { title: string; body: string }> = {};
  for (const l of LOCALES) text[l] = p.text(l);
  const out: Record<string, unknown> = {
    type: p.feedKind ?? p.type,
    text,
    read: false,
  };
  if (p.gameId) out.gameId = p.gameId;
  if (p.from) out.from = p.from;
  return out;
}

/** The fields of games/{id} the notifications need. */
export interface GameDoc {
  white: string;
  black: string;
  whiteName?: string;
  blackName?: string;
  status: string;
  createdBy?: string;
  invitee?: string | null;
  tcKey?: string;
  moves?: string[];
  drawOffer?: string | null;
  winner?: string | null;
  reason?: string | null;
  rated?: boolean;
}

export function asLocale(v: unknown): Locale {
  return v === "ru" || v === "en" ? v : "uz";
}

function pick(l: Locale, t: Record<Locale, string>): string {
  return t[l];
}

function nameOf(g: GameDoc, uid: string): string {
  return (uid === g.white ? g.whiteName : g.blackName) || "?";
}

function opponentOf(g: GameDoc, uid: string): string {
  return uid === g.white ? g.black : g.white;
}

function reasonText(l: Locale, reason: string | null | undefined): string {
  switch (reason) {
    case "checkmate":
      return pick(l, { uz: "mat", ru: "мат", en: "checkmate" });
    case "stalemate":
      return pick(l, { uz: "pat", ru: "пат", en: "stalemate" });
    case "fiftyMove":
      return pick(l, {
        uz: "50 yurish qoidasi",
        ru: "правило 50 ходов",
        en: "fifty-move rule",
      });
    case "threefold":
      return pick(l, {
        uz: "uch marta takror",
        ru: "троекратное повторение",
        en: "threefold repetition",
      });
    case "insufficient":
      return pick(l, {
        uz: "mat qilish uchun dona yetmaydi",
        ru: "недостаточно материала",
        en: "insufficient material",
      });
    case "timeout":
      return pick(l, { uz: "vaqt tugadi", ru: "время вышло", en: "on time" });
    case "resignation":
      return pick(l, {
        uz: "taslim bo'ldi",
        ru: "сдача",
        en: "resignation",
      });
    case "agreement":
      return pick(l, {
        uz: "kelishuv bilan",
        ru: "по соглашению",
        en: "by agreement",
      });
    default:
      return "";
  }
}

/** Notifications for a newly created game. */
export function pushesForNewGame(id: string, g: GameDoc): Push[] {
  if (g.status !== "pending" || !g.invitee || !g.createdBy) return [];
  const from = nameOf(g, g.createdBy);
  const tc = g.tcKey ?? "";
  return [
    {
      uid: g.invitee,
      type: "invite",
      gameId: id,
      from: g.createdBy,
      text: (l) => ({
        title: pick(l, {
          uz: "Yangi chaqiruv",
          ru: "Новый вызов",
          en: "New challenge",
        }),
        body: pick(l, {
          uz: `${from} sizni ${tc} o'yiniga chaqirdi`,
          ru: `${from} вызывает вас на партию ${tc}`,
          en: `${from} challenged you to a ${tc} game`,
        }),
      }),
    },
  ];
}

/** Notifications for a change to games/{id}. */
export function pushesForGameUpdate(
  id: string,
  before: GameDoc,
  after: GameDoc,
): Push[] {
  const out: Push[] = [];

  // A challenge was answered.
  if (before.status === "pending" && after.createdBy && after.invitee) {
    const who = nameOf(after, after.invitee);
    if (after.status === "active") {
      out.push({
        uid: after.createdBy,
        type: "turn",
        gameId: id,
        text: (l) => ({
          title: pick(l, {
            uz: "Chaqiruv qabul qilindi",
            ru: "Вызов принят",
            en: "Challenge accepted",
          }),
          body: pick(l, {
            uz: `${who} bilan o'yin boshlandi`,
            ru: `Партия с ${who} началась`,
            en: `Your game with ${who} has started`,
          }),
        }),
      });
    } else if (after.status === "declined") {
      out.push({
        uid: after.createdBy,
        type: "gameOver",
        gameId: id,
        text: (l) => ({
          title: pick(l, {
            uz: "Chaqiruv rad etildi",
            ru: "Вызов отклонён",
            en: "Challenge declined",
          }),
          body: pick(l, {
            uz: `${who} hozir o'ynay olmaydi`,
            ru: `${who} сейчас не может играть`,
            en: `${who} can't play right now`,
          }),
        }),
      });
    }
    return out;
  }

  if (before.status !== "active") return out;

  // The game ended: tell both players how it went for them.
  if (after.status === "finished") {
    for (const uid of [after.white, after.black]) {
      const opp = nameOf(after, opponentOf(after, uid));
      const outcome =
        after.winner == null ? "draw" : after.winner === uid ? "win" : "loss";
      out.push({
        uid,
        type: "gameOver",
        gameId: id,
        text: (l) => {
          const why = reasonText(l, after.reason);
          const title =
            outcome === "win"
              ? pick(l, { uz: "Siz yutdingiz!", ru: "Вы выиграли!", en: "You won!" })
              : outcome === "loss"
                ? pick(l, { uz: "Siz yutqazdingiz", ru: "Вы проиграли", en: "You lost" })
                : pick(l, { uz: "Durang", ru: "Ничья", en: "Draw" });
          const body = pick(l, {
            uz: `${opp} bilan o'yin tugadi`,
            ru: `Партия с ${opp} окончена`,
            en: `Your game with ${opp} is over`,
          });
          return { title, body: why ? `${body} (${why})` : body };
        },
      });
    }
    return out;
  }

  if (after.status === "aborted") {
    // Only the player who didn't cancel needs to hear about it; the
    // other one did it on purpose. We can't tell who did, so tell nobody.
    return out;
  }

  if (after.status !== "active") return out;

  // A new move: the other side is to move now.
  const beforeMoves = before.moves ?? [];
  const afterMoves = after.moves ?? [];
  if (afterMoves.length > beforeMoves.length) {
    const toMove = afterMoves.length % 2 === 0 ? after.white : after.black;
    const mover = nameOf(after, opponentOf(after, toMove));
    const last = afterMoves[afterMoves.length - 1];
    out.push({
      uid: toMove,
      type: "turn",
      gameId: id,
      feed: false,
      text: (l) => ({
        title: pick(l, {
          uz: "Sizning yurishingiz",
          ru: "Ваш ход",
          en: "Your move",
        }),
        body: pick(l, {
          uz: `${mover} yurdi: ${last}`,
          ru: `${mover} сходил: ${last}`,
          en: `${mover} played ${last}`,
        }),
      }),
    });
    return out;
  }

  // A draw offer.
  if (after.drawOffer && after.drawOffer !== before.drawOffer) {
    const from = nameOf(after, after.drawOffer);
    out.push({
      uid: opponentOf(after, after.drawOffer),
      type: "turn",
      gameId: id,
      text: (l) => ({
        title: pick(l, {
          uz: "Durang taklifi",
          ru: "Предложение ничьей",
          en: "Draw offer",
        }),
        body: pick(l, {
          uz: `${from} durang taklif qilmoqda`,
          ru: `${from} предлагает ничью`,
          en: `${from} offers a draw`,
        }),
      }),
    });
  }
  return out;
}

export interface FriendRequestDoc {
  from: string;
  to: string;
  fromName?: string;
  toName?: string;
}

export function pushForFriendRequest(r: FriendRequestDoc): Push {
  const from = r.fromName || "?";
  return {
    uid: r.to,
    type: "friendRequest",
    from: r.from,
    text: (l) => ({
      title: pick(l, {
        uz: "Do'stlik so'rovi",
        ru: "Заявка в друзья",
        en: "Friend request",
      }),
      body: pick(l, {
        uz: `${from} sizni do'stlarga qo'shmoqchi`,
        ru: `${from} хочет добавить вас в друзья`,
        en: `${from} wants to be your friend`,
      }),
    }),
  };
}

export function pushForFriendAccepted(r: FriendRequestDoc): Push {
  const who = r.toName || "?";
  return {
    uid: r.from,
    type: "friendAccepted",
    text: (l) => ({
      title: pick(l, {
        uz: "Yangi do'st",
        ru: "Новый друг",
        en: "New friend",
      }),
      body: pick(l, {
        uz: `${who} so'rovingizni qabul qildi`,
        ru: `${who} принял(а) вашу заявку`,
        en: `${who} accepted your friend request`,
      }),
    }),
  };
}

/** Someone started following `to`. Opens the friends screen, where they can follow back. */
export function pushForFollow(to: string, followerName: string, followerUid?: string): Push {
  const who = followerName || "?";
  return {
    uid: to,
    type: "friendRequest",
    feedKind: "follow",
    ...(followerUid ? { from: followerUid } : {}),
    text: (l) => ({
      title: pick(l, {
        uz: "Yangi kuzatuvchi",
        ru: "Новый подписчик",
        en: "New follower",
      }),
      body: pick(l, {
        uz: `${who} sizni kuzata boshladi. Endi u bilan o'ynay olasiz`,
        ru: `${who} подписался(ась) на вас. Теперь можно сыграть`,
        en: `${who} started following you. You can play each other now`,
      }),
    }),
  };
}

/**
 * An account is signed in on one device at a time: users/{uid}/private/session
 * names it. Pushes go to that device's tokens only. Tokens saved by an older
 * app version carry no device id; they are used only when no token matches,
 * so an account that has not signed in with the new version keeps its pushes.
 * Returns the indexes of [devices] to send to.
 */
export function devicesToNotify(
  devices: { device?: unknown }[],
  sessionDevice: unknown,
): number[] {
  const all = devices.map((_, i) => i);
  if (typeof sessionDevice !== "string" || sessionDevice === "") return all;
  const mine = all.filter((i) => devices[i].device === sessionDevice);
  if (mine.length > 0) return mine;
  return all.filter((i) => typeof devices[i].device !== "string");
}
