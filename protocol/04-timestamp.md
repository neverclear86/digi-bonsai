# 時刻の証明と時刻のルール

## トークンを取るタイミング

### 規範

- **R1** 植え付けの直後に、鎖の末尾のイベント（植え付けイベント）の ID を対象とするトークンを取るべきである。
- **R2** 各季節の最初の世話の直前に、鎖の末尾のイベントの ID を対象とするトークンを取るべきである。
- **R3** トークンの要求（RFC 3161 の [§2.4.1 Request Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.1) の `TimeStampReq`）の `messageImprint` の `hashedMessage` は、対象のイベントの ID の 32 バイトそのままとする。
- **R4** トークンの要求の `messageImprint` の `hashAlgorithm` は、SHA-256 とする。
- **R5** トークンの要求の `certReq` は偽にし、証明書を含まないトークンを受け取る。
- **R6** トークンの要求に、`nonce` を付けてよい。
- **R7** `nonce` は、検証に使わない。
- **R8** トークンの要求に、`reqPolicy` を指定しない。

### 根拠

R1、R2: トークンを取得できない場合は、その季節が証明なしになる。
取得を必須にすると、通信できない間は育成を続けられなくなるためである。

R3: 検証が、トークンの `hashedMessage` と対象のイベントの ID が一致することの確認だけで済むようにするためである。

R5: トークンが小さくなり、イベントが小さくなる。
発行元の証明書の切り替えが、イベントに影響しなくなる。

### 補足

この章は、トークンを取るタイミング、トークンの埋め込み、トークンの前後で言えること、時刻の根拠の扱いを定める。
植え付け、世話、季節、トークンの語の意味は `00-terms.md` にある。
水やりごとの時刻の証明は、プロトコルが定めない（`01-overview.md` の R10）。
植え付けの時にトークンを取る発行元の数は `08-tsa-trust.md` で定める。
季節の区切りは `05-calendar.md` で定める。

RFC 3161 の [§2.4.1 Request Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.1) は、`messageImprint` を `hashAlgorithm` と `hashedMessage` の組とし、時刻を証明するデータのハッシュを入れるものとする。
`reqPolicy`、`nonce`、`certReq` は、同節の `TimeStampReq` の項目である。
同節は、`certReq` が無いか偽である場合、応答の `SignedData` の `certificates` を含めないものとする。
イベントの ID は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」が定める、直列化したイベントの SHA-256 の 32 バイトである。
R3 は、この ID をさらにハッシュにかけず、そのまま `hashedMessage` にする。
SHA-256 のアルゴリズム識別子は、RFC 5754 の [§2.2 SHA-256](https://www.rfc-editor.org/rfc/rfc5754.html#section-2.2) が `id-sha256` として定める。

植え付けの時に取ったトークンが、植え付けと同じ季節の R2 のトークンを兼ねるかどうかは、この章では定めていない。

## トークンの埋め込み

### 規範

- **R9** トークンを取った場合、次に鎖に加えるイベントは、そのトークンを埋め込む。
- **R10** トークンは、RFC 3161 の [§2.4.2 Response Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.2) の `TimeStampToken` の DER を Base64 にした文字列を値とする、次の形の `tst` タグに入れる。

  ```json
  ["tst", "<TimeStampToken の DER の Base64>"]
  ```

- **R11** R10 の Base64 は、RFC 4648 の [§4 Base 64 Encoding](https://www.rfc-editor.org/rfc/rfc4648.html#section-4) の符号化（パディングあり）とする。
- **R12** 植え付けの時に 2 つのトークンを取った場合、植え付けの次のイベントは、`tst` タグを 2 つ持つ。

### 根拠

R9: トークンを埋め込んだイベント以降が、そのトークンの時刻より後に作られたと言えるようにするためである。

### 補足

RFC 3161 の [§2.4.2 Response Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.2) は、応答（`TimeStampResp`）を `status` と `timeStampToken` の組とし、`TimeStampToken` を、`SignedData` を包む `ContentInfo` とする。
埋め込むのは `TimeStampToken` であり、応答の全体ではない。
R5 により、埋め込むトークンは発行元の証明書を含まない。
検証に使う発行元の証明書チェーンと失効情報は、セーブに保存する。
その置き方は `09-save-format.md` で、発行元の信頼は `08-tsa-trust.md` で定める。

`tst` タグは、イベントの `tags` に入る。
NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」は、イベントの ID を、`tags` を含む直列化の SHA-256 とする。
このため、埋め込んだトークンは、そのイベントの ID の計算に入る。
鎖のイベントが持つ他のタグは `03-chain.md` で定める。

`tst` タグを持てるイベントの範囲と、1 つのイベントが持てる `tst` タグの数の上限は、この章では定めていない。
植え付けの時に取ったトークンが 2 つでない場合の扱いも、この章では定めていない。

## 前後の意味

### 規範

- **R13** トークンの対象のイベントと、鎖でそれより前のイベントは、そのトークンの時刻より前に存在したものとして扱う。
- **R14** トークンを埋め込んだイベント以降は、その時刻より後に作られたものとして扱わなければならない。

### 補足

R14 の「その時刻」は、埋め込んだトークンの時刻である。

次は、イベントの並びの例である。
E1 から E6 は 1 本の鎖のイベントで、E1 が最も古い。
Ta と Tb はトークンである。

```text
鎖:  E1 <- E2 <- E3 <- E4 <- E5 <- E6    （<- は、右のイベントが左のイベントを直前として参照することを表す）

Ta:  対象は E2 の ID。E3 が埋め込む。
Tb:  対象は E4 の ID。E5 が埋め込む。

E1、E2:  Ta の時刻より前に存在した。
E3、E4:  Ta の時刻より後に作られ、Tb の時刻より前に存在した。
E5、E6:  Tb の時刻より後に作られた。
```

「前」は、次のことから言える。
Ta は、E2 の ID を `hashedMessage` に持つ。
ID はイベントの内容のハッシュなので、Ta が発行された時点で、E2 は存在していた。
E2 は E1 の ID を含むので、E1 も存在していた。

「後」は、次のことから言える。
E3 は Ta を `tags` に持ち、E3 の ID は Ta を含む内容から計算される。
このため、E3 は Ta が発行された後に作られた。
E4 は E3 の ID を含むので、E4 も Ta が発行された後に作られた。

E3 と E4 は、Ta と Tb の両方から、作られた時刻の範囲が定まる。
E5 と E6 は、Tb の後のトークンが無い間、作られた時刻の上限が定まらない。

Tb の対象である E4 は、鎖の参照をたどると E3 を含み、E3 は Ta を含む。
このため、Ta は Tb の時刻より前に存在したと言える。
古いトークンは新しいトークンに覆われるので、発行元の証明書が切り替わっても鎖は保たれる。
発行元の証明書の扱いは `08-tsa-trust.md` で定める。

鎖に沿ってトークンの時刻が前後する場合の扱いは、この章では定めていない。

## 時刻のルール

### 規範

- **R15** トークンの時刻は、RFC 3161 の [§2.4.2 Response Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.2) の `TSTInfo` の `genTime` とする。
- **R16** 時刻の根拠は、トークンだけである。
- **R17** 判定に `created_at` を用いてはならない。
- **R18** 樹齢の起点は、植え付け時のトークンの時刻でなければならない。
- **R19** 季節は、全員共通の暦で、トークンの時刻から決まる。

### 補足

R17 の「判定」は、時刻に関わる判定（樹齢、季節、イベントの前後）を指す。
`created_at` は、NIP-01 の「[Events and signatures](https://github.com/nostr-protocol/nips/blob/master/01.md#events-and-signatures)」が定める、イベントの秒単位の UNIX 時刻の項目である。
このプロトコルでは、`created_at` は表示用である。

RFC 3161 の [§2.4.2 Response Format](https://www.rfc-editor.org/rfc/rfc3161.html#section-2.4.2) は、`genTime` を、発行元がトークンを作った時刻とし、UTC で表すものとする。
同節は、`genTime` が秒未満の桁を持てるものとする。
同節は、`accuracy` を、`genTime` の時刻のまわりのずれの幅とする。
`accuracy` の扱いと、`genTime` の秒未満の桁の扱いは、この章では定めていない。

樹齢の語の意味は `00-terms.md` にある。
植え付けの時に 2 つのトークンを取った場合に、どちらの時刻を樹齢の起点とするかは、この章では定めていない。
暦は `05-calendar.md` で定める。
樹齢の求め方は `10-verification.md` で定める。

## 証明なしの季節

### 規範

- **R20** 季節に対応するトークンは、時刻がその季節に属するトークンである。
- **R21** 証明付きの季節は、その季節に対応するトークンが鎖にある季節である。
- **R22** 証明なしの季節は、その季節に対応するトークンが鎖にない季節である。
- **R23** 通信できない間も、育成は続けられる。

### 補足

トークンが鎖にあるとは、そのトークンを埋め込んだイベントが鎖にあることである。
通信できない間に育成を続けた季節は、証明なしの季節に当たる。
トークンの時刻がどの季節に属するかは `05-calendar.md` で定める。

証明なしの季節の成長の計算は `07-growth.md` で、乱数は `06-randomness.md` で定める。
証明付きの季節と証明なしの季節を数える範囲、検証の結果での数え方、結果の表示は `10-verification.md` で定める。
