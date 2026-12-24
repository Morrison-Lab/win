"""Tests for check-book-sync.py.

Run with `python3 -m unittest discover -s .github/scripts`.
"""
import importlib.util
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("check-book-sync.py")
spec = importlib.util.spec_from_file_location("check_book_sync", SCRIPT)
assert spec is not None and spec.loader is not None, f"cannot load {SCRIPT}"
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class GroupByChapterTest(unittest.TestCase):
    def test_split_chapter_files_share_one_group(self):
        files = [
            Path("chapters/06-graphical-representation.qmd"),
            Path("chapters/07-confounders-adjustment.qmd"),
            Path("chapters/07-confounding.qmd"),
            Path("chapters/08-selection-bias.qmd"),
        ]
        groups = module.group_by_chapter(files)
        self.assertEqual(sorted(groups), [6, 7, 8])
        self.assertEqual(
            [path.name for path in groups[7]],
            ["07-confounders-adjustment.qmd", "07-confounding.qmd"],
        )

    def test_split_chapter_sections_compare_together(self):
        toc = {
            (7, 1): ("The structure of confounding", 91),
            (7, 2): ("Confounding and confounders", 98),
            (8, 1): ("The structure of selection bias", 105),
        }
        notes = {
            (7, 1): module.Note("The Structure of Confounding", 91, 93, False),
            (7, 2): module.Note("Confounding and Confounders", 98, 100, False),
        }
        self.assertEqual(module.compare(7, toc, notes, 400), [])
        self.assertEqual(
            module.compare(7, toc, {(7, 1): notes[(7, 1)]}, 400),
            ["missing  7.2 Confounding and confounders (p. 98)"],
        )


if __name__ == "__main__":
    unittest.main()
