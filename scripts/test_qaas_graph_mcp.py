from __future__ import annotations

import json
import unittest
from pathlib import Path


ROOT = Path(__file__).parents[1]
MCP_CONFIG = ROOT / ".mcp.json"
GRAPH_SKILL = ROOT / "skills/qaas-knowledge-graph/SKILL.md"
README = ROOT / "README.md"
GRAPH_ENDPOINT = "https://qaas-graph-mcp.smoketeam1502.workers.dev/mcp"
GRAPH_TOOLS = (
    "query_graph",
    "get_node",
    "get_neighbors",
    "get_community",
    "god_nodes",
    "graph_stats",
    "shortest_path",
)


class QaasGraphMcpContractTests(unittest.TestCase):
    def test_plugin_declares_the_remote_qaas_graph_server(self) -> None:
        config = json.loads(MCP_CONFIG.read_text(encoding="utf-8"))

        self.assertEqual(
            config,
            {
                "mcpServers": {
                    "qaas-graph": {
                        "type": "http",
                        "url": GRAPH_ENDPOINT,
                    }
                }
            },
        )

    def test_skill_documents_all_graph_tools_and_traversal_modes(self) -> None:
        skill = GRAPH_SKILL.read_text(encoding="utf-8")

        for tool in GRAPH_TOOLS:
            with self.subTest(tool=tool):
                self.assertIn(tool, skill)
        self.assertIn("BFS", skill)
        self.assertIn("DFS", skill)
        self.assertIn("source provenance", skill)

    def test_skill_has_no_local_graph_querying_guidance(self) -> None:
        documentation = "\n".join(
            path.read_text(encoding="utf-8").casefold()
            for path in (GRAPH_SKILL, README)
        )

        for removed_term in (
            "clone",
            "sparse checkout",
            "cache",
            "graphify",
            "uv",
            "graph.json",
            "pyproject.toml",
            "uv.lock",
            "requirements.txt",
            "pip install",
            "deployment",
        ):
            with self.subTest(term=removed_term):
                self.assertNotIn(removed_term, documentation)

    def test_old_graph_setup_files_are_gone(self) -> None:
        for obsolete in (
            ROOT / "skills/qaas-knowledge-graph/scripts/qaas_graph.py",
            ROOT / "skills/qaas-knowledge-graph/scripts/test_qaas_graph.py",
        ):
            with self.subTest(path=obsolete):
                self.assertFalse(obsolete.exists())


if __name__ == "__main__":
    unittest.main()
