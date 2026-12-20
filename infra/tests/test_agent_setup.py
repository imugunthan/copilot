"""Acceptance checks for P0-REPO-02."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


class AgentSetupTests(unittest.TestCase):
    def test_claude_md_points_to_agents_md(self):
        self.assertEqual((ROOT / "CLAUDE.md").read_text().splitlines(), ["@AGENTS.md"])
        instructions = (ROOT / "AGENTS.md").read_text()
        skills = sorted(path.parent.name for path in (ROOT / "skills").glob("*/*/SKILL.md"))
        self.assertEqual(len(skills), 14)
        for skill in skills:
            self.assertIn(f"`{skill}`", instructions)

    def test_pr_template_has_the_sections_reviewers_check(self):
        template = (ROOT / ".github/pull_request_template.md").read_text()
        self.assertEqual(re.findall(r"^## (.+)$", template, re.M), [
            "What and why", "Task ID and requirements",
            "Tests added (positive, negative, affected flows)", "Contract change",
            "Migration", "Screenshots", "Risks",
        ])

    def test_task_that_needs_a_missing_rule_is_not_guessed(self):
        instructions = (ROOT / "AGENTS.md").read_text()
        policy = instructions.split("## When a rule is missing\n", 1)[1]
        self.assertIn('copilot status <TASK-ID> blocked --note "<the question>"', policy)
        self.assertIn("Do not invent product behaviour", policy)

    def test_local_gate_commands_in_agents_md_match_ci(self):
        instructions = (ROOT / "AGENTS.md").read_text()
        for side in ("backend", "frontend"):
            with self.subTest(side=side):
                gate = re.search(rf"^- {side.title()}: `([^`]+)`$", instructions, re.M)
                self.assertIsNotNone(gate)
                workflow = (ROOT / f".github/workflows/{side}.yml").read_text()
                for command in gate[1].split(" && "):
                    self.assertRegex(workflow, rf"(?m)^\s*(?:(?:- )?run: )?{re.escape(command)}(?:\s|$)")
