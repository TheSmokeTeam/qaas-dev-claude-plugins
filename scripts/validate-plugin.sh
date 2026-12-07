#!/usr/bin/env bash
# Deterministic repository validation. Pass --online to add URL reachability.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0
online=0

if [ "${1:-}" = "--online" ]; then
  online=1
elif [ -n "${1:-}" ]; then
  echo "usage: $0 [--online]" >&2
  exit 2
fi

err() {
  echo "FAIL: $*" >&2
  fail=1
}

run_check() {
  local label="$1"
  shift
  echo "==> $label"
  "$@" || err "$label"
}

frontmatter() {
  awk 'NR == 1 && $0 == "---" { active = 1; next } active && $0 == "---" { exit } active' "$1"
}

echo "==> manifests and versions"
for manifest in \
  "$ROOT/plugin.json" \
  "$ROOT/mcp.json" \
  "$ROOT/.mcp.json" \
  "$ROOT/.codex-plugin/plugin.json" \
  "$ROOT/.claude-plugin/plugin.json" \
  "$ROOT/.claude-plugin/marketplace.json" \
  "$ROOT/.agents/plugins/marketplace.json"; do
  [ -f "$manifest" ] || { err "missing $manifest"; continue; }
  python3 -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$manifest" \
    || err "invalid JSON: $manifest"
done
python3 -c '
import json, pathlib, sys
root = pathlib.Path(sys.argv[1])
expected = "0.8.0"
portable = json.loads((root / "plugin.json").read_text())
codex = json.loads((root / ".codex-plugin/plugin.json").read_text())
claude = json.loads((root / ".claude-plugin/plugin.json").read_text())
claude_market = json.loads((root / ".claude-plugin/marketplace.json").read_text())
codex_market = json.loads((root / ".agents/plugins/marketplace.json").read_text())
codex_entry = next(p for p in codex_market["plugins"] if p["name"] == portable["name"])
versions = {portable["version"], codex["version"], claude["version"], claude_market["metadata"]["version"], codex_entry["version"]}
names = {portable["name"], codex["name"], claude["name"], codex_entry["name"]}
if versions != {expected} or names != {portable["name"]}:
    raise SystemExit(1)
if portable.get("$schema") != "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json":
    raise SystemExit(1)
if codex.get("skills") != "./skills/" or codex.get("mcpServers") != "./.mcp.json" or "hooks" in codex:
    raise SystemExit(1)
root_mcp = json.loads((root / "mcp.json").read_text())
claude_mcp = json.loads((root / ".mcp.json").read_text())
if root_mcp["mcpServers"]["qaas-graph"]["url"] != claude_mcp["mcpServers"]["qaas-graph"]["url"]:
    raise SystemExit(1)
if root_mcp["mcpServers"]["qaas-graph"]["type"] != "streamable-http":
    raise SystemExit(1)
print("manifest identity, version, MCP, and Codex compatibility: OK")
' "$ROOT" || err "plugin and marketplace name/version metadata must match"

python3 -c '
import json, pathlib, sys
root = pathlib.Path(sys.argv[1])
paths = [
    path.relative_to(root)
    for path in root.rglob("*.json")
    if "node_modules" not in path.parts and ".git" not in path.parts
]
def contains_monorepo(value):
    if isinstance(value, dict):
        return any(str(k).lower() == "monorepo" or contains_monorepo(v) for k, v in value.items())
    if isinstance(value, list):
        return any(contains_monorepo(v) for v in value)
    return isinstance(value, str) and value.lower() == "monorepo"
for relative in paths:
    data = json.loads((root / relative).read_text(encoding="utf-8"))
    if contains_monorepo(data):
        raise SystemExit(f"monorepo metadata remains in {relative}")
print("monorepo metadata: absent")
' "$ROOT" || err "forbidden monorepo JSON metadata"

echo "==> component frontmatter"
for skill in "$ROOT"/skills/*/SKILL.md; do
  [ -f "$skill" ] || continue
  directory="$(basename "$(dirname "$skill")")"
  fm="$(frontmatter "$skill")"
  grep -q "^name: *$directory\$" <<<"$fm" || err "$skill: name must equal $directory"
  grep -Eq '^description: *([>|].*|\S.+)' <<<"$fm" || err "$skill: missing description"
  grep -Fq "(skills/$directory/SKILL.md)" "$ROOT/AGENTS.md" \
    || err "AGENTS.md omits skill: $directory"
  grep -Fq "(skills/$directory/SKILL.md)" "$ROOT/CLAUDE.md" \
    || err "CLAUDE.md omits skill: $directory"
  [[ "$directory" == qaas-* ]] || err "$skill: skill directory must use qaas-* naming"
done
for command in "$ROOT"/commands/*.md; do
  [ -f "$command" ] || continue
  grep -Eq '^description: *\S' <<<"$(frontmatter "$command")" \
    || err "$command: missing description"
done

cmp -s "$ROOT/AGENTS.md" "$ROOT/CLAUDE.md" || err "AGENTS.md and CLAUDE.md must be identical"
[ ! -e "$ROOT/skills/qaas-conventions/agents/openai.yaml" ] \
  || err "orphan skill agents/openai.yaml must be removed"
for agent in "$ROOT"/agents/*.md; do
  [ -f "$agent" ] || continue
  name="$(basename "$agent" .md)"
  fm="$(frontmatter "$agent")"
  grep -q "^name: *$name\$" <<<"$fm" || err "$agent: name must equal $name"
  grep -Eq '^description: *([>|].*|\S.+)' <<<"$fm" || err "$agent: missing description"
done

echo "==> non-editing agent boundaries"
for name in qaas-plan-reviewer qaas-verifier; do
  agent="$ROOT/agents/$name.md"
  [ -f "$agent" ] || { err "missing agent: $agent"; continue; }
  fm="$(frontmatter "$agent")"
  grep -Eq '^disallowedTools:.*\bWrite\b' <<<"$fm" || err "$agent: must disallow Write"
  grep -Eq '^disallowedTools:.*\bEdit\b' <<<"$fm" || err "$agent: must disallow Edit"
done

run_check "portable AGENTS.md is current" "$ROOT/scripts/build-agents-md.sh" --check
if rg -n -P --glob '!node_modules/**' --glob '!.git/**' --glob '!scripts/validate-plugin.sh' \
  '(?<![a-z0-9-])(?:0\.7\.0|develop-qaas-change|plan-qaas-change|implement-qaas-change|release-and-mirror|find-qaas-knowledge|add-framework-hook|extend-framework-core)(?![a-z0-9-])' \
  "$ROOT"; then
  err "stale pre-0.8.0 skill/version reference"
fi
run_check "Python syntax" python3 -m compileall -q "$ROOT/scripts" "$ROOT/skills"
run_check "repository utility unit tests" python3 -m unittest discover -q "$ROOT/scripts"
run_check "eval layout" python3 "$ROOT/scripts/lint-evals.py" "$ROOT/evals"

echo "==> shell syntax and eval fixtures"
while IFS= read -r script; do
  bash -n "$script" || err "shell syntax: $script"
done < <(find "$ROOT/scripts" "$ROOT/evals" -type f -name '*.sh' -print | sort)
while IFS= read -r scaffold; do
  fixture_dir="$(mktemp -d)"
  if ! (cd "$fixture_dir" && bash "$scaffold"); then
    err "eval scaffold failed: $scaffold"
  fi
  find "$fixture_dir" -depth -delete
done < <(find "$ROOT/evals" -type f -name 'scaffold.sh' -print | sort)

if command -v claude >/dev/null 2>&1; then
  run_check "Claude plugin schema" claude plugin validate "$ROOT"
else
  err "claude CLI is required for plugin schema validation"
fi

if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  run_check "Git whitespace" git -C "$ROOT" diff --check
fi

if [ "$online" -eq 1 ]; then
  echo "==> referenced URL reachability"
  while IFS= read -r url; do
    code="$(curl -s -o /dev/null -w '%{http_code}' -L --max-time 15 "$url" || echo 000)"
    case "$code" in
      2*|3*) ;;
      *) err "unreachable ($code): $url" ;;
    esac
  done < <(
    git -C "$ROOT" grep -hoE \
      'https://(github\.com/[A-Za-z0-9._/-]+|docs\.qaas\.online[A-Za-z0-9./_-]*)' \
      -- '*.md' \
      | sed 's/[),.;:]$//' | sort -u
  )
fi

if [ "$fail" -eq 0 ]; then
  echo "validate-plugin: OK"
else
  echo "validate-plugin: FAILED"
  exit 1
fi
