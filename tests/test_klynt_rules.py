import importlib.util
import contextlib
import io
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/klynt-ai-local-rules.py"
spec = importlib.util.spec_from_file_location("rules", SCRIPT)
rules = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rules)


class RuleInstallTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        self.source = self.root / "source"
        for name in rules.NAMES:
            directory = self.source / "bootstrap" / ("goal-team-example/rules" if name.startswith("07-") else "rules")
            directory.mkdir(parents=True, exist_ok=True)
            (directory / name).write_text("# Rule\n\n" + name + "\n", encoding="utf-8")
        (self.source / "bootstrap/rules/README.md").write_text("Never activate this README")
        self.bundle = self.root / "bundle"
        rules.bundle(self.source, self.bundle, "2026.12.12", "fork/2026.12.12")
        self.target = self.root / "profile with spaces" / "rules"

    def test_installs_all_seven_only_and_keeps_metadata_outside_rules(self):
        self.assertEqual(rules.PACKAGE, "klynt-ai-local-rules")
        rules.install(self.bundle, self.target)
        self.assertEqual(sorted(p.name for p in self.target.iterdir()), sorted(rules.NAMES))
        self.assertTrue(all(p.is_symlink() for p in self.target.iterdir()))
        self.assertEqual(rules.status(self.bundle, self.target)["current"], 7)
        self.assertNotEqual(rules.state_path(self.target).parent, self.target)
        self.assertIn("klynt-ai-local-rules", rules.state_path(self.target).name)

    def test_conflict_preflight_preserves_every_file_until_replace(self):
        self.target.mkdir(parents=True)
        changed = self.target / rules.NAMES[2]
        changed.write_text("My customized instruction")
        with self.assertRaisesRegex(ValueError, "--replace"):
            rules.install(self.bundle, self.target)
        self.assertEqual(list(self.target.iterdir()), [changed])
        result = rules.install(self.bundle, self.target, replace=True)
        self.assertEqual((Path(result["backups"]) / changed.name).read_text(), "My customized instruction")
        self.assertEqual(rules.status(self.bundle, self.target)["current"], 7)

    def test_copy_upgrade_replaces_unmodified_copies_only(self):
        rules.install(self.bundle, self.target, copy=True)
        first = self.source / "bootstrap/rules" / rules.NAMES[0]
        first.write_text("# New revision\n")
        rules.bundle(self.source, self.bundle, "2026.12.13", "fork/2026.12.13")
        self.assertEqual(rules.status(self.bundle, self.target)["current"], 6)
        self.assertEqual(rules.status(self.bundle, self.target)["files"][first.name], "outdated")
        result = rules.install(self.bundle, self.target, copy=True)
        self.assertIsNone(result["backups"])
        self.assertEqual((self.target / first.name).read_text(), first.read_text())
        (self.target / first.name).write_text("Local change")
        with self.assertRaisesRegex(ValueError, "--replace"):
            rules.install(self.bundle, self.target, copy=True)

    def test_links_follow_a_homebrew_opt_switch(self):
        opt = self.root / "opt"
        opt.symlink_to(self.bundle, target_is_directory=True)
        rules.install(opt, self.target)
        next_bundle = self.root / "next"
        (self.source / "bootstrap/rules" / rules.NAMES[0]).write_text("# Updated\n")
        rules.bundle(self.source, next_bundle, "2026.12.13", "fork/2026.12.13")
        opt.unlink()
        opt.symlink_to(next_bundle, target_is_directory=True)
        self.assertEqual((self.target / rules.NAMES[0]).read_text(), "# Updated\n")
        self.assertEqual(rules.status(opt, self.target)["current"], 7)

    def test_uninstall_keeps_unrelated_and_locally_edited_files(self):
        rules.install(self.bundle, self.target, copy=True)
        custom = self.target / "my-rule.md"
        custom.write_text("My rule")
        changed = self.target / rules.NAMES[1]
        changed.write_text("Local customization")
        with self.assertRaisesRegex(ValueError, "Preserved"):
            rules.uninstall(self.target)
        self.assertEqual(changed.read_text(), "Local customization")
        self.assertEqual(custom.read_text(), "My rule")

    def test_bundle_tampering_is_rejected_before_install(self):
        (self.bundle / rules.NAMES[0]).write_text("Changed after packaging")
        with self.assertRaisesRegex(ValueError, "integrity"):
            rules.install(self.bundle, self.target)
        self.assertFalse(self.target.exists())

    def test_dry_run_creates_nothing(self):
        result = rules.install(self.bundle, self.target, dry_run=True)
        self.assertTrue(result["dryRun"])
        self.assertFalse(self.target.parent.exists())

    def test_directories_at_rule_paths_are_never_replaced(self):
        (self.target / rules.NAMES[0]).mkdir(parents=True)
        with self.assertRaisesRegex(ValueError, "directory"):
            rules.install(self.bundle, self.target, replace=True)

    def test_identical_existing_rules_can_be_adopted(self):
        self.target.mkdir(parents=True)
        (self.target / rules.NAMES[0]).write_bytes((self.bundle / rules.NAMES[0]).read_bytes())
        rules.install(self.bundle, self.target)
        self.assertEqual(rules.status(self.bundle, self.target)["current"], 7)

    def test_state_cannot_name_an_unrelated_file(self):
        self.target.mkdir(parents=True)
        rules.state_path(self.target).write_text(json.dumps({"package": rules.PACKAGE, "schema": 1, "files": {"../unrelated": {}}}))
        with self.assertRaisesRegex(ValueError, "Invalid"):
            rules.uninstall(self.target)

    def test_replacing_a_foreign_symlink_preserves_its_target_and_backup(self):
        self.target.mkdir(parents=True)
        outside = self.root / "personal-rule.md"
        outside.write_text("Personal rule content")
        (self.target / rules.NAMES[0]).symlink_to(outside)
        result = rules.install(self.bundle, self.target, replace=True)
        self.assertEqual(outside.read_text(), "Personal rule content")
        self.assertEqual((Path(result["backups"]) / rules.NAMES[0]).read_text(), outside.read_text())

    def test_command_uses_the_selected_cline_home(self):
        home = self.root / "second-klynt-profile"
        with patch.dict(os.environ, {"KLYNT_DIR": str(home)}), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rules.main(["--bundle", str(self.bundle), "install", "--copy"]), 0)
        self.assertEqual(len(list((home / "rules").glob("*.md"))), 7)
        self.assertFalse(self.target.exists())


if __name__ == "__main__":
    unittest.main()
