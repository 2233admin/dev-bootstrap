# dev-bootstrap

One-command dev environment setup for AI coding tools.

## What it does

```
bash setup.sh
```

1. **Global tools** — installs `gitnexus` (code knowledge graph)
2. **Claude Code** — adds `gitnexus` + `eslint` MCP servers to `settings.json`
3. **Codex CLI** — adds `gitnexus` + `eslint` MCP servers to `config.toml`
4. **Skills** — installs 6 GitNexus skills for Codex (exploring, debugging, impact-analysis, refactoring, cli, guide)
5. **Indexing** — indexes active projects with GitNexus

## Prerequisites

- Node.js 18+
- Python 3.x (for JSON manipulation)
- Claude Code and/or Codex CLI installed

## MCP Servers Added

| Server | What it does | Requires |
|--------|-------------|----------|
| GitNexus | Code knowledge graph — call chains, impact analysis, Cypher queries | `npm i -g gitnexus` |
| ESLint | Lint rules, violations, config queries | npx (auto) |

## GitNexus Skills (Codex)

| Skill | Trigger |
|-------|---------|
| gitnexus-exploring | "How does X work?" "What calls this?" |
| gitnexus-debugging | "Why is X failing?" "Trace this bug" |
| gitnexus-impact-analysis | "Is it safe to change X?" "What depends on this?" |
| gitnexus-refactoring | "Rename this" "Extract into module" |
| gitnexus-cli | "Reindex the codebase" "Generate wiki" |
| gitnexus-guide | "What GitNexus tools are available?" |

## Customization

Edit `setup.sh` to add/remove:
- MCP servers
- Projects to index
- Additional global tools
