# QaaS Conventions Audit Ruleset

Apply only rules supported by the target repository's current evidence. A rule
is `pass` when the diff and source/test evidence satisfy the pass condition. It
is a `violation` when the stated violation condition is observed. It is
`undetermined` when the required source evidence is missing or conflicting.

## Authority and architecture

| ID | Pass | Violation |
|---|---|---|
| A1 Evidence | Owning instructions, project/source, tests, and required docs/graph evidence are recorded for material claims. | A placement, signature, behavior, or dependency claim relies only on memory, historical teaching material, a diagram, or a class name. |
| A2 Ownership | The diff is in the repository/project that owns the behavior, with the runtime input/output and failure boundary stated. | Domain behavior is added to Runner/Mocker orchestration, or a shared layer is changed only to bypass an unresolved ownership decision. |
| A3 Extension model | The change is labeled `type-a`, `type-b`, `existing-behavior`, `not-applicable`, or `undetermined` with source proof. | A Type A hook edits Framework registration, or a Type B family is treated as externally discoverable without proving it. |
| A4 Dependency direction | Project/package references preserve the owning repo's DAG; production does not reference tests; a friend declaration is not mistaken for a project edge; and a shared foundation does not reference host implementations. | A new forbidden/upward/cyclic edge appears, a friend shortcut is treated as a public/package contract, or a project reference is used where the repository requires a package boundary. |
| A5 Lifecycle ownership | Creation, normal release, failure release, remote ownership, and possible outliving scopes are explicit and tested or honestly marked. | Disposal, task completion, or local command cleanup is used as proof of remote shutdown or complete cleanup without source evidence. |

`B1` is about the reproducible working baseline and reviewable change shape;
it does not replace `A1` evidence or `A4` dependency-direction checks.

| ID | Pass | Violation |
|---|---|---|
| B1 Baseline and change hygiene | Repository instructions, toolchain/build inputs, current status/base, pre-existing failures, and source/generated boundaries are checked; the diff is coherent and contains no unrelated cleanup or sensitive payloads. | The change assumes an environment or CI guarantee without checking the owning inputs, mixes unrelated work or generated edits, loses existing user changes, or reports a new failure without separating the baseline. |

## Contracts, configuration, and runtime wiring

| ID | Pass | Violation |
|---|---|---|
| C1 Contract | The implementation uses the verified current interface/base class and preserves input/output/status/error semantics. | An interface is implemented directly to bypass a required base/loader, or a new method changes an established contract silently. |
| C2 Discovery/selection | The current provider, factory, builder, server, or controller selection path is updated only when source proves it is required; names remain compatible. | The diff adds an unreferenced type, hardcodes a second discovery path, renames a YAML-selected type without migration, or misses a required selection point. |
| C3 Configuration model | Config records, defaults, validation attributes, binding options, unknown-key behavior, and YAML/schema shape match current source. | Manual parsing, hardcoded config, generic binder assumptions, config/hook conflation, or a changed property without validation/schema/test coverage appears. |
| C4 Context and DI | Framework/Runner/Mocker composition injects `Context` and collaborators through the existing provider/container/builder seam; state scope is explicit. | A global service locator, mutable process-wide state, hidden construction, or a host dependency is introduced into reusable hook logic. |
| C5 Core completeness | A compiled Framework addition covers every verified factory, clone/reset/update, validation, serialization, lifecycle, and consumer path. | Only a class or one switch arm is added while another current path can omit, misconfigure, or reject the new family member. |
| C6 Scheduling and outcomes | Launch, completion, evidence, action failure, assertion status, report filtering, and exit/exception behavior are kept distinct. | Stage number, `Task.WhenAll`, process exit zero, or report publication is treated as proof of business success or an action barrier. |
| C7 Serialization boundaries | Configuration, wire, storage, and restored-evidence boundaries are named and use the owning serializer/channel contracts with relevant round-trip and null/metadata behavior covered. | A new shape bypasses the existing serializer, conflates wire and storage models, or claims typed/untyped compatibility without boundary evidence. |

`S3` checks language and runtime safety hazards; `A5` remains the ownership rule
for lifetimes and cleanup. `T3` checks proof at discovery and package
boundaries; `T1` remains the general test-fit rule, while `D1` and `R1` remain
the documentation and release-boundary rules.

## Code, tests, and documentation

| ID | Pass | Violation |
|---|---|---|
| S1 Structure and naming | Files, namespaces, public type names, async naming, nullable handling, logging, and formatting follow the nearest current sibling/configuration. | A new folder/style/namespace contradicts the owning repo, nullable warnings are suppressed, or a public rename breaks YAML/schema/docs identity without migration. |
| S2 Failure behavior | Invalid config, missing data, hook exceptions, action failures, serialization errors, and cleanup failures retain the repository's meaningful status/cause. | A failure is swallowed, converted to false success, replaced with a broad catch, or cleanup guarantees are overstated. |
| S3 C# runtime safety | Async/cancellation, deferred or one-shot enumeration, resource disposal, synchronization seams, and mutable-state scope follow the verified lifetime and failure contracts. | Sleeps replace completion/cancellation, a source is consumed merely for inspection, task failures or cancellation are detached, disposal scope is overstated, or state becomes process-wide without evidence. |
| T1 Test fit | Tests assert observable behavior at the smallest boundary; integration/contract/consumer coverage exists when the change crosses that boundary. | Only mocks, compilation, a broad smoke test, or a green aggregate command is offered as proof of production integration. |
| T2 Test-first and gates | The approved plan, failing behavioral test, implementation, focused checks, and independent verifier occur in order. | Production edits happen before approval or the planned failing case, or verification is replaced by the implementer's assertion. |
| T3 Test and artifact provenance | Discovery/binding/configuration and the smallest runtime behavior are tested at their actual boundary; package consumers use isolated restored artifacts with source/dependency provenance when that boundary changes. | A direct-construction or project-reference test is presented as proof of discovery or package behavior, a package boundary is bypassed, or concurrency/cleanup behavior is asserted without a deterministic seam. |
| D1 Docs and generated surfaces | XML docs, placement tags, hand-authored pages, schemas, examples, and generated-content checks are updated at their owning source; a docs drift check is distinguished from publication. | Generated `_generated` docs are hand-edited, public config behavior lacks docs/schema updates, a drift check is presented as publication, or a proposed example is presented as shipped behavior. |
| R1 Release boundary | Package/version/mirror/schema/docs ripple and authorization are recorded; release work is handed off unless separately authorized; SemVer review includes YAML/default/validation/serialized contracts. | The change tags, publishes, dispatches, bumps versions, or claims downstream/release success without exact authorization and observed evidence, or treats a C#-compatible change as automatically contract-compatible. |

## Required verifier finding format

For every `violation` or blocking `undetermined`, report:

```text
[A2] path/to/file.cs:42 — observed issue
Evidence: owning instruction/source that establishes the rule.
Native fix: smallest change in the owning project/repository.
Proof: focused test/check that should pass after the fix.
```

Do not emit a clean verdict while any applicable rule is a violation or a
required source claim is undetermined. Mark unavailable external checks as
`skipped(reason)` only when the remaining boundary is explicit.
