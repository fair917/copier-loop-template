#!/usr/bin/env bash
# テンプレートの確認。新しく作れることと、前のバージョンから更新できることを見る。
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
copier() { uvx --from copier==9.19.3 copier "$@"; }
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.org GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.org

for modules in '[agent]' '[ci, static-analysis, agent]'; do
  echo "== 新しく作る: $modules"
  copier copy -q --defaults --vcs-ref HEAD --data project_name=new --data "modules=$modules" "$root" "$work/new"
  (cd "$work/new" && find . -type f | sort)
  rm -rf "$work/new"
done

if last=$(git describe --tags --abbrev=0 --match 'v*' 2>/dev/null); then
  echo "== $last から更新する"
  copier copy -q --defaults --vcs-ref "$last" --data project_name=old --data 'modules=[ci, static-analysis, agent]' "$root" "$work/old"
  cd "$work/old" && git init -q && git add -A && git commit -qm init
  # Renovate と同じ引数。デフォルトのない質問を足すと、ここで失敗する。
  copier update -q --skip-answered --defaults --vcs-ref HEAD
  if git grep -nE '^(<<<<<<<|>>>>>>>)( |$)'; then echo "手を入れていないのにコンフリクトした"; exit 1; fi
  git status --short
fi
echo OK
