"""Acceptance checks for P0-REPO-01. Run with unittest discover."""
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


class ScaffoldTests(unittest.TestCase):
    def test_pack_files_land_where_the_structure_document_puts_them(self):
        contract = (ROOT / "api/openapi.yaml").read_text()
        schema = (ROOT / "db/schema.sql").read_text()
        self.assertEqual(len(re.findall(r"^\s+operationId:", contract, re.M)), 87)
        self.assertEqual(len(re.findall(r"^CREATE TABLE\b", schema, re.M | re.I)), 32)
        self.assertEqual(len(list((ROOT / "skills").glob("*/*/SKILL.md"))), 14)
        for group in ("backend", "frontend", "shared"):
            self.assertTrue(list((ROOT / "skills" / group).glob("*/SKILL.md")))
        self.assertGreaterEqual(len(list((ROOT / "docs/engineering-artifacts").glob("*.md"))), 12)

    def test_secrets_and_build_output_are_ignored(self):
        result = subprocess.run(
            ["git", "check-ignore", ".env", "apps/api/.env", "apps/web/node_modules/example"],
            cwd=ROOT, check=True, capture_output=True, text=True,
        )
        self.assertEqual(len(result.stdout.splitlines()), 3)
        for context in (ROOT, ROOT / "apps/api", ROOT / "apps/web"):
            rules = (context / ".dockerignore").read_text().splitlines()
            self.assertIn(".env", rules)
            self.assertIn("**/.env", rules)
        for app in ("api", "web"):
            example = f"apps/{app}/.env.example"
            self.assertTrue((ROOT / example).is_file())
            result = subprocess.run(["git", "check-ignore", "--quiet", example], cwd=ROOT)
            self.assertEqual(result.returncode, 1)

    def test_no_real_secret_is_committed(self):
        with tempfile.TemporaryDirectory() as directory:
            repo = Path(directory)
            shutil.copyfile(ROOT / ".gitignore", repo / ".gitignore")
            app = repo / "apps/api"
            app.mkdir(parents=True)
            (app / ".env").write_text("JWT_SIGNING_KEY=abc\n")
            (app / ".env.example").write_text("JWT_SIGNING_KEY=\n")
            subprocess.run(["git", "init", "--quiet"], cwd=repo, check=True)
            subprocess.run(["git", "add", "-A"], cwd=repo, check=True)
            result = subprocess.run(
                ["git", "status", "--short"], cwd=repo, check=True,
                capture_output=True, text=True,
            )
            self.assertIn("A  apps/api/.env.example", result.stdout.splitlines())
            self.assertNotIn("A  apps/api/.env", result.stdout.splitlines())

    def test_codeowners_routes_the_sensitive_paths_to_the_tech_lead(self):
        rows = (ROOT / ".github/CODEOWNERS").read_text().splitlines()
        owners = {}
        for row in rows:
            if row.strip() and not row.startswith("#"):
                path, *teams = row.split()
                owners[path] = teams
        lead = "@reckonsys/tech-leads"
        self.assertEqual(owners["/api/openapi.yaml"], [
            lead, "@reckonsys/backend", "@reckonsys/frontend",
        ])
        for path in ("/apps/api/app/security/", "/apps/api/migrations/", "/migrations/",
                     "/packages/llm/", "/.github/workflows/**", "/skills/**"):
            self.assertEqual(owners[path], [lead])
