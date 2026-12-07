# QaaS Platform Development Plugin

Cross-agent workflows for developers changing the
[TheSmokeTeam](https://github.com/TheSmokeTeam) QaaS platform. The plugin
combines live repository evidence, QaaS architecture context, reviewed
implementation planning, test-first execution, independent verification, and
explicit release gates.

This plugin develops the QaaS platform itself. It is not a guide for authoring
QaaS test scenarios. The bundled `qaas-graph` MCP server is read-only.

## Supported agents

- Claude Code, through the Claude plugin manifest, commands, and read-only
  native reviewer/verifier subagents.
- Codex, through the portable root manifest, Codex compatibility manifest,
  shared skills, MCP configuration, repo marketplace entry, and project-scoped
  custom agents.

Shared workflow behavior lives in `skills/`. The review and verification roles
remain native subagents: Claude uses `agents/*.md`, while Codex uses
`.codex/agents/*.toml`. The Codex definitions point to the canonical role
procedures under `agents/` instead of duplicating them.

## Workflow

```mermaid
flowchart LR
    A[Request] --> B[Know QaaS]
    B --> C[Research and interview]
    C --> D[Reviewed plan]
    D --> E{Developer approves?}
    E -- no --> C
    E -- yes --> F[Implement and test]
    F --> G[Independent verification]
    G --> H{Release authorized?}
    H -- yes --> I[Release handoff]
    H -- no --> J[Verified handoff]
```

The reviewer does not authorize implementation. A material plan change requires
another review and explicit approval.

| Stage | Shared owner | Output |
|---|---|---|
| Request | Developer | Requested outcome and scope |
| Know QaaS | `qaas-platform-overview` | QaaS Context Brief |
| Research/design | `qaas-plan-change` | Source-backed facts and design |
| Interview | `qaas-plan-change` | Confirmed developer decisions |
| Create implementation plan | `qaas-plan-change` | Evidence-backed, test-first plan |
| Review | `qaas-plan-reviewer` agent | Read-only readiness findings |
| Developer approves | Developer | Explicit implementation authorization |
| Implement and test | `qaas-implement-change` | Plan-conforming diff |
| Verify | `qaas-verifier` agent | Acceptance evidence verdict |
| Release if authorized | `qaas-release-and-mirror` | Explicitly authorized release route |

Supporting skills include `qaas-find-knowledge`, `qaas-knowledge-graph`,
`qaas-conventions`, `qaas-add-framework-hook`, and
`qaas-extend-framework-core`.

## External providers

The workflow uses two external providers:

- `mattpocock-skills` provides `mattpocock-skills:grilling` for developer
  interviews.
- `ponytail` provides `ponytail:ponytail` minimality analysis.

Provider identities, versions, and pinned revisions are maintained in the
[Claude marketplace](.claude-plugin/marketplace.json) and the
[Codex marketplace](.agents/plugins/marketplace.json). If a required provider
is unavailable or a loaded provider call fails, the workflow reports
`BLOCKED_PROVIDER: exact-skill-id — cause` and stops. Provider behavior and
provider-owned settings are not reimplemented by this plugin.

## Install

Claude Code:

```text
/plugin marketplace add TheSmokeTeam/qaas-dev-claude-plugins
/plugin install qaas-platform-dev@qaas-dev-claude-plugins
```

Codex from the repository marketplace:

```bash
codex plugin marketplace add https://github.com/TheSmokeTeam/qaas-dev-claude-plugins.git --sparse .agents/plugins
codex plugin add qaas-platform-dev@qaas-dev-plugins
codex plugin add mattpocock-skills@qaas-dev-plugins
codex plugin add ponytail@qaas-dev-plugins
```

The providers are separate marketplace entries for Codex because Codex does not
use Claude's `dependencies` field.

Claude command entry points:

- `/qaas-platform-dev:qaas-change <request>` — run the complete lifecycle.
- `/qaas-platform-dev:qaas-plan <request>` — plan and stop for approval.
- `/qaas-platform-dev:qaas-where <question>` — route an evidence question.
- `/qaas-platform-dev:qaas-release <target>` — plan or execute an authorized
  QaaS package release.

Codex and other hosts invoke the portable `qaas-*` skills directly. Codex uses
the project-scoped `qaas-plan-reviewer` and `qaas-verifier` custom agents when
the task needs independent review or verification. Open and trust this
repository checkout in Codex to load them; they are project-scoped definitions,
not plugin-manifest entries.

## Repository layout

```text
plugin.json                    portable plugin identity
mcp.json                       portable QaaS graph MCP definition
.codex-plugin/plugin.json      Codex compatibility metadata
.codex/agents/                 Codex project-scoped reviewer/verifier agents
.claude-plugin/                Claude manifests and marketplace
.agents/plugins/               Codex repo marketplace
skills/                        shared workflow skills
agents/                        native Claude reviewer/verifier subagents
commands/                      Claude command entry points
hooks/                         post-edit enforcement hook
evals/                         lifecycle behavior cases
scripts/                       generation and validation tools
AGENTS.md                      generated Codex/generic-agent guide
CLAUDE.md                      identical generated Claude guide
```

Edit skills and the generator, not the generated guides. `AGENTS.md` and
`CLAUDE.md` must remain byte-identical.

## Develop and verify

```bash
./scripts/build-agents-md.sh --check
./scripts/validate-plugin.sh
python3 -m unittest discover -q scripts
python3 scripts/lint-evals.py evals
claude plugin validate .
git diff --check
```

Model-based evaluations require provider checkouts, credentials, pinned models,
and an explicit cost budget; they are dispatched separately in CI.
