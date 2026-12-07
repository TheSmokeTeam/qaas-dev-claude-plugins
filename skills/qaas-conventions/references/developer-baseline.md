# QaaS Developer Baseline

This is the stable working baseline distilled from the QaaS contributor
material. It complements the placement matrix and extension recipes; it does
not replace the target checkout's current `CLAUDE.md`, `AGENTS.md`, project
instructions, source, tests, or published documentation.

Repository instructions and maintainer decisions override this baseline. The Shampoo pack,
examples, summaries, and AI output are teaching or orientation material, not
proof of current behavior. Re-open the live source when a rule depends on an
exact project, version, path, interface, or runtime detail. Do not copy volatile
repository inventories into this plugin.

For changes to this plugin itself, the owner is this plugin repository and the
classification is `not-applicable` to QaaS runtime extension ownership. The
change improves developer guidance; it does not add a Runner, Framework, or
Mocker feature.

## Establish a reproducible baseline

Before planning or editing:

1. Read the repository and project instructions and inspect the current branch,
   base revision, status, and existing diff.
2. Inspect the checkout's toolchain and build inputs, including `global.json`,
   project files, shared build properties, package feeds, local tool manifests,
   and CI workflows when present.
3. Record the relevant SDK/runtime information and run the smallest useful
   restore, build, and test baseline. Separate pre-existing failures from new
   failures instead of attributing every failure to the change.
4. Use the repository's configured formatter and format only changed files.

Do not infer a working environment, package boundary, or CI guarantee from a
folder name, a successful local build, or a historical example.

## Keep changes coherent and reviewable

- Keep one branch and one commit series focused on one coherent outcome. Follow
  the target repository's branch and commit convention when it has one; use a
  descriptive lower-hyphen branch and Conventional Commit subject when that is
  the repository convention.
- Preserve unrelated user changes. Do not mix cleanup, speculative
  refactoring, generated-output edits, secrets, or real payloads into a QaaS
  platform change.
- Treat source, generated output, and packaged artifacts as different surfaces.
  Change the owning source and run the repository's check or generator; never
  hand-edit generated documentation or schemas.
- State whether an example describes current behavior, a proposal, or teaching
  guidance. Do not turn a diagram, class name, or example into architecture
  evidence.

## Preserve C# runtime safety

- Keep nullable annotations meaningful and preserve the owning repository's
  async naming and exception conventions.
- `async`/`await` does not create a new thread. Await tasks, cooperate with
  cancellation, and preserve task exceptions and meaningful failure causes.
- Treat deferred and one-shot enumerables as consumable resources. Do not
  enumerate a source merely to inspect it, and do not assume enumeration order
  is a concurrency or correlation guarantee.
- Dispose resources at the lifetime that owns them. A local action or disposal
  call is not proof that a remote process, server, or controller has stopped.
- Do not use sleeps as synchronization. Use the existing completion, channel,
  cancellation, or test seam and test the observed event/evidence boundary.
- Keep mutable state scoped to the documented Runner, execution, session,
  action, collector, evidence, or remote-service lifetime. An immutable outer
  collection is not deep immutability, and a container registration's scope is
  not a substitute for source-verified lifetime semantics.

## Test observable behavior

Prefer the smallest test that proves the changed boundary. Depending on the
change, cover valid/default/boundary/rejected configuration, discovery or
binding separately from direct construction, normal output, empty or missing
input, domain failure, cancellation, cleanup, and serialization or channel
round trips. Use the repository's existing test framework and mocking seams.

External clients and services must be hermetic in focused tests: use fakes,
test servers, or repository-owned seams rather than live infrastructure. A
green compilation, a direct `new` test, a broad smoke test, or a successful
control message does not prove provider discovery, runtime integration, or
business-request completion.

## Prove package and documentation boundaries

When a change crosses a package boundary, test the packaged artifact as an
independent consumer when the repository provides that path: pack a unique
version, use an isolated cache/feed, consume with `PackageReference` rather
than a `ProjectReference`, inspect the package assets and nuspec, and record
the source revision and dependency provenance. Build/test evidence from a
project reference does not prove the restored package is correct.

For public behavior, update the owning XML comments, source placement tags,
schema/catalog inputs, and hand-authored docs. Run the repository's generated
documentation check against the source inputs; do not edit rendered generated
pages. A normal implementation must record release or downstream impact but
must not publish, tag, mirror, or dispatch workflows without explicit
authorization.
