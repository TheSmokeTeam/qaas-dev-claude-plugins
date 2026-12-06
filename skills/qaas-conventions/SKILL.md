---
name: qaas-conventions
description: >-
  Guide and audit changes to the TheSmokeTeam QaaS platform so repository
  ownership, Framework hook contracts, configuration and discovery, Runner and
  Mocker boundaries, tests, documentation, and release impact follow native
  evidence-backed conventions. Use during QaaS planning, plan review,
  implementation, code review, or verification for any QaaS repository change;
  do not use it as a guide for authoring QaaS test scenarios.
---

# QaaS Conventions

Use this skill as a self-contained, source-aware overlay on the normal QaaS
lifecycle. Its bundled references contain the QaaS conventions; no external
convention pack is required at runtime.

## Scope and classification

This skill guides development of the QaaS platform and its plugin workflow; it
is not a guide for authoring QaaS test scenarios. A change to this plugin's
guidance is owned by this plugin repository and is `not-applicable` to QaaS
runtime extension ownership. Runtime behavior remains subject to live source
evidence in the owning QaaS repository.

## Reference map

Read the cross-cutting baseline for every change, then load only the route
reference and audit criteria that apply:

| Need | Reference |
|---|---|
| Reproducible setup, change hygiene, C# runtime safety, behavior-first tests, and package or docs provenance | [Developer baseline](references/developer-baseline.md) |
| Repository and project placement | [Decision matrix](references/decision-matrix.md) |
| Smallest native implementation path for an extension family | [Recipes](references/recipes.md) |
| Pass, violation, skipped, and blocking `undetermined` criteria | [Ruleset](references/ruleset.md) |

Use the matrix before choosing an owner, the matching recipe before writing the
plan, and the ruleset during planning and verification. The references are a
stable reusable baseline; current repository evidence resolves exact names,
paths, versions, and volatile runtime behavior.

## Authority and evidence

Repository instructions and maintainer decisions override this bundled
baseline. Apply live evidence in this order, recording the path and line or
symbol for every material claim:

1. Read the target checkout's root `CLAUDE.md` and `AGENTS.md`, then the owning
   project's `project_specs.md`.
2. Inspect the current `.csproj`, source, sibling implementation, and tests.
3. Use published docs for user-facing configuration and generated-schema claims.
4. Use the QaaS knowledge graph for cross-repository ownership or dependency
   relationships, retaining returned source provenance.

The bundled conventions are the reusable baseline. Apply them to the current
target checkout, and report a conflict or `undetermined` when the live evidence
disagrees or is insufficient; do not guess.

Do not infer ownership from a class name, folder, package name, diagram, or a
successful build. Distinguish source facts, teaching guidance, proposals, and
inferences in the evidence ledger; Shampoo examples and AI output are not
evidence on their own.

## Planning and implementation overlay

Before a plan is considered ready, require:

1. An owner repository/project and a reason the behavior belongs there.
2. A classification: `type-a` (external reflection-discovered hook), `type-b`
   (compiled Framework family), `existing-behavior`, `not-applicable`, or
   `undetermined`.
3. The verified contract, discovery/registration path, configuration shape,
   lifecycle and failure boundary, affected tests, docs, and release ripple.
4. Ordered test-first steps: a meaningful failing behavioral test, the smallest
   implementation, focused checks, and repository checks.

Before editing, re-read the cited paths and inspect existing Git changes. Use a
verified sibling as the implementation template. For a Type A hook, extend the
matching `QaaS.Common.*` package through the public SDK; do not add Runner or
Framework registration merely to make an external hook visible. For a Type B
family, enumerate every current selection, binding, clone/reset, serialization,
and validation path before adding one member.

Keep configuration records separate from hook classes. Preserve the effective
Framework binder and validation behavior, including defaults and unknown-key
handling, instead of relying on generic .NET binder assumptions. Keep mutable
runtime state scoped to the documented Runner, execution, session, action,
collector, evidence, or remote Mocker lifetime.

Use the nearest repository's formatter and test framework. Update XML comments,
source placement tags, hand-authored docs, and generated schema/reference docs at
their owning source. Never hand-edit generated `qaas-docs/docs/_generated/`
content. Do not publish, tag, bump versions, or dispatch workflows unless the
approved scope separately authorizes the exact release.

## Verification overlay

Run a QaaS Conventions Audit after implementation and before completion. Inspect
the complete `git diff`, staged and unstaged changes, new files, project/package
edges, tests, docs, and generated surfaces. For every rule in the ruleset, emit
`pass`, `violation`, `skipped(reason)`, or `undetermined`.

Every violation is blocking and must include:

- exact `file:line` location;
- the violated rule ID and observed evidence;
- the smallest native QaaS fix, including the owning repository/project; and
- the focused test or check that should prove the fix.

An `undetermined` result is also blocking for ownership, contract, dependency,
configuration, or release claims. It is acceptable for an environmental check
to be `skipped(reason)` when the reason and remaining boundary are explicit.
Do not claim architecture, downstream compatibility, generated-doc freshness,
or release success from a local build alone.

## Audit report shape

Return a compact report with:

- **Scope:** repositories, base revision, and modified paths.
- **Evidence ledger:** repository instructions, source, docs, and graph
  provenance used.
- **Placement:** owner, classification, contract, discovery path, and release
  shape.
- **Audit table:** one row per applicable rule with status and evidence.
- **Blocking findings:** exact file/line, rule ID, smallest native fix, and
  proving check.
- **Checks:** exact command and observed outcome; use `not-run` when no command
  was executed.
- **Verdict:** `verified`, `partially-verified`, or `not-verified`.

Use the audit during planning to reject drift before code exists, during
implementation to keep the first pass native, and during independent
verification to block completion until all blocking findings are resolved.
