#!/bin/sh
# PR の事実（head と base の SHA、mergeable、base の先端に対する遅れ、差分の行数、閉じる issue、
# CI の各ジョブ）を gh で集め、
# 1 枚の Markdown の表にする。実装者が PR 本文の「## テストと検証」の直下に貼るので、
# 見出しは「###」で出す。PR レビュアーとマージ担当が同じ表で照合する。SHA と数値を
# モデルが転記しないためのもの。
#
# 差分の行数は GitHub の files API（git diff --numstat 相当）の合計とファイルごとの内訳。
# CI は gh pr checks の各ジョブの状態で、pending や fail があってもそのまま表に出す。
# 遅れは compare API の behind_by（base の先端にあって head に無いコミットの数）で、0 でなければ
# rebase が要る。
# gh は成功したときも stderr に「hint:」で始まる案内の塊を出すことがあり、呼ぶ側が 2>&1 で取ると
# 表に混ざる。成功した gh の stderr は捨て、失敗したときだけそのまま出して同じ終了コードで終わる。
# GitHub には何も書き込まない。
#
# 使い方: sh .claude/scripts/pr_facts.sh <PR 番号>（gh と jq を使う）
set -eu

[ $# -eq 1 ] || { echo "usage: sh .claude/scripts/pr_facts.sh <pr-number>" >&2; exit 1; }
pr="$1"
repo='neverclear86/digi-bonsai'

err=$(mktemp)
trap 'rm -f "$err"' EXIT
# 引数のコマンドを stderr を伏せて実行し、失敗したときだけその stderr を出して終了コードを返す。
quiet() {
  "$@" 2>"$err" || { rc=$?; cat "$err" >&2; return "$rc"; }
}

view=$(quiet gh pr view "$pr" -R "$repo" --json \
  number,title,url,state,headRefName,headRefOid,baseRefName,baseRefOid,mergeable,closingIssuesReferences,additions,deletions,changedFiles)
files=$(quiet gh api --paginate "repos/$repo/pulls/$pr/files?per_page=100" --jq '.[]')
behind=$(quiet gh api "repos/$repo/compare/$(printf '%s' "$view" | jq -r '"\(.baseRefName)...\(.headRefOid)"')" --jq '.behind_by')
# gh pr checks は fail や pending があると 0 以外で終わるので、出力だけを使う。
checks=$(gh pr checks "$pr" -R "$repo" --json name,state,bucket,link 2>/dev/null) || true

echo "### PR #$pr の事実（$(date -u +%Y-%m-%dT%H:%MZ) 時点）"
echo
echo "| 項目 | 値 |"
echo "|--|--|"
printf '%s' "$view" | jq -r --arg behind "$behind" '
  "| 題 | \(.title | gsub("\\|"; "\\|")) |",
  "| URL | \(.url) |",
  "| 状態 | \(.state) |",
  "| head | `\(.headRefName)` \(.headRefOid) |",
  "| base | `\(.baseRefName)` \(.baseRefOid) |",
  "| mergeable | \(.mergeable) |",
  "| base の先端に対する遅れ | \($behind) コミット |",
  "| 差分 | +\(.additions) / -\(.deletions)、\(.changedFiles) ファイル |",
  "| 閉じる issue | \(if (.closingIssuesReferences | length) == 0 then "無し" else
      (.closingIssuesReferences | map("#\(.number)") | join("、")) end) |"'

echo
echo "| ファイル | 状態 | 追加 | 削除 |"
echo "|--|--|--|--|"
printf '%s' "$files" | jq -r '"| `\(.filename)` | \(.status) | \(.additions) | \(.deletions) |"'
printf '%s' "$files" | jq -s -r '"| 合計 | \(length) ファイル | \(map(.additions) | add // 0) | \(map(.deletions) | add // 0) |"'

echo
echo "| CI のジョブ | 状態 | 結果 |"
echo "|--|--|--|"
if [ -z "$checks" ] || [ "$checks" = "[]" ]; then
  echo "| （無し） | - | - |"
else
  printf '%s' "$checks" | jq -r 'sort_by(.name) | .[] | "| \(.name) | \(.state) | [\(.bucket)](\(.link)) |"'
fi
