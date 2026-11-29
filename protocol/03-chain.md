# イベントの鎖

## 木と鎖

### 規範

- **R1** 1 本の木は、NIP-01 の形式（「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」）のイベントの鎖で表す。
- **R2** 鎖の全イベントは、同じ公開鍵（`pubkey`）でなければならない。
- **R3** 木の ID は、植え付けイベントの ID でなければならない。

### 補足

- この章は、1 本の木を表すイベントの鎖の構造（イベントの kind、鎖の参照、操作の種類の表し方、成長アルゴリズムのバージョンの表し方、季節のタグ）を定める。
- 木、鎖、植え付けの語の意味は [`00-terms.md`](00-terms.md) にある。
- イベントの形式は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」が定める。
- 同節は、配列 `[0, pubkey, created_at, kind, tags, content]` を UTF-8 の JSON に直列化したものの SHA-256 を、イベントの ID とする。
- この配列に `sig` は入らない。このため、署名のないイベントがあっても、鎖の ID の参照は成立する。
- 署名と、未署名のイベントの扱いは `02-keys.md` で定める。
- 分岐の隠し持ち（同じ木を並行して育て、良い方だけ見せること）は、守れないものとして受け入れる（`01-overview.md` の「保証の範囲」）。
- 鎖の分岐の検出は、この章では定めない。

## イベントの kind

### 規範

- **R4** 鎖の全イベントの `kind` は、`8800` でなければならない。

### 根拠

R4: kind は 1 つだけ使う。
鎖をリレーに公開したときに、リレーが全件を保存することを期待できる範囲から選んだ。

### 補足

- NIP-01 の「[Kinds](https://github.com/nostr-protocol/nips/blob/master/01.md#kinds)」は、`1000 <= n < 10000` などの kind を regular とし、regular のイベントはリレーがすべて保存することを期待されるとする。
- nostr-protocol/nips の README の「[Event Kinds](https://github.com/nostr-protocol/nips/blob/bec0fc89e75645e77a06d145598246efca844457/README.md#event-kinds)」（コミット `bec0fc89e75645e77a06d145598246efca844457`）の一覧に、`8800` は載っていない。

## 鎖の参照

### 規範

- **R5** 植え付けイベントは、直前のイベントを参照してはならない。
- **R6** 植え付けイベント以外の各イベントは、直前のイベントの ID を 1 つだけ参照しなければならない。
- **R7** 同じイベントを直前として参照するイベントが 2 つ以上あってはならない（一本鎖）。
- **R8** 植え付けイベント以外の各イベントは、直前のイベントの ID を指し、4 番目の要素（marker）が `prev` である、次の形の `e` タグを 1 つだけ持たなければならない。

  ```json
  ["e", "<直前のイベントの ID>", "<リレーの URL または空文字列>", "prev", "<公開鍵>"]
  ```

- **R9** 植え付けイベント以外の各イベントは、木の ID を指し、marker が `root` である、次の形の `e` タグを 1 つだけ持たなければならない。

  ```json
  ["e", "<木の ID>", "<リレーの URL または空文字列>", "root", "<公開鍵>"]
  ```

- **R10** 直前のイベントの ID と木の ID が同じである場合も、R8 のタグと R9 のタグの両方を持たなければならない。
- **R15** 鎖のイベントは、R8、R9 のもの以外の `e` タグを持ってはならない。

### 根拠

R8、R9: `e` は、リレーでの索引が期待される英字 1 文字のタグ名である。
リレーを使う場合に、参照先の ID から鎖のイベントの候補を探せるようにするためである。

### 補足

- NIP-01 の「[Tags](https://github.com/nostr-protocol/nips/blob/master/01.md#tags)」は、英字 1 文字のタグ名のタグがリレーで索引されることを期待し、索引されるのは各タグの最初の値だけであるとする。
- `{"#e": ["<木の ID>"]}` の絞り込みは、その ID を `e` タグの最初の値に持つイベントに一致する。同じ ID を `e` タグで参照する、鎖の外のイベントも一致する。
- marker は索引されないので、`prev` と `root` の区別は、イベントを受け取った側で行う。
- R8 と R9 のタグの形は、NIP-10 の「[Marked "e" tags (PREFERRED)](https://github.com/nostr-protocol/nips/blob/bec0fc89e75645e77a06d145598246efca844457/10.md#marked-e-tags-preferred)」（コミット `bec0fc89e75645e77a06d145598246efca844457`）の `["e", <event-id>, <relay-url>, <marker>, <pubkey>]` に合わせてある。4 番目の要素が marker、5 番目の要素が公開鍵である。
- 同節が定める marker は `reply` と `root` であり、`prev` は NIP-10 にない、このプロトコルの独自の marker である。
- 同節は kind 1 の返信を対象としており、kind `8800` での使用は NIP-10 の範囲外である。
- 同節は、根への直接の返信が `root` の marker のタグを 1 つだけ持つとする。R10 が同じ ID に `prev` と `root` の両方を付けるのは、この点で同節と異なる。
- 3 番目の要素は、NIP-10 の同節では推奨するリレーの URL の位置であり、同節は空文字列のままにすることを認めている。R8 と R9 のタグの 3 番目の要素は、リレーの URL か空文字列である。
- 5 番目の要素は、NIP-10 の同節では参照先のイベントの著者の公開鍵の位置であり、同節はこの要素を任意とする。R8 と R9 のタグは、5 番目の要素を持つ。
- R2 により、参照先のイベントの `pubkey` は、タグを持つイベントの `pubkey` と同じである。5 番目の要素が参照先のイベントの `pubkey` と異なる `e` タグの扱いは、この章では定めていない。
- NIP-01 の「[Tags](https://github.com/nostr-protocol/nips/blob/bec0fc89e75645e77a06d145598246efca844457/01.md#tags)」（同じコミット）は、`e` タグを `["e", <イベントの ID>, <推奨するリレーの URL（任意）>, <著者の公開鍵（任意）>]` とし、4 番目の要素を著者の公開鍵とする。R8 と R9 のタグは、4 番目の要素が公開鍵ではなく marker であり、この点で NIP-01 の「Tags」と食い違う。
- 植え付けの次のイベントは、直前のイベントが植え付けイベントなので、R10 の場合に当たる。
- R6 と R7 の「直前のイベントの参照」は、R8 の `prev` の `e` タグによる参照である。R10 の場合に R9 のタグが同じ ID を持つことは、R6 の「1 つだけ」に反しない。
- `tags` は ID の計算に含まれるため、計算した ID を後からタグに書き込むと、ID の計算の入力が変わる。
- R15 により、鎖のイベントは、marker が `prev` でも `root` でもない `e` タグと、marker の無い `e` タグを持たない。
- R8 と R9 は植え付けイベント以外のイベントのタグなので、R15 により、植え付けイベントは `e` タグを持たない。

## 操作の種類

### 規範

- **R11** 各イベントは、操作の種類を表す次の形の `op` タグを、ちょうど 1 つ持たなければならない。

  ```json
  ["op", "<操作>"]
  ```

- **R12** 次の表の操作の種類は、表の `op` タグの値で表す。

  | 操作の種類 | `op` タグの値 |
  | --- | --- |
  | 植え付け | `plant` |
  | 水やり | `water` |
  | 剪定 | `prune` |
  | アルゴリズムの切り替え | `algo` |
  | 枯れ | `wither` |

- **R16** 鎖の検証は、`op` タグの値が R12 の表にないイベントがあることを、失敗の理由としてはならない。
- **R17** 計算に使う操作の内容は、タグで表す。
- **R18** 操作の内容を表すタグのうち、共通のタグはこの章で、版に固有のタグは成長アルゴリズムの版の定義で決める。
- **R19** `content` は、表示用の自由な文字列とし、`id` の計算と署名の確認を除く検証と、成長の計算に使わない。
- **R20** `content` の既定は、空文字列とする。

### 根拠

R11: kind を 1 つだけ使う（R4）ので、操作の種類は kind では区別できない。
操作の種類を 1 つのタグで判別できるようにするためである。

R16: 知らない操作があっても、樹齢と証明付きの季節の検証は行えるためである。

### 補足

- 同じ値の繰り返しを含め、`op` タグを複数持つイベントは、R11 を満たさない。
- R12 により、植え付けイベントは、`op` タグの値が `plant` のイベントである。
- 水やりと剪定は、[`00-terms.md`](00-terms.md) の「世話」に当たる。
- `op` は複数文字のタグ名である。NIP-01 の「[Tags](https://github.com/nostr-protocol/nips/blob/master/01.md#tags)」が索引を期待すると述べているのは英字 1 文字のタグ名であり、リレーでは操作の種類での絞り込みを期待できない。
- 枯れのイベント（`op` タグの値が `wither` のイベント）は、世話に数えない。
- 枯れの判定は `07-growth.md` で、枯れに関わる検証は `10-verification.md` の「手順」で定める。
- `wither` のイベントの後に鎖のイベントを持てるかどうかは、この章では定めていない。
- R12 の表は、`op` タグの値を表の値に限るものではない。各イベントの `op` タグには R11 の形と個数を求める。R12 の表に値がないことだけでは、鎖の検証は失敗しない（R16）。植え付けイベントの識別には、引き続き `plant` の値を使う。
- R16 の根拠には例外がある。検証する実装が知らない成長アルゴリズムのバージョンを使う木は、検証されない。この扱いは `10-verification.md` の「検証の入力」で定める。
- 成長の計算で、そのバージョンが使わない `op` のイベントを無視することは、`07-growth.md` の「入力と出力」で定める。
- R17 の「操作の内容」は、剪定の対象などである。この章は、R18 の共通のタグを、まだ定めていない。
- `content` は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/bec0fc89e75645e77a06d145598246efca844457/01.md#events-and-signatures)」が任意の文字列とする項目であり、`id` の計算に使う直列化の末尾に入る。署名の段階は、`content` を含む直列化から `id` を再計算し、`id` に対する署名を確認する（`10-verification.md` の R5）。R19 の「`id` の計算と署名の確認」は、これを指す。
- 成長の計算での各操作の扱いは `07-growth.md` で定める。

## アルゴリズムの切替イベント

### 規範

- **R13** 成長アルゴリズムの切り替えは、`op` タグの値が `algo` のイベントとして鎖に記録しなければならない。
- **R14** 成長アルゴリズムのバージョンは、次の形の `algo` タグで、鎖のイベントに記録しなければならない。

  ```json
  ["algo", "<バージョン>"]
  ```

- **R21** 植え付けイベントとアルゴリズムの切替イベントは、`algo` タグをちょうど 1 つ持たなければならない。
- **R22** 植え付けイベントでもアルゴリズムの切替イベントでもないイベントは、`algo` タグを持ってはならない。
- **R23** `algo` タグの値は、先頭に 0 を付けない 10 進の整数の文字列でなければならない。
- **R24** 植え付けイベントのバージョンは、植え付けの季節から有効になる。

### 補足

- アルゴリズムの切替イベントは、植え付けイベント以外のイベントであり、R6、R8、R9 に従って鎖に連なる。
- `algo` タグの名前は、`op` タグの値 `algo`（R12）と同じ綴りである。`["op", "algo"]` は操作の種類がアルゴリズムの切り替えであることを表し、`["algo", "<バージョン>"]` はバージョンを表す。アルゴリズムの切替イベントは、この 2 つのタグの両方を持つ。
- R23 の値の例は、`"1"` である。`"0"` と、符号の付いた文字列が R23 の形に当たるかどうかは、この章では定めていない。
- R24 は、植え付けイベントのバージョンについての文である。成長アルゴリズムのバージョンの意味と、切り替えが有効になる時点は `07-growth.md` の「アルゴリズムの版と切り替え」で定める。

## 季節のタグ

### 規範

- **R25** 植え付けイベント以外の各イベントは、季節番号を表す次の形の `season` タグを、ちょうど 1 つ持たなければならない。

  ```json
  ["season", "<季節番号>"]
  ```

- **R26** 植え付けイベントは、`season` タグを持ってはならない。
- **R27** `season` タグの値は、季節番号（`05-calendar.md` の R5、R6）を、符号と先頭の 0 を付けない 10 進表記にした文字列でなければならない。
- **R28** `season` タグの値が表す季節番号は、鎖に沿って減ってはならない。
- **R29** `season` タグの値が表す季節番号は、鎖でそのイベント以前に埋め込まれた最も新しいトークンの季節番号以上でなければならない。
- **R30** そのイベントか、鎖でそれより後のイベントを対象とするトークンがある場合、`season` タグの値が表す季節番号は、そのうち最初のトークンの季節番号以下でなければならない。
- **R31** R28、R29、R30 のいずれかを満たさない鎖は、検証で失敗とする。

### 補足

- R27 により、季節番号 0 の値は `"0"` である。
- `season` は複数文字のタグ名である。NIP-01 の「[Tags](https://github.com/nostr-protocol/nips/blob/bec0fc89e75645e77a06d145598246efca844457/01.md#tags)」が索引を期待すると述べているのは英字 1 文字のタグ名であり、リレーでは季節での絞り込みを期待できない。
- `op` タグの値が R12 の表にないイベントも、植え付けイベント以外のイベントであり、R25 に従う。
- トークンの季節番号は、トークンの時刻（`04-timestamp.md` の R15）から `05-calendar.md` の R6 で求めた季節番号である。
- トークンの埋め込みは `04-timestamp.md` の「トークンの埋め込み」（R9、R10）に従う。トークンの対象は、トークンの `hashedMessage` が ID を持つイベントであり（同章の R3）、検証は、これを、トークンを埋め込んだイベントの直前のイベントと照合する（`10-verification.md` の R9）。
- R29 の「そのイベント以前」は、そのイベント自身を含む。
- `season` タグの値は実装が書く値であり、R29 と R30 は、その値を前後のトークンの季節番号で挟む。
- R30 のトークンが無いイベント（鎖の最後のトークンの対象より後のイベント）には、上限が無い。後にそのイベントか、それより後のイベントを対象とするトークンが埋め込まれると、R30 の比較が生じる。
- 植え付けの次のイベントには、植え付け時の 2 つのトークンが埋め込まれる（`08-tsa-trust.md` の R4、`04-timestamp.md` の R9、R12）。このため、これらの規範どおりに作った鎖では、R29 の下限となるトークンが 1 つも無い場合は生じない。
- 1 つのイベントが季節番号の異なる複数のトークンを埋め込む場合に、どれを R29 の「最も新しいトークン」とするかは、この章では定めていない。
- R31 の失敗の分類は `10-verification.md` の「手順」で定める。
- 植え付けイベントが属する季節の決め方は、この章の範囲外である。成長の計算での `season` タグの値の使い方は `07-growth.md` の「季節単位の更新」で定める。

## イベントの例

### 補足

- 次は、1 本の鎖をなす 4 つのイベントの例である。植え付け、水やり、剪定、アルゴリズムの切り替えの順に連なる。
- 例の `id`、`pubkey`、`sig` はダミーであり、実際に計算した ID、実在の公開鍵、実際の署名ではない。
- `created_at` も例のための値である。`content` は空文字列にしてある（R20）。
- 例は、この章が形を定めたタグだけを持つ。他の章が定めるタグ（トークンを埋め込むタグなど）は省いてある。
- 植え付けイベントとアルゴリズムの切替イベントは、`algo` タグを持つ（R21）。`algo` タグの値 `1` と `2` は、例のための値である。
- `season` タグの値 `2921` も、例のための値である。3 つのイベントで同じ値にしてあり、R28 を満たす。例はトークンを省いているので、R29 と R30 が比べるトークンは例に無い。
- `e` タグの 3 番目の要素は空文字列にしてある。5 番目の要素は、例の `pubkey` と同じダミーである。

植え付けイベントの例である。

```json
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
}
```

水やりのイベントの例である。
直前のイベントが植え付けイベントなので、`prev` と `root` の `e` タグが同じ ID を持つ。

```json
{
  "id": "2222222222222222222222222222222222222222222222222222222222222222",
  "pubkey": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "created_at": 1767312000,
  "kind": 8800,
  "tags": [
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "prev", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
    ["op", "water"],
    ["season", "2921"]
  ],
  "content": "",
  "sig": "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
}
```

剪定のイベントの例である。

```json
{
  "id": "3333333333333333333333333333333333333333333333333333333333333333",
  "pubkey": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "created_at": 1767398400,
  "kind": 8800,
  "tags": [
    ["e", "2222222222222222222222222222222222222222222222222222222222222222", "", "prev", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
    ["op", "prune"],
    ["season", "2921"]
  ],
  "content": "",
  "sig": "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
}
```

アルゴリズムの切替イベントの例である。

```json
{
  "id": "4444444444444444444444444444444444444444444444444444444444444444",
  "pubkey": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "created_at": 1767484800,
  "kind": 8800,
  "tags": [
    ["e", "3333333333333333333333333333333333333333333333333333333333333333", "", "prev", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"],
    ["op", "algo"],
    ["season", "2921"],
    ["algo", "2"]
  ],
  "content": "",
  "sig": "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
}
```
