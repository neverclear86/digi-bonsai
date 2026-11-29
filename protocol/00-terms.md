# 用語集

仕様書で使う語を、仕様書で使う意味で定義する。
用語集は語の意味を述べるものであり、規範の文を含まない。
「詳細を定める章」は [README.md](README.md) の目次のファイル名で示す。
番号、名前、値、計算の手順は、用語集では定めず、それぞれの章で定める。

| 語 | 定義 | 詳細を定める章 |
| --- | --- | --- |
| 木 | 同じ公開鍵で署名したイベントの鎖で表される盆栽 1 本。木の ID は植え付けイベントの ID である。 | `03-chain.md` |
| イベント | NIP-01 の形式の Nostr イベント（出典 1）。 | `03-chain.md` |
| 鎖 | 各イベントが直前のイベントの ID を参照して連なったイベントの列。 | `03-chain.md` |
| 植え付け | 木を作る最初のイベント。直後に時刻の証明を取る。 | `03-chain.md`、`04-timestamp.md` |
| 世話 | 植え付けの後に行う操作（水やり、剪定など）。成長アルゴリズムの切り替えと、枯れた木の鎖を閉じる操作は、世話に数えない。 | `03-chain.md` |
| 季節 | 全員共通の暦で区切られた期間。トークンの時刻から決まる。長さと区切りは `05-calendar.md` で定める。 | `05-calendar.md` |
| 樹齢 | 植え付け時のトークンの時刻を起点とする、実時間での経過。単位は巡であり、1 巡は 28 日（4 季節）の周期である。数え方は `10-verification.md` で定める。 | `04-timestamp.md`、`10-verification.md` |
| トークン | RFC 3161 のタイムスタンプトークン（出典 2）。 | `04-timestamp.md` |
| 発行元 | RFC 3161 のタイムスタンプ発行元（TSA）（出典 3）。 | `08-tsa-trust.md` |
| 証明付きの季節 | その季節に対応するトークンが鎖にある季節。 | `04-timestamp.md` |
| 証明なしの季節 | その季節に対応するトークンが鎖にない季節。通信できない間に育成を続けた季節がこれに当たる。 | `04-timestamp.md`、`07-growth.md` |
| 成長アルゴリズム | 種、イベント、乱数から木の状態（見た目）を計算する手順。バージョンを持つ。 | `07-growth.md` |
| 種 | 木ごとの乱数の元。ユーザーに選ばせない。 | `06-randomness.md` |
| 鍵 | ユーザーごとに 1 つの Nostr 鍵（出典 1）。 | `02-keys.md` |
| 検証 | 署名、鎖、トークン、季節の判定、枯れを確かめ、樹齢を求める一連の手順。 | `10-verification.md` |

## 出典

1. NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」。ユーザーの鍵の組と、イベントの形式を定める。
2. RFC 3161 の [§2.4.2 Response Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.2)。`TimeStampToken` を定める。
3. RFC 3161 の [§2 The TSA](https://www.rfc-editor.org/rfc/rfc3161.html#section-2)。TSA の役割を定める。
