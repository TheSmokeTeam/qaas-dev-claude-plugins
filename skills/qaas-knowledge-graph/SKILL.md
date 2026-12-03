---
name: qaas-knowledge-graph
description: >-
  Query the QaaS ecosystem knowledge graph through the plugin-provided
  qaas-graph MCP server. Use for QaaS architecture, dependency, call-flow,
  ownership, impact, path, or relationship questions.
---

# Query the QaaS Knowledge Graph

Use the plugin-provided `qaas-graph` MCP server as the only graph source. It is
a read-only remote service at:

`https://qaas-graph-mcp.smoketeam1502.workers.dev/mcp`

No credentials or local graph setup are required.

## Query workflow

1. Use `query_graph` for relationship questions:
   - choose `BFS` for broad architecture and dependency context;
   - choose `DFS` when tracing a specific call or dependency path.
2. Use the focused tools when the question calls for them:
   - `get_node` for a node's details and source provenance;
   - `get_neighbors` for direct incoming and outgoing relationships;
   - `shortest_path` for the relationship path between two concepts;
   - `get_community` for the nodes in a graph community;
   - `god_nodes` for highly connected core concepts;
   - `graph_stats` for graph size and provenance metadata.
3. Answer only from returned graph nodes, edges, and provenance. Cite concrete
   evidence as `repo/source_file:source_location`.
4. If the MCP server is unavailable or a query fails, report that failure and
   stop. Do not substitute an unverified local graph or an inferred relationship.

## Hard boundaries

- Do not scan QaaS repositories to answer a graph relationship question.
- Do not mutate graph data or use the graph service to write source changes.
- State when the graph does not contain enough evidence; never invent a
  relationship.
