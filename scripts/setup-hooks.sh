#!/bin/bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"

for hook in pre-commit pre-push; do
    if [ ! -x "$repo_root/.githooks/$hook" ]; then
        echo "Error: $repo_root/.githooks/$hook is missing or not executable." >&2
        exit 1
    fi
done

git -C "$repo_root" config core.hooksPath .githooks
echo "✓ Git hooks installed (core.hooksPath → .githooks)"
