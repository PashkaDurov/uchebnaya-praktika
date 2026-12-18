import tempfile
import unittest
from pathlib import Path
from check_submission import check


class SubmissionTest(unittest.TestCase):
    def test_missing_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            errors = check(Path(tmp))
            self.assertIn("code/project.godot", errors)
            self.assertIn("Нет снимков", errors)

    def test_broken_link(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            (folder / "README.md").write_text("[Code](missing.cs)")
            self.assertIn("README.md → missing.cs", check(folder))
