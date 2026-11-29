# イベントの鎖

## 木と鎖

### 規範

- **R1** 1 本の木は、NIP-01 の形式（「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」）のイベントの鎖で表す。
- **R2** 鎖の全イベントは、同じ公開鍵（`pubkey`）でなければならない。
- **R3** 木の ID は、植え付けイベントの ID でなければならない。

### 補足

- この章は、1 本の木を表すイベントの鎖の構造（イベントの kind、鎖の参照、操作の種類の表し方）を定める。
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
  ["e", "<直前のイベントの ID>", "", "prev"]
  ```

- **R9** 植え付けイベント以外の各イベントは、木の ID を指し、marker が `root` である、次の形の `e` タグを 1 つだけ持たなければならない。

  ```json
  ["e", "<木の ID>", "", "root"]
  ```

- **R10** 直前のイベントの ID と木の ID が同じである場合も、R8 のタグと R9 のタグの両方を持たなければならない。

### 根拠

R8、R9: `e` は、リレーでの索引が期待される英字 1 文字のタグ名である。
リレーを使う場合に、参照先の ID から鎖のイベントの候補を探せるようにするためである。

### 補足

- NIP-01 の「[Tags](https://github.com/nostr-protocol/nips/blob/master/01.md#tags)」は、英字 1 文字のタグ名のタグがリレーで索引されることを期待し、索引されるのは各タグの最初の値だけであるとする。
- `{"#e": ["<木の ID>"]}` の絞り込みは、その ID を `e` タグの最初の値に持つイベントに一致する。同じ ID を `e` タグで参照する、鎖の外のイベントも一致する。
- marker は索引されないので、`prev` と `root` の区別は、イベントを受け取った側で行う。
- 4 番目の要素を marker とする書式は、NIP-10 の「[Marked "e" tags (PREFERRED)](https://github.com/nostr-protocol/nips/blob/master/10.md#marked-e-tags-preferred)」に沿う。
- 同節が定める marker は `reply` と `root` であり、`prev` は NIP-10 にない、このプロトコルの独自の marker である。
- 同節は kind 1 の返信を対象としており、kind `8800` での使用は NIP-10 の範囲外である。
- 同節は、根への直接の返信が `root` の marker のタグを 1 つだけ持つとする。R10 が同じ ID に `prev` と `root` の両方を付けるのは、この点で同節と異なる。
- 3 番目の要素は、同節では推奨するリレーの URL の位置であり、同節は空文字列のままにすることを認めている。R8 と R9 のタグの 3 番目の要素は、いずれも空文字列である。
- 植え付けの次のイベントは、直前のイベントが植え付けイベントなので、R10 の場合に当たる。
- R6 と R7 の「直前のイベントの参照」は、R8 の `prev` の `e` タグによる参照である。R10 の場合に R9 のタグが同じ ID を持つことは、R6 の「1 つだけ」に反しない。
- `tags` は ID の計算に含まれるため、計算した ID を後からタグに書き込むと、ID の計算の入力が変わる。
- R8 と R9 が求めるもの以外の `e` タグの扱いは、この章では定めていない。

## 操作の種類

### 規範

- **R11** 各イベントは、操作の種類を表す次の形の `op` タグを、ちょうど 1 つ持たなければならない。

  ```json
  ["op", "<操作>"]
  ```

- **R12** 操作の種類を表す `op` タグの値は、次の表のとおりとする。

  | 操作の種類 | `op` タグの値 |
  | --- | --- |
  | 植え付け | `plant` |
  | 水やり | `water` |
  | 剪定 | `prune` |
  | アルゴリズムの切り替え | `algo` |

### 根拠

R11: kind を 1 つだけ使う（R4）ので、操作の種類は kind では区別できない。
操作の種類を 1 つのタグで判別できるようにするためである。

### 補足

- 同じ値の繰り返しを含め、`op` タグを複数持つイベントは、R11 を満たさない。
- R12 により、植え付けイベントは、`op` タグの値が `plant` のイベントである。
- 水やりと剪定は、[`00-terms.md`](00-terms.md) の「世話」に当たる。
- `op` は複数文字のタグ名である。NIP-01 の「[Tags](https://github.com/nostr-protocol/nips/blob/master/01.md#tags)」が索引を期待すると述べているのは英字 1 文字のタグ名であり、リレーでは操作の種類での絞り込みを期待できない。
- `op` タグの値が表にないイベントの扱いは、この章では定めていない。
- 操作の内容（剪定の対象など）の表し方と、`content` の使い方は、この章では定めていない。
- 成長の計算での各操作の扱いは `07-growth.md` で定める。

## アルゴリズムの切替イベント

### 規範

- **R13** 成長アルゴリズムの切り替えは、`op` タグの値が `algo` のイベントとして鎖に記録しなければならない。
- **R14** 成長アルゴリズムのバージョンは、鎖のイベントに記録しなければならない。

### 補足

- アルゴリズムの切替イベントは、植え付けイベント以外のイベントであり、R6、R8、R9 に従って鎖に連なる。
- バージョンを書く場所と値の形、および植え付けイベントに最初のバージョンを書くかどうかは、この章では定めていない。
- 成長アルゴリズムのバージョンの意味と、切り替えが有効になる時点は `07-growth.md` で定める。

## イベントの例

### 補足

- 次は、1 本の鎖をなす 4 つのイベントの例である。植え付け、水やり、剪定、アルゴリズムの切り替えの順に連なる。
- 例の `id`、`pubkey`、`sig` はダミーであり、実際に計算した ID、実在の公開鍵、実際の署名ではない。
- `created_at` も例のための値である。`content` は空文字列にしてある。
- 例は、この章が形を定めたタグだけを持つ。他の章が定めるタグ（トークンを埋め込むタグなど）は省いてある。
- 例は、R14 のバージョンを持たない。バージョンを書く場所と値の形を、この章では定めていないためである。

植え付けイベントの例である。

```json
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
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "prev"],
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root"],
    ["op", "water"]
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
    ["e", "2222222222222222222222222222222222222222222222222222222222222222", "", "prev"],
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root"],
    ["op", "prune"]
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
    ["e", "3333333333333333333333333333333333333333333333333333333333333333", "", "prev"],
    ["e", "1111111111111111111111111111111111111111111111111111111111111111", "", "root"],
    ["op", "algo"]
  ],
  "content": "",
  "sig": "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
}
```
