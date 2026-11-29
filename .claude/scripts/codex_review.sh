#!/bin/sh
# Run the plan review on the codex CLI (read-only) and wait for it.
#
# Usage:
#   codex_review.sh run  <worktree> <workdir>   start codex in the background and return at once
#   codex_review.sh wait <workdir>               wait up to 590 s for codex to finish
#
# <workdir> must contain prompt.md and schema.json. codex writes out.json and
# log.txt there, and this script writes rc (the exit code of codex; 124 means
# the 40-minute timeout). `wait` prints "done rc=<N>" when rc exists and
# "running" when the 590 s elapse first; call it again until it prints "done".
set -eu

usage() {
  echo "usage: codex_review.sh run <worktree> <workdir> | wait <workdir>" >&2
  exit 2
}

[ $# -ge 1 ] || usage
cmd=$1
shift

case "$cmd" in
  run)
    [ $# -eq 2 ] || usage
    wt=$1
    dir=$2
    [ -d "$wt" ] || { echo "worktree not found: $wt" >&2; exit 2; }
    [ -f "$dir/prompt.md" ] || { echo "missing $dir/prompt.md" >&2; exit 2; }
    [ -f "$dir/schema.json" ] || { echo "missing $dir/schema.json" >&2; exit 2; }
    rm -f "$dir/rc" "$dir/out.json"
    nohup sh -c '
      timeout 2400 codex exec -s read-only --skip-git-repo-check \
        -C "$1" --output-schema "$2/schema.json" -o "$2/out.json" - \
        < "$2/prompt.md" > "$2/log.txt" 2>&1
      echo $? > "$2/rc"
    ' codex_review "$wt" "$dir" > /dev/null 2>&1 &
    echo "started"
    ;;
  wait)
    [ $# -eq 1 ] || usage
    dir=$1
    i=0
    while [ ! -f "$dir/rc" ] && [ $i -lt 118 ]; do
      sleep 5
      i=$((i + 1))
    done
    if [ -f "$dir/rc" ]; then
      echo "done rc=$(cat "$dir/rc")"
    else
      echo "running"
    fi
    ;;
  *)
    usage
    ;;
esac
