#!/usr/bin/env bash
# 導入先のリポジトリを、配布の PR が自動でマージされる状態にする。
# 使い方: scripts/setup-repo.sh <owner/repo>
set -euo pipefail
repo=$1
# 1. GitHub の自動マージを使えるようにする
gh repo edit "$repo" --enable-auto-merge --delete-branch-on-merge
# 2. Actions（GITHUB_TOKEN）が PR を作れるようにする
gh api -X PUT "repos/$repo/actions/permissions/workflow" -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true
# 3. CI を必須にする。GitHub の自動マージは、必須のチェックだけを待つ
gh api -X POST "repos/$repo/rulesets" --input - -q '"ruleset: \(.name)"' <<'JSON'
{
  "name": "main", "target": "branch", "enforcement": "active",
  "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}},
  "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}],
  "rules": [
    {"type": "deletion"}, {"type": "non_fast_forward"},
    {"type": "required_status_checks", "parameters": {
      "strict_required_status_checks_policy": false,
      "required_status_checks": [{"context": "template-update"}, {"context": "test"}]}}
  ]
}
JSON
