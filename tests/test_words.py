"""Offline regression tests for the vocabulary conversion helper."""

import importlib.util
from pathlib import Path
import subprocess
import sys
import tempfile
from types import ModuleType
import unittest
from unittest.mock import Mock, patch


HELPER = Path(__file__).resolve().parents[1] / "assets" / "texts" / "words.py"


class TransformToListTests(unittest.TestCase):
    def setUp(self):
        translate = ModuleType("translate")
        self.translator = Mock()
        self.translator.translate.side_effect = lambda word: f"en:{word}"
        translate.Translator = Mock(return_value=self.translator)
        spec = importlib.util.spec_from_file_location("vocab_words_helper", HELPER)
        self.helper = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.helper)
        self.translate_module = translate
        self.translator_factory = translate.Translator

    def transform(self, text):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "words.txt"
            source.write_text(text, encoding="utf-8")
            with patch.dict(sys.modules, {"translate": self.translate_module}):
                return self.helper.transformToList(source)

    def test_blank_input_has_no_words_or_translation_calls(self):
        for text in ("", "\n  \t\n"):
            with self.subTest(text=text):
                self.assertEqual(self.transform(text), ([], []))
        self.translator.translate.assert_not_called()

    def test_standalone_end_marker_stops_import_without_translation(self):
        for ending in ("end", " \tend \ngebrauchen, hat gebraucht\n"):
            with self.subTest(ending=ending):
                self.translator.translate.reset_mock()
                nouns, verbs = self.transform("packen, hat gepackt\n" + ending)
                self.assertEqual(nouns, [])
                self.assertEqual(verbs, [["packen", "hat", "gepackt", "en:packen"]])
                self.translator.translate.assert_called_once_with("packen")

    def test_preserves_all_verbs_and_the_unterminated_last_line(self):
        nouns, verbs = self.transform(
            "\nMädchen\tdas,  -\n\npacken, hat gepackt\nergänzen, hat ergänzt"
        )
        self.assertEqual(nouns, [["Mädchen", "das", "-", "en:Mädchen"]])
        self.assertEqual(
            verbs,
            [
                ["packen", "hat", "gepackt", "en:packen"],
                ["ergänzen", "hat", "ergänzt", "en:ergänzen"],
            ],
        )
        self.translator_factory.assert_called_once_with(from_lang="de", to_lang="en")
        self.assertEqual(
            [args.args for args in self.translator.translate.call_args_list],
            [("Mädchen",), ("packen",), ("ergänzen",)],
        )


class CommandLineTests(unittest.TestCase):
    def run_cli(self, *args):
        # Isolate the interpreter so the optional translator cannot be imported.
        return subprocess.run(
            [sys.executable, "-I", "-S", str(HELPER), *args],
            capture_output=True,
            text=True,
        )

    def test_help_works_without_the_translator(self):
        result = self.run_cli("--help")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("usage:", result.stdout)
        self.assertIn("path", result.stdout)

    def test_missing_path_shows_usage_without_the_translator(self):
        result = self.run_cli()
        self.assertEqual(result.returncode, 2, result.stderr)
        self.assertIn("usage:", result.stderr)
        self.assertIn("path", result.stderr)

    def test_missing_translator_explains_how_to_install_it(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "words.txt"
            source.write_text("Tisch der, Tische\n", encoding="utf-8")
            result = self.run_cli(str(source))
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("python3 -m pip install translate", result.stderr)
        self.assertNotIn("Traceback", result.stderr)
