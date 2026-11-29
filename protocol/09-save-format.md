# セーブ形式

## ファイルの構成

### 規範

- **R1** 1 本の木は、1 ファイルの JSON（RFC 8259 の [§2 JSON Grammar](https://www.rfc-editor.org/rfc/rfc8259.html#section-2)）で持つ。
- **R2** セーブのファイルの拡張子は、`.bonsai.json` とする。
- **R3** セーブに秘密鍵を含めてはならない。
- **R4** セーブに、状態（見た目）を正本として含めてはならない。

### 補足

この章は、セーブのファイルの構成、トップレベルの項目、イベント、証明書チェーンと失効情報の置き方、版番号を定める。
木、イベント、鎖、トークン、発行元の語の意味は `00-terms.md` にある。
この章の「セーブ」は、R1 のファイルを指す。

JSON の文法は、RFC 8259 の [§2 JSON Grammar](https://www.rfc-editor.org/rfc/rfc8259.html#section-2) が定める。
同 RFC の [§8.1 Character Encoding](https://www.rfc-editor.org/rfc/rfc8259.html#section-8.1) は、閉じた系の外とやり取りする JSON のテキストを UTF-8 で符号化することを求めている。
セーブの文字の符号化は、この章では定めていない。
拡張子より前のファイル名の付け方も、この章では定めていない。

R3 は、`02-keys.md` の R3 と同じ要求である。
秘密鍵の管理は `02-keys.md` で定める。
R4 は、`07-growth.md` の R1 を、セーブに当てはめた文である。
状態（見た目）は、種、イベント、乱数から再計算する（`07-growth.md` の R2）。
育成と保存はローカルで完結し、自前のサーバーを持たない（`01-overview.md` の R1）。

## トップレベルの項目

### 規範

- **R5** セーブのトップレベルの項目は、次の表の 4 つとし、すべて必須とする。

  | 名前 | 型 | 必須かどうか | 内容 |
  | --- | --- | --- | --- |
  | `version` | 整数 | 必須 | セーブ形式の版番号。 |
  | `events` | 配列 | 必須 | NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」のイベントのオブジェクトの配列。 |
  | `certificates` | 配列 | 必須 | 証明書チェーンの配列。 |
  | `revocations` | 配列 | 必須 | 失効情報の配列。 |

### 補足

R5 の項目は、セーブの JSON のテキストが表す 1 つのオブジェクトの、名前と値の組である。
RFC 8259 の [§4 Objects](https://www.rfc-editor.org/rfc/rfc8259.html#section-4) は、オブジェクトを、名前と値の組を 0 個以上並べたものとする。
同 RFC の [§5 Arrays](https://www.rfc-editor.org/rfc/rfc8259.html#section-5) は、配列を、値を 0 個以上並べたものとする。
同 RFC の [§6 Numbers](https://www.rfc-editor.org/rfc/rfc8259.html#section-6) は、数を、整数部に小数部と指数部を続けられるものとする。
`version` の値を、小数部または指数部を持つ表記（`1.0` など）で書いたセーブの扱いは、この章では定めていない。

各項目の値は、`events` を「イベント」、`certificates` と `revocations` を「証明書チェーンと失効情報」、`version` を「版番号」で定める。
表にない項目を持つセーブの扱いは、この章では定めていない。
トークンを持たない鎖のセーブで、`certificates` と `revocations` を要素の無い配列にするかどうかは、この章では定めていない。

## イベント

### 規範

- **R6** `events` は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」のイベントのオブジェクトの配列とする。
- **R7** セーブに、鎖の全イベントを含めなければならない。

### 補足

イベントのオブジェクトの形は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」が定める。
同節は、イベントを、`id`、`pubkey`、`created_at`、`kind`、`tags`、`content`、`sig` を持つオブジェクトとする。
R7 の「鎖」は、そのセーブが表す 1 本の木の鎖である。
鎖の構造と、鎖のイベントが持つタグは `03-chain.md` で定める。

トークンは、イベントの `tst` タグの中にある（`04-timestamp.md` の R10）。
このため、トップレベルに、トークンを置く項目は無い。

`events` の中でのイベントの並び順は、この章では定めていない。
未署名のイベント（`02-keys.md` の R6）をセーブに置く場合の表し方は、この章では定めていない。
鎖のイベントでないものを `events` に持つセーブの扱いは、この章では定めていない。

## 証明書チェーンと失効情報

### 規範

- **R8** セーブに、トークンの検証に必要な証明書チェーンと失効情報を含めなければならない。
- **R9** `certificates` は、証明書チェーンの配列とし、証明書チェーンを発行元ごとに 1 つ持つ。
- **R10** 1 つの証明書チェーンは、発行元の証明書からルートの側へ並べた証明書の配列とする。
- **R11** 証明書 1 枚は、X.509 の証明書（RFC 5280 の [§4.1 Basic Certificate Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-4.1)）の DER を Base64 にした文字列で持つ。
- **R12** 失効情報は、CRL（RFC 5280 の [§5 CRL and CRL Extensions Profile](https://www.rfc-editor.org/rfc/rfc5280.html#section-5)）だけを使う。
- **R13** OCSP（RFC 6960 の [§2 Protocol Overview](https://www.rfc-editor.org/rfc/rfc6960.html#section-2)）は使わない。
- **R14** `revocations` は、証明書チェーンのうちルート証明書を除く各証明書について、その発行者の CRL（RFC 5280 の [§5 CRL and CRL Extensions Profile](https://www.rfc-editor.org/rfc/rfc5280.html#section-5)）を持つ。
- **R15** CRL 1 つは、RFC 5280 の [§5.1 CRL Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-5.1) の `CertificateList` の DER を Base64 にした文字列で持つ。
- **R16** R11 と R15 の Base64 は、RFC 4648 の [§4 Base 64 Encoding](https://www.rfc-editor.org/rfc/rfc4648.html#section-4) の符号化（パディングあり）とする。

### 補足

R8 は、`08-tsa-trust.md` の R2 と R3 を合わせた要求である。
R8 の失効情報は、トークンを取った当時の失効情報である（`08-tsa-trust.md` の R3）。
そう定めた理由は、`08-tsa-trust.md` の「信頼の置き方」の根拠にある。
イベントに埋め込むトークンは、発行元の証明書を含まない（`04-timestamp.md` の R5）。
このため、トークンの検証に使う証明書は、`certificates` から得る。

X.509 の証明書の構文は、RFC 5280 の [§4.1 Basic Certificate Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-4.1) が `Certificate` として定める。
CRL の構文は、同 RFC の [§5.1 CRL Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-5.1) が `CertificateList` として定める。
CRL の内容は、同 RFC の [§5 CRL and CRL Extensions Profile](https://www.rfc-editor.org/rfc/rfc5280.html#section-5) が定める。
§4.1 と §5.1 は、署名の計算で、署名するデータを DER で符号化するものとする。
R11 の文字列は `Certificate` の DER を、R15 の文字列は `CertificateList` の DER を、Base64 にしたものである。
OCSP は、RFC 6960 の [§2 Protocol Overview](https://www.rfc-editor.org/rfc/rfc6960.html#section-2) が述べる、証明書の失効の状態を問い合わせるプロトコルである。

次の点は、この章では定めていない。

- ルート証明書を証明書チェーンに含めるかどうか。
- 1 つの発行元が複数の証明書でトークンに署名していた場合の、R9 の「発行元ごとに 1 つ」の数え方。
- `certificates` の中での証明書チェーンの並び順。
- `revocations` の中での CRL の並び順と、同じ CRL が複数の証明書に当たる場合に重ねて持つかどうか。
- どの CRL が「トークンを取った当時」のものに当たるかの判定と、時刻の離れた複数のトークンがある場合に持つ CRL の範囲。

トークンと証明書チェーンの対応、証明書と CRL の対応を表す項目は無い。
証明書チェーンと失効情報を使う検証の手順は `10-verification.md` で定める。
発行元の信頼は `08-tsa-trust.md` で定める。

## 版番号

### 規範

- **R17** この版のセーブ形式の `version` は、`1` とする。
- **R18** 検証する実装が知らない `version` のセーブは、検証しない（「この版は検証できない」として扱い、推測で読まない）。

### 補足

`version` は、R5 のトップレベルの項目である。
セーブ形式の版は、成長アルゴリズムのバージョンとは別の概念である。
成長アルゴリズムのバージョンは、鎖のイベントに記録する（`03-chain.md` の R14）。
検証の結果の表示は `10-verification.md` で定める。
検証する実装以外（木を育てるアプリなど）が、知らない `version` のセーブを読む場合の扱いは、この章では定めていない。
`version` の値を上げる条件も、この章では定めていない。

## ファイルの例

### 補足

次は、完全なセーブの例である。
植え付けイベントと、水やりのイベントの 2 つを持つ。
水やりのイベントは、植え付けの時に 2 つの発行元（例では A と B と呼ぶ）から取ったトークンを、2 つの `tst` タグに持つ（`04-timestamp.md` の R12）。

例の値はダミーである。
`id`、`pubkey`、`sig` は、実際に計算した ID、実在の公開鍵、実際の署名ではない。
`tst` タグの値、`certificates` の文字列、`revocations` の文字列は、説明の文字列を Base64 にしたものであり、トークン、証明書、CRL の DER ではない。
`created_at` も例のための値である。

2 つのイベントは、`tst` タグを除いて、`03-chain.md` の「イベントの例」の植え付けイベントと水やりのイベントと同じである。
例は、`03-chain.md` の R14 のバージョンを持たない。
バージョンを書く場所と値の形を、`03-chain.md` が定めていないためである。
`events` は鎖の順に、`tst` タグは `op` タグの後に並べてあるが、これらの順はこの章が定めたものではない。

`certificates` は、発行元 A と発行元 B の証明書チェーンを 1 つずつ持つ。
A のチェーンは、発行元の証明書、中間の認証局の証明書、ルート証明書の 3 枚である。
B のチェーンは、発行元の証明書、ルート証明書の 2 枚である。
例は、ルート証明書をチェーンに含めているが、含めるかどうかはこの章が定めたものではない。
`revocations` は、ルート証明書を除く 3 枚の証明書について、発行者の CRL を 1 つずつ、`certificates` の証明書の順に持つ。
この順も、この章が定めたものではない。

```json
{
  "version": 1,
  "events": [
    {
      "id": "1111111111111111111111111111111111111111111111111111111111111111",
      "pubkey": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
      "created_at": 1767225600,
      "kind": 8800,
      "tags": [
        ["op", "plant"]
      ],
      "content": "",
      "sig": "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
    },
    {
      "id": "2222222222222222222222222222222222222222222222222222222222222222",
      "pubkey": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
      "created_at": 1767312000,
      "kind": 8800,
      "tags": [
        ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "prev"],
        ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root"],
        ["op", "water"],
        ["tst", "ZHVtbXkgdG9rZW4gQQ=="],
        ["tst", "ZHVtbXkgdG9rZW4gQg=="]
      ],
      "content": "",
      "sig": "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
    }
  ],
  "certificates": [
    [
      "ZHVtbXkgY2VydCBBLXRzYQ==",
      "ZHVtbXkgY2VydCBBLW1pZA==",
      "ZHVtbXkgY2VydCBBLXJvb3Q="
    ],
    [
      "ZHVtbXkgY2VydCBCLXRzYQ==",
      "ZHVtbXkgY2VydCBCLXJvb3Q="
    ]
  ],
  "revocations": [
    "ZHVtbXkgQ1JMIEEtbWlk",
    "ZHVtbXkgQ1JMIEEtcm9vdA==",
    "ZHVtbXkgQ1JMIEItcm9vdA=="
  ]
}
```
