# セーブ形式

## ファイルの構成

### 規範

- **R1** 1 本の木は、1 ファイルの JSON（RFC 8259 の [§2 JSON Grammar](https://www.rfc-editor.org/rfc/rfc8259.html#section-2)）で持つ。
- **R2** セーブのファイルの拡張子は、`.bonsai.json` とする。
- **R4** セーブに、状態（見た目）を正本として含めてはならない。
- **R19** セーブの文字の符号化は、UTF-8（RFC 8259 の [§8.1 Character Encoding](https://www.rfc-editor.org/rfc/rfc8259.html#section-8.1)）とする。
- **R20** セーブの先頭に、BOM（U+FEFF）を付けてはならない。
- **R21** セーブを読む実装は、セーブの先頭の BOM を無視してよい。

### 補足

この章は、セーブのファイルの構成、トップレベルの項目、イベント、証明書チェーンと失効情報の置き方、版番号を定める。
木、イベント、鎖、トークン、発行元の語の意味は `00-terms.md` にある。
この章の「セーブ」は、R1 のファイルを指す。

JSON の文法は、RFC 8259 の [§2 JSON Grammar](https://www.rfc-editor.org/rfc/rfc8259.html#section-2) が定める。
同 RFC の [§8.1 Character Encoding](https://www.rfc-editor.org/rfc/rfc8259.html#section-8.1) は、閉じた系の外とやり取りする JSON のテキストを UTF-8 で符号化することを求めている。
同節は、ネットワークで送る JSON のテキストの先頭に BOM（U+FEFF）を付けないことを求め、JSON のテキストを読む実装が、BOM を誤りとせずに無視することを認めている。
R19、R20、R21 は、同節の要求を、セーブに当てはめた文である。
拡張子より前のファイル名の付け方は、定めない。
例えば、ユーザーが木に付けた名前を使い、`matsu.bonsai.json` のようにできる。

この章に、識別子が R3 の規範の文は無い。
セーブに秘密鍵を含めないことは、`02-keys.md` の R3 が定める要求であり、この章では、同じ要求を規範の文として繰り返さない。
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
  | `events` | 配列 | 必須 | イベントのオブジェクトの配列（R6）。 |
  | `certificates` | 配列 | 必須 | 証明書チェーンの配列。 |
  | `revocations` | 配列 | 必須 | 失効情報の配列。 |

- **R22** `version` の値は、小数部と指数部を持たない整数の表記でなければならない。
- **R23** セーブを読む実装は、R5 の表にないトップレベルの項目を無視する。
- **R24** セーブを書く実装は、R5 の表にないトップレベルの項目を足してはならない。
- **R25** トークンを持たない鎖のセーブは、`certificates` と `revocations` を、要素の無い配列にする。

### 補足

R5 の項目は、セーブの JSON のテキストが表す 1 つのオブジェクトの、名前と値の組である。
RFC 8259 の [§4 Objects](https://www.rfc-editor.org/rfc/rfc8259.html#section-4) は、オブジェクトを、名前と値の組を 0 個以上並べたものとする。
同 RFC の [§5 Arrays](https://www.rfc-editor.org/rfc/rfc8259.html#section-5) は、配列を、値を 0 個以上並べたものとする。
同 RFC の [§6 Numbers](https://www.rfc-editor.org/rfc/rfc8259.html#section-6) は、数を、整数部に小数部と指数部を続けられるものとする。
`1.0` や `1e0` は、小数部または指数部を持つ表記であり、R22 の表記に当たらない。
R22 の表記でない `version` を持つセーブの、検証での結果は `10-verification.md` の「検証の入力」で扱う。

各項目の値は、`events` を「イベント」、`certificates` と `revocations` を「証明書チェーンと失効情報」、`version` を「版番号」で定める。
R23 により、表にない項目があっても、セーブの読み方は、表の 4 つの項目だけで決まる。
R5 の表に項目を足すときは、`version` を上げる（R35）。
R25 の「トークンを持たない鎖」は、`tst` タグを持つイベントが無い鎖である。
植え付けイベントは `tst` タグを持たず（`04-timestamp.md` の R24）、植え付けの次のイベントは `tst` タグを 2 つ持つ（同章の R12）ので、これらの規範どおりに作った鎖では、トークンを持たない鎖は、植え付けイベントだけの鎖である。
この鎖は、植え付けを保留している木に当たる（`04-timestamp.md` の R29）。
R5 により、R25 のセーブも、`certificates` と `revocations` の項目を省かない。

## イベント

### 規範

- **R6** `events` は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」のイベントのオブジェクト（未署名のイベントは、R27 のオブジェクト）の配列とする。
- **R7** セーブに、鎖の全イベントを含めなければならない。
- **R26** `events` は、そのセーブの木の鎖のイベントだけを持たなければならない。
- **R27** 未署名のイベント（`02-keys.md` の R6）は、`sig` の項目を省いたイベントのオブジェクトで表す。
- **R28** `events` は、鎖の順（植え付けイベントを先頭に、各イベントの後に、それを直前とするイベント）に並べなければならない。

### 補足

イベントのオブジェクトの形は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」が定める。
同節は、イベントを、`id`、`pubkey`、`created_at`、`kind`、`tags`、`content`、`sig` を持つオブジェクトとする。
R27 のオブジェクトは、このうち `sig` を持たず、`id` と `pubkey` を含む残りの項目を持つ。
同節の ID の計算に `sig` は入らない（`03-chain.md` の「木と鎖」の補足）ので、未署名のイベントも、鎖の参照が成り立つ。
`sig` を持たないイベントの、検証での結果は `10-verification.md` の「手順」で扱う。
R7 と R26 の「鎖」は、そのセーブが表す 1 本の木の鎖である。
鎖の構造と、鎖のイベントが持つタグは `03-chain.md` で定める。

トークンは、イベントの `tst` タグの中にある（`04-timestamp.md` の R10）。
このため、トップレベルに、トークンを置く項目は無い。

R28 の「直前とする」は、`03-chain.md` の R8 の `prev` の `e` タグによる参照である。
R26 か R28 を満たさないセーブの、検証での結果は `10-verification.md` の「手順」で扱う。

## 証明書チェーンと失効情報

### 規範

- **R8** 検証に使うセーブは、トークンの検証に必要な証明書チェーンを `certificates` に、トークンを取った当時の失効情報を `revocations` に含まなければならない。
- **R9** 検証に使うセーブの `certificates` は、証明書チェーンの配列とし、証明書チェーンを、トークンの署名に使われた証明書（`ESSCertID` で特定する。RFC 3161 の [§2.4.2 Response Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.2)）ごとに 1 つ持つ。
- **R10** 1 つの証明書チェーンは、トークンの署名に使われた証明書から、ルート証明書が発行した証明書までを、ルートの側へ並べた証明書の配列とし、ルート証明書を含めない。
- **R11** 証明書 1 枚は、X.509 の証明書（RFC 5280 の [§4.1 Basic Certificate Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-4.1)）の DER を Base64 にした文字列で持つ。
- **R12** 失効情報は、CRL（RFC 5280 の [§5 CRL and CRL Extensions Profile](https://www.rfc-editor.org/rfc/rfc5280.html#section-5)）だけを使う。
- **R13** OCSP（RFC 6960 の [§2 Protocol Overview](https://www.rfc-editor.org/rfc/rfc6960.html#section-2)）は使わない。
- **R14** 検証に使うセーブの `revocations` は、鎖のイベントの `tst` タグの各トークンについて、そのトークンの署名に使われた証明書の証明書チェーンの各証明書の発行者ごとに、そのトークンを取った当時の CRL（`08-tsa-trust.md` の R8）を持つ。
- **R15** CRL 1 つは、RFC 5280 の [§5.1 CRL Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-5.1) の `CertificateList` の DER を Base64 にした文字列で持つ。
- **R16** R11 と R15 の Base64 は、RFC 4648 の [§4 Base 64 Encoding](https://www.rfc-editor.org/rfc/rfc4648.html#section-4) の符号化（パディングあり）とする。
- **R29** `certificates` の中での証明書チェーンの並びに、意味を持たせない。
- **R30** `revocations` の中での CRL の並びに、意味を持たせない。
- **R31** 同じ DER の CRL を、`revocations` に重ねて持つべきではない。

### 補足

R8 は、`08-tsa-trust.md` の R2 と R3 を、セーブの `certificates` と `revocations` に当てはめた文である。
そう定めた理由は、`08-tsa-trust.md` の「信頼の置き方」の根拠にある。
証明書チェーンと失効情報を、トークンを取った後にセーブに足せることは、`08-tsa-trust.md` の R7 が定める。
R9 と R14 の「検証に使うセーブ」は、R8 の「検証に使うセーブ」と同じである。
証明書チェーンと失効情報を足す前のセーブは、その分の要素を欠く。
イベントに埋め込むトークンは、発行元の証明書を含まない（`04-timestamp.md` の R5）。
このため、トークンの検証に使う証明書は、`certificates` から得る。

X.509 の証明書の構文は、RFC 5280 の [§4.1 Basic Certificate Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-4.1) が `Certificate` として定める。
CRL の構文は、同 RFC の [§5.1 CRL Fields](https://www.rfc-editor.org/rfc/rfc5280.html#section-5.1) が `CertificateList` として定める。
CRL の内容は、同 RFC の [§5 CRL and CRL Extensions Profile](https://www.rfc-editor.org/rfc/rfc5280.html#section-5) が定める。
§4.1 と §5.1 は、署名の計算で、署名するデータを DER で符号化するものとする。
R11 の文字列は `Certificate` の DER を、R15 の文字列は `CertificateList` の DER を、Base64 にしたものである。
OCSP は、RFC 6960 の [§2 Protocol Overview](https://www.rfc-editor.org/rfc/rfc6960.html#section-2) が述べる、証明書の失効の状態を問い合わせるプロトコルである。

RFC 3161 の [§2.4.2 Response Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.2) は、発行元の証明書の識別子（`ESSCertID`）を、トークンの署名の属性に入れるものとする。
1 つの発行元が複数の証明書でトークンに署名していた場合、R9 により、証明書チェーンは、その証明書ごとに 1 つである。
subject の名前が同じで鍵の違う証明書は、同じ発行元である（`08-tsa-trust.md` の「植え付け時の 2 つの発行元」の補足）が、証明書チェーンは証明書ごとに数える。
このため、同じ中間の認証局の証明書が、複数の証明書チェーンに入ることがある。

R10 のルート証明書は、アプリが信頼するルート証明書であり、信頼の起点である（`08-tsa-trust.md` の「信頼の置き方」の補足）。
RFC 5280 の [§6.1 Basic Path Validation](https://www.rfc-editor.org/rfc/rfc5280.html#section-6.1) は、信頼の起点を自己署名の証明書の形で与える場合、その証明書を、検証する証明書パスに含めないものとする。
ルート証明書が発行した証明書の発行者の CRL は、ルートの認証局の CRL であり、R14 により `revocations` に持つ。

R14 の「トークンを取った当時の CRL」は、CRL の期間がそのトークンの `genTime`（`04-timestamp.md` の R15）を含む CRL である（`08-tsa-trust.md` の R8）。
`genTime` が、ある発行者の CRL の同じ期間に入る複数のトークンは、その CRL を共有する。
`genTime` の離れたトークンがある場合は、同じ発行者の CRL を、期間ごとに持つ。

R29 と R30 により、`certificates` と `revocations` の並びは、対応を表さない。
トークンと証明書チェーンの対応、証明書と CRL の対応を表す項目は無い。
トークンに対応する証明書チェーンは、そのトークンの `ESSCertID` から決まる。
トークンに対応する証明書チェーンの探し方と、`revocations` に重ねて持たれた CRL の、検証での扱いは `10-verification.md` の「手順」で扱う。
証明書チェーンと失効情報を使う検証の手順は `10-verification.md` で定める。
発行元の信頼は `08-tsa-trust.md` で定める。

## 版番号

### 規範

- **R17** この版のセーブ形式の `version` は、`1` とする。
- **R18** 検証する実装が知らない `version` のセーブは、検証しない（「この版は検証できない」として扱い、推測で読まない）。
- **R32** 検証する実装以外の実装（木を育てるアプリなど）は、知らない `version` のセーブを書き換えてはならない。
- **R33** R32 の実装は、知らない `version` のセーブを、「対応していない版」と示してよい。
- **R34** R32 の実装は、知らない `version` のセーブを推測で読んだ内容で、育成を続けてはならない。
- **R35** `version` は、この章の規範（トップレベルの項目の名前、型、意味、必須かどうか、値の形）を変えるときに上げる。
- **R36** イベントの中身（タグ、`op`、成長アルゴリズムのバージョン）の変更では、`version` を上げない。

### 補足

`version` は、R5 のトップレベルの項目である。
セーブ形式の版は、成長アルゴリズムのバージョンとは別の概念である。
成長アルゴリズムのバージョンは、鎖のイベントに記録する（`03-chain.md` の R14）。
検証の結果の表示は `10-verification.md` で定める。
R24 により、R5 の表に項目を足すことも、R35 の「この章の規範を変えるとき」に当たる。
鎖の形の変更をどう表すかは、この章では定めていない。

次のセーブの、検証での結果（形式の誤り）は `10-verification.md` の「検証の入力」で扱う。

- JSON（R1）として読めないセーブ。
- トップレベルがオブジェクトでないセーブ。
- `version` の表記（R22）か型（R5）が合わないセーブ。
- R5 の必須の項目を欠くセーブと、項目の型が R5 の表と違うセーブ。
- 同じ名前の項目を重ねて持つセーブ。

## ファイルの例

### 補足

次は、完全なセーブの例である。
植え付けイベントと、水やりのイベントの 2 つを持つ。
水やりのイベントは、植え付けの次のイベントであり、植え付けの時に 2 つの発行元（例では A と B と呼ぶ）から取ったトークンを、2 つの `tst` タグに持つ（`04-timestamp.md` の R12）。

例の値はダミーである。
`id`、`pubkey`、`sig` は、実際に計算した ID、実在の公開鍵、実際の署名ではない。
`tst` タグの値、`certificates` の文字列、`revocations` の文字列は、説明の文字列を Base64 にしたものであり、トークン、証明書、CRL の DER ではない。
`created_at` も例のための値である。
`algo` タグの値 `1`、`season` タグの値 `2921`、`e` タグの 5 番目の要素も、例のための値である（`03-chain.md` の「イベントの例」の補足）。
`tst` タグの値はトークンの DER ではないので、例には、`03-chain.md` の R29 と R30 が比べるトークンの季節番号が無い。

2 つのイベントは、`tst` タグを除いて、`03-chain.md` の「イベントの例」の植え付けイベントと水やりのイベントと同じである。
植え付けイベントは、成長アルゴリズムのバージョンを `algo` タグに持つ（`03-chain.md` の R21）。
水やりのイベントは、5 つの要素の `e` タグ（`03-chain.md` の R8、R9）と、`season` タグ（`03-chain.md` の R25）を持つ。
`events` は、鎖の順に並べてある（R28）。
`tst` タグは `season` タグの後に並べてあるが、この順はこの章が定めたものではない。

`certificates` は、発行元 A のトークンの署名に使われた証明書と、発行元 B のトークンの署名に使われた証明書の、証明書チェーンを 1 つずつ持つ（R9）。
A のチェーンは、発行元の証明書、中間の認証局の証明書の 2 枚である。
B のチェーンは、発行元の証明書の 1 枚である。
どちらのチェーンも、ルート証明書を含まない（R10）。
`revocations` は、チェーンの 3 枚の証明書について、発行者の CRL を 1 つずつ持つ（R14）。
A の発行元の証明書には A の中間の認証局の CRL が、A の中間の認証局の証明書には A のルートの認証局の CRL が、B の発行元の証明書には B のルートの認証局の CRL が当たる。
例の `revocations` は、`certificates` の証明書の順に並べてあるが、並びは意味を持たない（R29、R30）。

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
        ["op", "plant"],
        ["algo", "1"]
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
        ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "prev", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
        ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
        ["op", "water"],
        ["season", "2921"],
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
      "ZHVtbXkgY2VydCBBLW1pZA=="
    ],
    [
      "ZHVtbXkgY2VydCBCLXRzYQ=="
    ]
  ],
  "revocations": [
    "ZHVtbXkgQ1JMIEEtbWlk",
    "ZHVtbXkgQ1JMIEEtcm9vdA==",
    "ZHVtbXkgQ1JMIEItcm9vdA=="
  ]
}
```
