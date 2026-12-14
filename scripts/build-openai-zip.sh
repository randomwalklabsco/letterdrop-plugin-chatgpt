#!/usr/bin/env bash
# Package this repository for the ChatGPT plugin directory (OpenAI "With MCP"
# submission). OpenAI reads the root plugin.json and mcp.json. Lifecycle hooks
# and .app.json are refused by OpenAI, so none are included.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
output_dir="${1:-$repo_root/dist}"
mkdir -p "$output_dir"
output_dir="$(cd "$output_dir" && pwd)"

version="$(node -p "require('$repo_root/plugin.json').version")"
archive="$output_dir/letterdrop-openai-$version.zip"

rm -f "$archive"
cd "$repo_root"
zip -q -r -X "$archive" plugin.json mcp.json assets skills LICENSE README.md \
  -x '*.DS_Store'

echo "$archive"
