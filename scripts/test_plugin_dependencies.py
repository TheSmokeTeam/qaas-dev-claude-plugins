#!/usr/bin/env python3
"""Contract tests for QaaS's external workflow-provider dependencies."""

from __future__ import annotations

import json
import tomllib
import unittest
from pathlib import Path


ROOT = Path(__file__).parents[1]
PLUGIN = ROOT / ".claude-plugin" / "plugin.json"
MARKETPLACE = ROOT / ".claude-plugin" / "marketplace.json"
PORTABLE = ROOT / "plugin.json"
CODEX = ROOT / ".codex-plugin" / "plugin.json"
CODEX_MARKETPLACE = ROOT / ".agents" / "plugins" / "marketplace.json"
CODEX_AGENTS = {
    name: ROOT / f".codex/agents/{name}.toml"
    for name in ("qaas-plan-reviewer", "qaas-verifier")
}

QAAS_VERSION = "0.8.0"
PROVIDERS = {
    "mattpocock-skills": {
        "repo": "mattpocock/skills",
        "sha": "4ae2317ddb22b046e26455e4f9c9b3aaaf62212d",
        "version": "1.3.2",
    },
    "ponytail": {
        "repo": "DietrichGebert/ponytail",
        "sha": "96608e078b2d5ea607c5c3b8b5a54d1c1fba6846",
        "version": "5.3.3",
    },
}


class PluginDependencyContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.plugin = json.loads(PLUGIN.read_text(encoding="utf-8"))
        cls.marketplace = json.loads(MARKETPLACE.read_text(encoding="utf-8"))
        cls.portable = json.loads(PORTABLE.read_text(encoding="utf-8"))
        cls.codex = json.loads(CODEX.read_text(encoding="utf-8"))
        cls.codex_marketplace = json.loads(CODEX_MARKETPLACE.read_text(encoding="utf-8"))
        cls.entries = {
            entry["name"]: entry for entry in cls.marketplace["plugins"]
        }

    def test_qaas_versions_match_080(self) -> None:
        self.assertEqual(self.plugin["version"], QAAS_VERSION)
        self.assertEqual(self.marketplace["metadata"]["version"], QAAS_VERSION)
        self.assertEqual(self.entries["qaas-platform-dev"]["version"], QAAS_VERSION)

    def test_root_declares_only_bare_same_marketplace_dependencies(self) -> None:
        self.assertEqual(self.plugin.get("dependencies"), list(PROVIDERS))

    def test_portable_and_codex_manifests_match_claude_identity(self) -> None:
        for manifest in (self.portable, self.codex):
            self.assertEqual(manifest["name"], "qaas-platform-dev")
            self.assertEqual(manifest["version"], QAAS_VERSION)
        self.assertEqual(
            self.portable["$schema"],
            "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json",
        )
        self.assertEqual(self.codex["skills"], "./skills/")
        self.assertEqual(self.codex["mcpServers"], "./.mcp.json")

    def test_codex_marketplace_exposes_pinned_workflow_providers(self) -> None:
        entries = {
            entry["name"]: entry for entry in self.codex_marketplace["plugins"]
        }
        self.assertEqual(
            set(entries), {"qaas-platform-dev", *PROVIDERS}
        )
        for name, entry in entries.items():
            self.assertEqual(entry["policy"]["installation"], "AVAILABLE")
            self.assertEqual(entry["policy"]["authentication"], "ON_INSTALL")
            self.assertEqual(entry["source"]["source"], "url")
            self.assertIn("ref", entry["source"])

    def test_json_metadata_has_no_monorepo_value(self) -> None:
        for manifest in (self.plugin, self.marketplace, self.portable, self.codex, self.codex_marketplace):
            serialized = json.dumps(manifest).lower()
            self.assertNotIn("monorepo", serialized)

    def test_codex_custom_agents_use_native_definitions_without_duplication(self) -> None:
        for name, path in CODEX_AGENTS.items():
            with self.subTest(agent=name):
                self.assertTrue(path.is_file())
                agent = tomllib.loads(path.read_text(encoding="utf-8"))
                self.assertEqual(agent["name"], name)
                self.assertTrue(agent["description"])
                instructions = agent["developer_instructions"]
                self.assertIn(f"agents/{name}.md", instructions)
                self.assertNotIn("skills/qaas-plan-reviewer", instructions)
                self.assertNotIn("skills/qaas-verifier", instructions)

    def test_marketplace_pins_exact_upstream_sources(self) -> None:
        self.assertEqual(set(self.entries), {"qaas-platform-dev", *PROVIDERS})
        for name, expected in PROVIDERS.items():
            entry = self.entries[name]
            self.assertEqual(entry["version"], expected["version"])
            self.assertEqual(entry["source"], {
                "source": "github",
                "repo": expected["repo"],
                "sha": expected["sha"],
            })

    def test_provider_code_is_not_vendored(self) -> None:
        unexpected = [
            path
            for path in ROOT.rglob("*")
            if path.is_file()
            and any(part in {"mattpocock-skills", "ponytail"} for part in path.parts)
        ]
        self.assertEqual(unexpected, [])


if __name__ == "__main__":
    unittest.main()
