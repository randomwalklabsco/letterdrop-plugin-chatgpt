#!/usr/bin/env bash
# Package this repository for the ChatGPT plugin directory (OpenAI "With MCP"
# submission). OpenAI reads the root plugin.json and mcp.json. Lifecycle hooks
# and .app.json are refused by OpenAI, so none are included.
#
# The review test cases run against Letterdrop's demo workspace. One of them
# names a real person from that workspace, so their work email is not kept in
# this public repository: pass it in REVIEW_WORKFLOW_LEAD and it replaces
# __REVIEW_WORKFLOW_LEAD__ in the packaged plugin.json only.
#
#   REVIEW_WORKFLOW_LEAD=<work email> scripts/build-openai-zip.sh
set -euo pipefail

if [ -z "${REVIEW_WORKFLOW_LEAD:-}" ]; then
  echo "Set REVIEW_WORKFLOW_LEAD to the demo workspace lead's work email." >&2
  exit 1
fi

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
output_dir="${1:-$repo_root/dist}"
mkdir -p "$output_dir"
output_dir="$(cd "$output_dir" && pwd)"

version="$(node -p "require('$repo_root/plugin.json').version")"
archive="$output_dir/letterdrop-openai-$version.zip"

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

cd "$repo_root"
cp -R mcp.json assets skills LICENSE README.md "$staging/"
REVIEW_WORKFLOW_LEAD="$REVIEW_WORKFLOW_LEAD" node -e '
  const fs = require("fs");
  const text = fs.readFileSync(process.argv[1], "utf8");
  if (!text.includes("__REVIEW_WORKFLOW_LEAD__")) {
    console.error("plugin.json has no __REVIEW_WORKFLOW_LEAD__ placeholder");
    process.exit(1);
  }
  fs.writeFileSync(
    process.argv[2],
    text.split("__REVIEW_WORKFLOW_LEAD__").join(process.env.REVIEW_WORKFLOW_LEAD)
  );
' plugin.json "$staging/plugin.json"

rm -f "$archive"
cd "$staging"
zip -q -r -X "$archive" plugin.json mcp.json assets skills LICENSE README.md \
  -x '*.DS_Store'

echo "$archive"
