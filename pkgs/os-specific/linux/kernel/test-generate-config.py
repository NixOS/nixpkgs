"""Run directly with Python, or build linux_latest.tests.generateConfig."""

import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

GENERATOR = Path(
    os.environ.get("NIXPKGS_GENERATOR", Path(__file__).with_name("generate-config.py"))
).resolve()


class GenerateConfig(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.env = dict(
            os.environ,
            NIXPKGS_DEFCONFIG="defconfig",
            NIX_ATTRS_JSON_FILE=str(self.root / "settings.json"),
            AUTO_MODULES="1",
            PREFER_BUILTIN="",
            ignoreConfigErrors="",
        )
        self.settings()
        self.write("defconfig", "")
        self.write(
            ".nixpkgs-symbols",
            """\
DRIVER tristate 0
FIRST bool 1
SECOND bool 1
OTHER bool 2
TEXT string 0
SIZE integer 0
ADDR hex 0
""",
        )

    def write(self, name, text):
        (self.root / name).write_text(text)

    def settings(self, extra="", **values):
        settings = {
            key: {"freeform": value, "optional": False} for key, value in values.items()
        }
        self.write(
            "settings.json", json.dumps({"settings": settings, "extraConfig": extra})
        )

    def run_generator(self, mode, success=True):
        result = subprocess.run(
            [sys.executable, GENERATOR, mode],
            check=False,
            cwd=self.root,
            env=self.env,
            capture_output=True,
            text=True,
        )
        self.assertEqual(result.returncode, 0 if success else 1, result.stderr)
        return result.stderr

    def merge(self):
        self.run_generator("merge")
        return (self.root / ".nixpkgs-config").read_text()

    def test_string_roundtrip(self):
        self.write("defconfig", 'CONFIG_TEXT="-v8"\n')
        for text in ["", ' a # "quote" \\ ', "?", "/sbin/modprobe", "0"]:
            with self.subTest(text=text):
                self.settings(TEXT=text)
                config = self.merge()
                self.assertEqual(config, f"CONFIG_TEXT={json.dumps(text)}\n")
                self.write(".config", config)
                self.run_generator("check")

    def test_validation(self):
        self.settings("DRIVER n\nMISSING n\nOPTIONAL? y\nSIZE 1\nTEXT value\n")
        self.write(".config", 'CONFIG_SIZE=0\nCONFIG_TEXT=""\n')
        errors = self.run_generator("check", success=False)
        self.assertNotIn("DRIVER", errors)
        self.assertIn("error: unused option: MISSING", errors)
        self.assertIn("warning: unused option: OPTIONAL", errors)
        self.assertIn("wanted '1', got '0'", errors)
        self.assertIn("wanted 'value', got ''", errors)
        self.env["ignoreConfigErrors"] = "1"
        self.assertNotIn("error:", self.run_generator("check"))

    def test_legacy_overrides(self):
        self.settings("TEXT one\nTEXT two words # comment\nADDR ff", TEXT="original")
        config = self.merge()
        self.assertEqual(config, 'CONFIG_TEXT="two words"\nCONFIG_ADDR=0xff\n')
        self.write(".config", config)
        self.run_generator("check")
        self.settings("TEXT? ok\nBAD=value")
        self.assertIn("line 2", self.run_generator("merge", success=False))

    def test_choices(self):
        self.write("defconfig", "CONFIG_FIRST=y\nCONFIG_OTHER=y\n")
        self.settings("SECOND y")
        self.assertEqual(
            self.merge(), "CONFIG_FIRST=y\nCONFIG_OTHER=y\nCONFIG_SECOND=y\n"
        )
        self.settings("FIRST y\nSECOND y")
        self.assertIn("FIRST and SECOND", self.run_generator("merge", success=False))

    def test_modules(self):
        seed = "CONFIG_MODULES=y\nCONFIG_DRIVER=y\n"
        self.write("defconfig", seed)
        self.assertEqual(self.merge(), "CONFIG_MODULES=y\n")
        self.env["PREFER_BUILTIN"] = "1"
        self.assertEqual(self.merge(), seed)
        self.env.update(PREFER_BUILTIN="", AUTO_MODULES="")
        self.assertEqual(self.merge(), seed)
        self.env["AUTO_MODULES"] = "1"
        self.settings("DRIVER n")
        self.assertIn("CONFIG_DRIVER=n", self.merge())
        self.settings()
        self.write("defconfig", "CONFIG_DRIVER=y\n")
        self.assertEqual(self.merge(), "CONFIG_DRIVER=y\n")

    def run_kconfig(self, seed):
        self.write("defconfig", "CONFIG_MODULES=y\n" + seed)
        self.conf("--defconfig=defconfig")
        self.run_generator("check")
        return (self.root / ".config").read_text().splitlines()

    def conf(self, mode, **env):
        subprocess.run(
            [Path(os.environ["KCONFIG_CONF"]).resolve(), mode, "Kconfig"],
            cwd=self.root,
            env=self.env | env,
            check=True,
        )

    @unittest.skipUnless("KCONFIG_CONF" in os.environ, "requires patched Kconfig")
    def test_generated_seed(self):
        # MIPS probes board requirements in a separate config before merging fragments.
        self.write(
            "Kconfig",
            """\
config ENABLE
    bool "Enable feature"
config FOLLOW
    bool "Follow feature"
    default ENABLE
""",
        )
        self.settings(ENABLE="y")
        self.write(".config.probe", "")
        self.conf("--olddefconfig", KCONFIG_CONFIG=".config.probe")
        self.assertNotIn("CONFIG_ENABLE=y", (self.root / ".config.probe").read_text())
        self.write(".config", "")
        self.conf("--olddefconfig", KCONFIG_CONFIG=".config")
        self.run_generator("check")
        self.assertIn("CONFIG_FOLLOW=y", (self.root / ".config").read_text())

    @unittest.skipUnless("KCONFIG_CONF" in os.environ, "requires patched Kconfig")
    def test_choice_fallback(self):
        self.write(
            "Kconfig",
            """\
config MODULES
    bool "Modules"
    modules
choice
    prompt "Timer tick handling"
config PERIODIC
    bool "Periodic"
config IDLE
    bool "Tickless idle"
config FULL
    bool "Full dynticks"
    depends on SMP
endchoice
config SMP
    bool "SMP"
""",
        )
        seed = "CONFIG_IDLE=y\n# CONFIG_FULL is not set\n"
        self.settings("FULL? y")
        self.assertIn("CONFIG_IDLE=y", self.run_kconfig(seed))
        self.assertIn("unmet dependencies", self.run_generator("check"))
        self.settings(FULL="y", SMP="y")
        self.assertIn("CONFIG_FULL=y", self.run_kconfig(seed))
        self.settings("FULL? y", IDLE="n")
        self.assertIn("CONFIG_PERIODIC=y", self.run_kconfig(seed))

    @unittest.skipUnless("KCONFIG_CONF" in os.environ, "requires patched Kconfig")
    def test_transitional_module(self):
        if "SYMBOL_TRANS" not in Path("scripts/kconfig/expr.h").read_text():
            self.skipTest("kernel predates transitional symbols")
        # Like DRM_COREBOOTDRM in Linux 7.4, DRIVER depends on an old name.
        self.write(
            "Kconfig",
            """\
config MODULES
    bool "Modules"
    modules
config OLD_NAME
    tristate
    transitional
config NEW_NAME
    tristate "Renamed driver"
    default OLD_NAME
config DRIVER
    tristate "Driver"
    depends on OLD_NAME
config OLD_TEXT
    string
    transitional
config NEW_TEXT
    string "Text"
    default OLD_TEXT
""",
        )
        self.assertNotIn("CONFIG_DRIVER=m", self.run_kconfig(""))
        self.assertIn("CONFIG_DRIVER=m", self.run_kconfig("CONFIG_OLD_NAME=m\n"))
        self.settings("OLD_NAME m", OLD_TEXT="legacy # value")
        config = self.run_kconfig("# CONFIG_OLD_NAME is not set\n")
        self.assertIn("CONFIG_DRIVER=m", config)
        self.assertIn('CONFIG_NEW_TEXT="legacy # value"', config)
        self.assertFalse(any("CONFIG_OLD_" in line for line in config))
        self.settings("OLD_TEXT legacy", OLD_NAME="n", NEW_TEXT="current")
        config = self.run_kconfig("CONFIG_OLD_NAME=m\n")
        self.assertNotIn("CONFIG_DRIVER=m", config)
        self.assertIn("# CONFIG_NEW_NAME is not set", config)
        self.assertIn('CONFIG_NEW_TEXT="current"', config)
        self.settings("OLD_NAME? y")
        self.assertIn("CONFIG_NEW_NAME=y", self.run_kconfig(""))

    def test_invalid_transitional_value(self):
        self.write(".nixpkgs-symbols", "OLD bool 0 transitional\n")
        self.settings("OLD m")
        self.write(".config", "")
        self.assertIn("invalid bool", self.run_generator("check", success=False))

    @unittest.skipUnless("KCONFIG_CONF" in os.environ, "requires patched Kconfig")
    def test_dependent_defaults(self):
        # Like SND_SEQ_UMP and SND_UMP in Linux 7.4. The dependency
        # comes later and only becomes active through autoModules.
        self.write(
            "Kconfig",
            """\
config MODULES
    bool "Modules"
    modules
config FOLLOW_ENABLE
    bool "Follow explicit setting"
    default ENABLE
config FOLLOW
    bool "Follow driver"
    default DRIVER
config DRIVER
    tristate "Driver"
    depends on ENABLE
config ENABLE
    bool "Enable driver"
config TEXT
    string "Text"
    default "not empty"
""",
        )
        self.settings("ENABLE y", TEXT="")
        config = self.run_kconfig("")
        self.assertIn("CONFIG_FOLLOW_ENABLE=y", config)
        self.assertIn("CONFIG_FOLLOW=y", config)
        self.assertIn("CONFIG_DRIVER=m", config)
        self.assertIn('CONFIG_TEXT=""', config)


if __name__ == "__main__":
    unittest.main()
