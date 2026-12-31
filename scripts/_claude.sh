# Claude に判定だけを頼む。ツールも手元の設定も使わせず、決めた形の JSON だけを受け取る。
# 使い方: ask_claude '<JSON Schema>' < 質問文
ask_claude() {
  (cd "$(mktemp -d)" && claude -p --model "${CLAUDE_MODEL:-claude-opus-5-6}" --tools "" --setting-sources "" \
    --strict-mcp-config --output-format json --json-schema "$1") | jq -e .structured_output
}
