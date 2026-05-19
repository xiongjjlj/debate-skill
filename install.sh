#!/usr/bin/env bash
# Install /debate command + builder/critic agents into ~/.claude/
# Usage:  curl -fsSL https://raw.githubusercontent.com/xiongjjlj/debate-skill/main/install.sh | bash
#         OR
#         git clone https://github.com/xiongjjlj/debate-skill.git && cd debate-skill && ./install.sh

set -euo pipefail

# Resolve repo dir (works whether run from clone or piped via curl)
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
  REPO_DIR="$(mktemp -d)"
  echo "→ Cloning into $REPO_DIR..."
  git clone --depth 1 https://github.com/xiongjjlj/debate-skill.git "$REPO_DIR"
fi

CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
mkdir -p "$CLAUDE_DIR/commands" "$CLAUDE_DIR/agents"

# Refuse to overwrite without --force
FORCE="${1:-}"
for src in commands/debate.md agents/debate-builder.md agents/debate-critic.md; do
  dst="$CLAUDE_DIR/$src"
  if [[ -f "$dst" && "$FORCE" != "--force" ]]; then
    echo "⚠  $dst already exists. Re-run with --force to overwrite."
    exit 1
  fi
done

cp "$REPO_DIR/commands/debate.md"        "$CLAUDE_DIR/commands/debate.md"
cp "$REPO_DIR/agents/debate-builder.md"  "$CLAUDE_DIR/agents/debate-builder.md"
cp "$REPO_DIR/agents/debate-critic.md"   "$CLAUDE_DIR/agents/debate-critic.md"

echo "✓ Installed:"
echo "  $CLAUDE_DIR/commands/debate.md"
echo "  $CLAUDE_DIR/agents/debate-builder.md"
echo "  $CLAUDE_DIR/agents/debate-critic.md"
echo ""
echo "Restart Claude Code (or open a new session) and try:"
echo "  /debate <your topic>"
