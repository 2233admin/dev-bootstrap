#!/usr/bin/env bash
# dev-bootstrap: One-command dev environment setup
# Usage: git clone https://github.com/2233admin/dev-bootstrap && cd dev-bootstrap && bash setup.sh
set -euo pipefail

echo "=== Dev Bootstrap ==="

# --- 1. Global tools ---
echo "[1/5] Installing global tools..."
command -v node >/dev/null || { echo "ERROR: Node.js required"; exit 1; }
npm install -g gitnexus 2>/dev/null && echo "  gitnexus installed" || echo "  gitnexus already installed"

# --- 2. Claude Code MCP servers ---
echo "[2/5] Configuring Claude Code MCP servers..."
CLAUDE_SETTINGS="$HOME/.claude/settings.json"
if [ -f "$CLAUDE_SETTINGS" ]; then
  python3 -c "
import json, sys
f = '$CLAUDE_SETTINGS'
d = json.load(open(f))
mcp = d.setdefault('mcpServers', {})
changed = False
if 'gitnexus' not in mcp:
    mcp['gitnexus'] = {'command': 'gitnexus', 'args': ['mcp'], 'timeout': 15}
    changed = True
if 'eslint' not in mcp:
    mcp['eslint'] = {'command': 'npx', 'args': ['@eslint/mcp@latest']}
    changed = True
if changed:
    json.dump(d, open(f, 'w'), indent=2, ensure_ascii=False)
    print('  Claude Code: added gitnexus + eslint MCP')
else:
    print('  Claude Code: already configured')
" 2>/dev/null || echo "  SKIP: Claude Code settings.json not found or python3 unavailable"
else
  echo "  SKIP: $CLAUDE_SETTINGS not found"
fi

# --- 3. Codex CLI MCP servers ---
echo "[3/5] Configuring Codex CLI MCP servers..."
CODEX_CONFIG="$HOME/.codex/config.toml"
if [ -f "$CODEX_CONFIG" ]; then
  if ! grep -q "mcp_servers.gitnexus" "$CODEX_CONFIG" 2>/dev/null; then
    cat >> "$CODEX_CONFIG" << 'TOML'

[mcp_servers.gitnexus]
command = "gitnexus"
args = ["mcp"]
startup_timeout_sec = 15.0

[mcp_servers.eslint]
command = "npx"
args = ["@eslint/mcp@latest"]
TOML
    echo "  Codex: added gitnexus + eslint MCP"
  else
    echo "  Codex: already configured"
  fi
else
  echo "  SKIP: $CODEX_CONFIG not found"
fi

# --- 4. GitNexus skills for Codex ---
echo "[4/5] Installing GitNexus skills for Codex..."
SKILLS_SRC="$(dirname "$0")/skills/gitnexus"
SKILLS_DST="$HOME/.codex/skills"
if [ -d "$SKILLS_SRC" ] && [ -d "$SKILLS_DST" ]; then
  for skill_dir in "$SKILLS_SRC"/gitnexus-*/; do
    name=$(basename "$skill_dir")
    mkdir -p "$SKILLS_DST/$name"
    cp "$skill_dir/SKILL.md" "$SKILLS_DST/$name/SKILL.md"
  done
  echo "  Installed 6 GitNexus skills"
else
  echo "  SKIP: skills source or destination not found"
fi

# --- 5. Index active projects ---
echo "[5/5] Indexing projects with GitNexus..."
PROJECTS=(
  "$HOME/projects/quant-terminal"
  "$HOME/projects/claw-mesh"
  "$HOME/projects/full-self-coding"
  "$HOME/projects/clawapi-manager"
)
for proj in "${PROJECTS[@]}"; do
  if [ -d "$proj" ]; then
    echo "  Indexing $(basename "$proj")..."
    gitnexus analyze "$proj" 2>/dev/null &
  fi
done
wait
echo "  Done indexing"

echo ""
echo "=== Bootstrap complete ==="
echo "Restart Claude Code / Codex to load new MCP servers."
