# 鍵と署名

## 鍵

### 規範

- **R1** 鍵は、ユーザーごとに 1 つでなければならない。
- **R2** 秘密鍵は、セーブと別に管理しなければならない。
- **R3** セーブに秘密鍵を含めてはならない。
- **R4** 実装は、既定では、初回の起動時に鍵を自動生成するべきである。

### 補足

この章は、木を育てる鍵と、イベントへの署名の扱いを定める。
この章の「実装」は、木を育てるアプリを指す。
鍵は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」が述べる、ユーザーの鍵の組である。
ユーザーが既存の鍵を使う場合の扱いは、「署名の方法」にある。
鍵同士の紐付けは、プロトコルに入れない。
その規範の文は、`01-overview.md` の R9 である。
鍵の保管方法（OS のキーストアなど）は、この章の範囲外である。
セーブの形式は `09-save-format.md`（セーブ形式）で定める。

## 署名の方法

### 規範

- **R5** ユーザーが既存の鍵を使う場合、実装は、その秘密鍵を受け取ってはならない。

### 補足

既存の鍵は、ユーザーが実装の外ですでに持っている鍵を指す。
R5 により、既存の鍵での署名は、実装の外で行う（外部署名）。
次の表に、アプリ内署名と、外部署名の方式の例を示す。
外部署名の方式は、表の 2 つに限らない。

| 方法 | 使う鍵 | 署名の依頼先 | 署名の手段 |
| --- | --- | --- | --- |
| アプリ内署名 | 実装が生成した鍵（R4） | 実装自身 | 実装が署名する。 |
| NIP-07 | 既存の鍵 | ブラウザーまたは拡張機能が提供する `window.nostr`（出典 1） | `window.nostr.signEvent`（出典 1） |
| NIP-46 | 既存の鍵 | remote-signer（bunker とも呼ばれる）（出典 2） | `sign_event`（出典 3） |

署名の形式は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」が定める `sig` である。

出典は次のとおりである。

1. NIP-07 の「[`window.nostr` capability for web browsers](https://github.com/nostr-protocol/nips/blob/master/07.md#windownostr-capability-for-web-browsers)」。`window.nostr` は、Web ブラウザーまたは拡張機能が提供する。`window.nostr.signEvent` は、イベントを受け取り、`id`、`pubkey`、`sig` を足して返す。
2. NIP-46 の「[Terminology](https://github.com/nostr-protocol/nips/blob/master/46.md#terminology)」。remote-signer は、クライアントの要求に答えるデーモンまたはサーバーであり、bunker とも呼ばれる。
3. NIP-46 の「[Methods/Commands](https://github.com/nostr-protocol/nips/blob/master/46.md#methodscommands)」。`sign_event` の結果は、署名済みイベントを JSON に直列化した文字列である。

## 未署名で進める場合

### 規範

- **R6** 実装は、未署名のまま鎖を進めてよい。
- **R7** 実装は、未署名のイベントに、後でまとめて署名してよい。
- **R8** 検証は、全イベントに署名があることを確認しなければならない。

### 根拠

R6、R7: イベントの ID の計算は署名を含まず、署名を付けても ID は変わらないためである。

### 補足

NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」は、イベントの `id` を、`[0, pubkey, created_at, kind, tags, content]` を直列化した文字列の SHA-256 と定めている。
この直列化は `sig` を含まない。
ID の計算は `pubkey` を使うので、未署名のイベントを作るにも公開鍵が要る。
未署名のイベントは、`sig` の項目を省いたイベントのオブジェクトで表す。
このオブジェクトは、`id` と `pubkey` を持つ。
この表し方は、`09-save-format.md` の R27 が定める。
鎖は、イベントが直前のイベントを ID で参照して連なる（`00-terms.md` の「鎖」）。
このため、未署名の期間も、鎖の参照は署名のある場合と同じに成り立つ。
鎖の構造は `03-chain.md`（イベントの鎖）で定める。
時刻の証明は、イベントの ID を対象に取る。
このため、未署名の期間に取ったトークンは、後から署名を付けても、同じイベントの証明のままである。
トークンを取るタイミングと対象は `04-timestamp.md`（時刻の証明と時刻のルール）で定める。
R8 の確認では、署名を付ければ検証できる状態と、署名が壊れている状態が区別される。
前者は `sig` の項目が無いイベントのある状態であり、後者は `sig` があって正しくないイベントのある状態である。
この区別に当たる「署名なし」と「署名の不正」の分類は、`10-verification.md` の「手順」で定める。
R8 の確認の手順と、結果の表示は、`10-verification.md`（検証の手順と結果の表示）で定める。

## バックアップ

### 規範

- **R9** 実装は、初回の起動時に、鍵のバックアップをユーザーに促すべきである。

### 補足

鍵を紛失した木は、続きを育てられなくなる。
プロトコルは、これを受け入れる（`01-overview.md` の「保証の範囲」）。
バックアップの画面は、この章の範囲外である。

## リレー公開

### 規範

- **R10** 実装は、イベントをリレーに公開してよい。

### 根拠

R10: リレーに公開しなくても、プロトコルは成立するためである。

### 補足

リレーへのイベントの送り方は、NIP-01 の「[From client to relay: sending events and creating subscriptions](https://github.com/nostr-protocol/nips/blob/master/01.md#from-client-to-relay-sending-events-and-creating-subscriptions)」が定める。
