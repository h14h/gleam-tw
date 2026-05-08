import io
import tempfile
import unittest
from contextlib import redirect_stderr
from pathlib import Path
from unittest import mock

import scripts.generate_tailwind_modules as gen


class GenerateTailwindModulesTest(unittest.TestCase):
    def test_function_name_for_edge_cases(self):
        self.assertEqual(gen.function_name_for("-mt-1.5"), "negative_mt_1_5")
        self.assertEqual(gen.function_name_for("w-1/2"), "w_1_over_2")
        self.assertEqual(gen.function_name_for("static"), "static_")

    def test_expand_tokens_preserves_order(self):
        token_sets = {"spacing": ["0", "1"], "fractions": ["1/2"]}
        self.assertEqual(
            gen.expand_tokens(
                {"token_sets": ["spacing", "fractions"], "tokens": ["auto"]},
                token_sets,
            ),
            ["0", "1", "1/2", "auto"],
        )
        self.assertEqual(
            gen.expand_tokens(
                {"tokens": ["auto"], "token_sets": ["spacing", "fractions"]},
                token_sets,
            ),
            ["auto", "0", "1", "1/2"],
        )

    def test_expand_tokens_rejects_unknown_set(self):
        with self.assertRaisesRegex(ValueError, "unknown token set: missing"):
            gen.expand_tokens({"token_sets": ["missing"]}, {})

    def test_check_duplicates_reports_generated_name_collision(self):
        with self.assertRaisesRegex(ValueError, "duplicate generated function names"):
            gen.check_duplicates(
                [gen.Utility("w_1_over_2", "w-1/2"), gen.Utility("w_1_over_2", "w-1/2")]
            )

    def test_new_visual_function_name_conversions(self):
        self.assertEqual(gen.function_name_for("-rotate-45"), "negative_rotate_45")
        self.assertEqual(gen.function_name_for("-translate-x-1/2"), "negative_translate_x_1_over_2")
        self.assertEqual(gen.function_name_for("backdrop-blur-3xl"), "backdrop_blur_3xl")
        self.assertEqual(gen.function_name_for("bg-linear-to-tr"), "bg_linear_to_tr")
        self.assertEqual(gen.function_name_for("content-none"), "content_none")

    def test_multiple_marker_blocks_can_be_rendered_independently(self):
        original = "head\n// BEGIN A\nold\n// END A\nmid\n// BEGIN B\nold\n// END B\ntail\n"
        rendered = gen.render_marker_block(
            original,
            Path("module.gleam"),
            Path("manifest-a.json"),
            [gen.Utility("a", "a")],
            "// BEGIN A",
            "// END A",
            "a",
        )
        rendered = gen.render_marker_block(
            rendered,
            Path("module.gleam"),
            Path("manifest-b.json"),
            [gen.Utility("b", "b")],
            "// BEGIN B",
            "// END B",
            "b",
        )
        self.assertIn('custom("a")', rendered)
        self.assertIn('custom("b")', rendered)

    def test_mixed_non_color_and_color_duplicate_detection(self):
        with self.assertRaisesRegex(ValueError, "duplicate generated function names"):
            gen.check_duplicates([gen.Utility("ring_red_500", "ring-red-500")] + [gen.Utility("ring_red_500", "ring-red-500")])

    def test_marker_replacement_requires_one_pair(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "module.gleam"
            path.write_text("// BEGIN\n// BEGIN\n// END\n", encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "expected exactly one generated test marker pair"):
                gen.render_marker_block(
                    path.read_text(encoding="utf-8"),
                    path,
                    Path("manifest.json"),
                    [],
                    "// BEGIN",
                    "// END",
                    "test",
                )

    def test_check_or_write_detects_stale_file(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "out.gleam"
            path.write_text("old", encoding="utf-8")
            stale = []
            gen.check_or_write(path, "new", True, stale)
            self.assertEqual(stale, [path])
            self.assertEqual(path.read_text(encoding="utf-8"), "old")

    def test_main_check_reports_stale_file(self):
        with tempfile.TemporaryDirectory() as directory:
            stale_path = Path(directory) / "out.gleam"
            with mock.patch.object(gen, "run", return_value=[stale_path]), mock.patch.object(
                gen, "ROOT", Path(directory)
            ), redirect_stderr(io.StringIO()):
                self.assertEqual(gen.main(["--check"]), 1)


if __name__ == "__main__":
    unittest.main()
