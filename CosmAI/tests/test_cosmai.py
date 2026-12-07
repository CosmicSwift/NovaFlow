import importlib.util
import unittest
from pathlib import Path

MODULE_PATH = Path(__file__).parents[1] / "python" / "cosmai.py"
SPEC = importlib.util.spec_from_file_location("cosmai", MODULE_PATH)
COSMAI = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(COSMAI)


class CosmAITests(unittest.TestCase):
    def test_supported_language(self):
        self.assertIn("go", COSMAI.SUPPORTED)
        self.assertIn("lua", COSMAI.SUPPORTED)
        self.assertIn("python", COSMAI.SUPPORTED)

    def test_python_generation(self):
        result = COSMAI.generate("parse CSV", "python")
        self.assertEqual(result["language"], "python")
        self.assertIn("def main", result["code"])

    def test_novaflow_generation(self):
        result = COSMAI.generate("hello world", "novaflow")
        self.assertIn("fn main", result["code"])


if __name__ == "__main__":
    unittest.main()
