# Native QaaS extension recipes

These recipes use the current checkout only as a shape guide. Re-open the
target repository's instructions and a current sibling before copying a name,
signature, package version, YAML key, or path.

## Any change

1. Record the target repository, project, current branch/base, and existing
   changes.
2. Read root and project instructions, then inspect the nearest sibling,
   project references, and tests.
3. Identify the runtime owner, inputs/outputs, lifetime, failure boundary, and
   package/documentation consumers.
4. Classify the change and write the exact source/test/docs paths in the plan.
5. Add the smallest failing behavioral test before production code. If a
   pre-change failure cannot be demonstrated, record why and provide equivalent
   regression evidence.
6. Format only changed files with the owning repository's configured tool.
7. Run focused tests, repository tests/build, and any package-consumer or docs
   checks needed by the boundary. Record skipped checks honestly.

## Add a Generator, Assertion, Probe, or Processor

1. Add the implementation under the matching Common repository's existing
   feature folder and namespace. Keep the type public, non-abstract, and
   discoverable by the Framework provider.
2. Add a public configuration `record` beside the family configuration models.
   Use property-based binding, defaults only when behavior has a safe default,
   `Required`/range/custom validation attributes where the input contract needs
   them, and descriptions used by schema/docs generation.
3. Inherit the matching SDK base:
   `BaseGenerator<TConfiguration>`, `BaseAssertion<TConfiguration>`,
   `BaseProbe<TConfiguration>`, or
   `BaseTransactionProcessor<TConfiguration>`.
4. Implement only the domain operation:
   - generator: lazily yield `Data<object>` and do not consume a source merely
     to inspect it;
   - assertion: inspect selected immutable session/source data, make empty
     input behavior explicit, set diagnostics, and preserve broken preconditions;
   - probe: own its external client/side effect and dispose resources at the
     correct scope; do not become a scheduler barrier by naming or stage;
   - processor: return response `Data<object>`, preserve metadata, and return a
     transport-compatible body or configure the owning serializer.
5. Let Framework inject `Context` and bind/validate configuration through the
   base contract. Do not add a second global locator or manual YAML parser.
6. Add focused tests for valid/default/invalid configuration, discovery or
   construction, normal output, empty/missing data, and domain failure. For
   external clients, use hermetic fakes/test servers and cover cleanup/error
   paths without requiring live infrastructure.
7. Update XML docs and `<qaas-docs>` placement tags when the public hook or
   configuration appears in generated reference docs. Verify schema/docs source
   inputs; do not edit generated output.

## Extend Framework protocol, serializer, policy, or configuration core

1. Prove the family is closed and list every current selection point from source.
2. Add the config/contract/implementation in the owning Framework project and
   preserve the dependency DAG. Do not make Framework depend on Runner, Mocker,
   Common, or tests.
3. Update every factory, builder, switch, clone/reset/update path, validation
   path, serialization/discriminator path, and consumer that the source shows.
4. Preserve established lifecycle and null/error semantics. Protocols implement
   the current connect/disconnect contract; serializer factories retain their
   null behavior; policy changes respect the actual checkpoint and chain order.
5. Add invalid-input, round-trip/selection, lifecycle, and consumer-facing
   tests as applicable. A factory arm alone is incomplete.
6. Update Framework XML docs and the matching `qaas-docs` source. Treat the
   change as a coordinated package/release ripple; do not publish as part of a
   normal implementation.

## Change Runner behavior

1. Use `QaaS.Runner` for composition/invocation and
   `QaaS.Runner.Sessions` for sessions, stages, actions, collectors, and
   iterators. Locate the exact `ExecutionBuilder`, `Runner`, `Session`, `Stage`,
   or action builder path before editing.
2. Separate construction order from runtime order. Record what is launched,
   awaited, captured, and disposed; do not infer a stage barrier from a stage
   number or task aggregation.
3. Preserve the distinction between action failure, assertion status, report
   eligibility, exit code, and propagated exception.
4. Add a focused test for the observed event/evidence timeline and a failure-path
   test for partial construction, cancellation, timeout, or cleanup when relevant.
5. Use `Runner.Setup`/`Teardown` or another existing host seam only for host
   lifecycle behavior. A reusable domain operation belongs in a hook package.

Before changing a Runner path, write down the invocation, Execution, and
Session lifetimes; configuration precedence and case resolution; construction
versus runtime order; and the owner of each cleanup step. Verify whether the
host entry point returns a status, applies process-exit policy, or can propagate
an exception. Test the event/evidence timeline rather than assuming a stage,
`Task.WhenAll`, report publication, or exit zero is a completion barrier.

## Change Mocker behavior or communication objects

1. Keep server selection/routing and request/response conversion in Mocker;
   keep reusable response behavior in Common.Processors.
2. Trace `ExecutionBuilder` → server/stub construction → `TransactionStub` →
   processor → optional serializer → transport writer. Validate request and
   response body shapes at each boundary.
3. For a CommunicationObjects change, update passive DTOs and the single channel
   helper, then add JSON round-trip/channel-name tests. Do not add I/O,
   transport code, behavioral extension methods, or duplicate channel naming.
4. For a controller change, test command correlation, failures, and remote
   lifetime separately from the business request path. A successful control
   message does not prove a server request completed.

## Delivery and documentation

Treat a Common hook change as Common package → mirror/schema/catalog → docs
impact when those surfaces are used. Treat a Framework change as Framework
release → affected downstream package references/rebuilds → mirror/schema/docs.
Resolve exact tiers, versions, workflows, and artifact names from current
repository instructions. Local build/test evidence never proves a package was
published, mirrored, or deployed.

When a change crosses a delivery boundary, use a unique package version and an
isolated consumer with `PackageReference`; record package assets, nuspec
dependencies, source revision, and restored dependency provenance. Check the
actual CI artifact path and whether it tests the same Release build that is
packed. Check mirror selection and retained-state behavior before claiming a
version is available downstream. Update schema/catalog and documentation at
their owning inputs, and distinguish generated-doc drift checking from a docs
publication run. Do not publish, tag, dispatch, or mirror without explicit
authorization.
