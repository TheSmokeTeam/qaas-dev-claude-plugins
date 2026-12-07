# QaaS change-placement matrix

Use this matrix as a starting hypothesis, then prove the exact project and
symbol from the target checkout. The matrix describes ownership, not a license
to hardcode current inventories or package versions.

| Change | Usual owner | Verify in source | Native boundary |
|---|---|---|---|
| New assertion | `QaaS.Common.Assertions` or a user hook assembly | Framework SDK assertion contract, matching Common sibling, Runner assertion selection | `BaseAssertion<TConfiguration>`; public `IAssertion` surface; no Runner edit for domain logic |
| New generator | `QaaS.Common.Generators` or a user hook assembly | `DataSourceBuilder`, generator provider path, sibling generator and lazy enumeration tests | `BaseGenerator<TConfiguration>`; return `IEnumerable<Data<object>>` |
| New probe | `QaaS.Common.Probes` or a user hook assembly | Runner probe action/builder, SDK probe contract, external-client ownership | `BaseProbe<TConfiguration>`; side effects belong to the probe, not Runner scheduling |
| New transaction processor | `QaaS.Common.Processors` or a user hook assembly | Mocker `TransactionStub`, processor provider registration, response conversion | `BaseTransactionProcessor<TConfiguration>`; return `Data<object>` and preserve response metadata |
| New protocol/transport | `QaaS.Framework` first, then affected Runner/Mocker consumers | Framework protocol interfaces/configs/factories and all consumer builder/server paths | Compiled Type B family; add every selection, lifecycle, serialization, and invalid-input path |
| New serializer format | `QaaS.Framework.Serialization` and consuming factories | `SerializationType`, serializer/deserializer factories, round-trip callers | Compiled Type B family; null behavior and encode/decode compatibility are required |
| New policy family | `QaaS.Framework.Policies` | `IPolicyConfig`, `PolicyBuilder` reset/configure/build paths, chain ordering | Compiled Type B family; preserve policy checkpoint semantics |
| Runner lifecycle or stage behavior | `QaaS.Runner` / `QaaS.Runner.Sessions` | `ExecutionBuilder`, `Runner`, `Session`, `Stage`, action builder and tests | Host orchestration; do not turn a domain hook into a scheduler change |
| Mocker server/routing behavior | `QaaS.Mocker` | `ServerFactory`, server config, `TransactionStub`, server/controller tests | Transport hosting and request/response boundary; keep processor behavior in Common.Processors |
| Mocker control DTO/channel | `QaaS.Mocker.CommunicationObjects` plus controller/consumer callers | DTO round-trip tests and `CommunicationMethods` | Passive DTOs/helpers only; no I/O, transport, or business behavior |
| User-facing hook/config behavior | owning source repo plus `qaas-docs` inputs | XML comments, `<qaas-docs>` tags, schema generation and docs source | Update the source of generated docs, not rendered `_generated` pages |
| Cross-cutting dependency or architecture change | The project that owns the behavior and its current dependency boundary | Production/test references, `ProjectReference` versus package edges, friendship declarations, and nearest sibling tests | Preserve the DAG; do not add production-to-tests, Framework-to-host, cycles, or shared-Infrastructure shortcuts |

Classification rules:

- `type-a`: an external assembly can add the behavior through a public SDK hook
  and Framework provider discovery.
- `type-b`: adding the behavior requires changing a compiled Framework family or
  its factory/configuration/selection surface, usually with downstream rebuilds.
- `existing-behavior`: the current extension/configuration path already supports
  the requirement; add only the missing hook/config/test/docs piece.
- `not-applicable`: no platform behavior or ownership decision is involved.
- `undetermined`: the source evidence is insufficient or conflicting; stop before
  choosing an owner.

Do not classify by the presence of a factory, switch, builder, or `Common` in a
namespace. Classify by who can add the family without editing and releasing
Framework.

Before moving a type across a boundary, inspect both compile-time references
and runtime contracts. A source diagram is not a dependency proof, and a
successful build does not prove that package consumers, discovery, serialization,
or generated documentation still work.
