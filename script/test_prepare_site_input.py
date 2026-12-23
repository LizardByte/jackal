"""Configuration order and opt-in Jackal profiles."""

import runpy
import unittest
from pathlib import Path

root = Path(__file__).resolve().parents[1]
resolve = runpy.run_path(str(root / "script" / "prepare-site-input.py"))["configuration_paths"]


class ConfigurationTests(unittest.TestCase):
    def test_profile_before_site(self):
        self.assertEqual(
            resolve(root / "example", "profile:lizardbyte-community, _config.yml"),
            f"{root / 'profiles/lizardbyte-community.yml'},{root / 'example/_config.yml'}",
        )

    def test_no_implicit_profile(self):
        self.assertEqual(resolve(root / "example", ""), "")

    def test_requires_existing_profile_or_local_file(self):
        for invalid in ("profile:", "profile:unknown", "profile:../example/_config", "../Gemfile"):
            with self.subTest(invalid=invalid), self.assertRaises(SystemExit):
                resolve(root / "example", invalid)


if __name__ == "__main__":
    unittest.main()
