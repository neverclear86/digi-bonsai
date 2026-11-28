# digi-bonsai

盆栽育成ゲームと「盆栽プロトコル」のモノレポ。構成は README.md を参照する。

## 規約

- 仕様書、issue、PR、コミットメッセージは日本語で書く。
- コミットメッセージは Conventional Commits の接頭辞（`feat:`、`fix:`、`docs:`、`chore:` など）に日本語の要約を続ける。
- 仕様書（`protocol/`）は規範の文（〜しなければならない、〜してよい）と、根拠や補足の文を分けて書く。
- 外部の仕様（NIP-01、RFC 3161 など）への言及は、一次資料の該当箇所を出典として示す。
- 仕様の決定（未決事項の確定、方式の選択）はエージェントが独断で行わない。issue で確認する。
- 技術スタックは未決。決まるまで、パッケージマネージャーやビルドの設定を足さない。

## issue の進め方

- issue を番号で頼まれたら、スキル `issue-workflow`（`.claude/skills/issue-workflow/`）で進める。
- PR を作る前の検査は `.claude/agents/issue-implementer.md` の「PR を作る前の検査」にある（今は `git diff --check` と Markdown の目視の確認だけである）。
- `.claude/issue-workflow-kit.json` は issue workflow の導入の記録である。ワークフローの更新はユーザーレベルのスキル issue-workflow-kit の「更新」で行う。
