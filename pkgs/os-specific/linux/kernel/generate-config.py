"""Merge Nixpkgs settings into the architecture's *unexpanded* defconfig.

Kconfig calls us after parsing the menu, before reading any user values.
Only the seed and explicit overrides should count as user values. In
particular, writing out defaults here would freeze dependencies too early.
"""

import json
import os
import re
import sys
from pathlib import Path


def read_settings(path):
    data = json.loads(path.read_text())
    settings = {}
    for name, item in data["settings"].items():
        value = item["freeform"] if item["freeform"] is not None else item["tristate"]
        if value is not None:
            settings[name] = (value, item["optional"])

    # Legacy extraConfig and patches override structured settings in order.
    for number, line in enumerate(data["extraConfig"].splitlines(), 1):
        line = line.partition("#")[0].strip()
        if not line:
            continue
        match = re.fullmatch(r"([A-Za-z0-9_]+)(\??)(?:\s+(.*))?", line)
        if not match:
            sys.exit(f"invalid extraConfig line {number}: {line}")
        name, optional, value = match.groups()
        settings[name] = (value or "", bool(optional))

    for name, (value, _) in settings.items():
        if not re.fullmatch(r"[A-Za-z0-9_]+", name) or re.search(r"[\r\n\0]", value):
            sys.exit(f"invalid kernel setting: {name!r} = {value!r}")
    return settings


def read_symbols(lines):
    types = {}
    choices = {}
    transitional = set()
    for line in lines:
        name, kind, choice, *flags = line.split()
        types[name] = kind
        if "transitional" in flags:
            transitional.add(name)
        if choice != "0":
            choices[name] = choice
    return types, choices, transitional


def parse_line(line):
    if match := re.fullmatch(r"CONFIG_([A-Za-z0-9_]+)=(.*)", line):
        return match.groups()
    if match := re.fullmatch(r"# CONFIG_([A-Za-z0-9_]+) is not set", line):
        return match[1], "n"
    return None, None


def merge(seed, settings, types, choices, transitional, auto_modules, prefer_builtin):
    selected = {}
    for name, (value, _) in settings.items():
        if name in choices and value == "y":
            group = choices[name]
            if group in selected:
                sys.exit(f"conflicting choice: {selected[group]} and {name}")
            selected[group] = name

    # With loadable modules disabled, tristates act as booleans. Keep
    # their seed values in that case, just as for ordinary booleans.
    if "MODULES" in settings:
        auto_modules &= settings["MODULES"][0] == "y"
    else:
        auto_modules &= "CONFIG_MODULES=y" in seed

    for line in seed:
        name, value = parse_line(line)
        # Kconfig prefers the last visible choice. Keep the seed as a fallback
        # when the requested member turns out to have unmet dependencies.
        if name in settings:
            continue
        # Leave automatic module selection to Kconfig, which knows whether
        # modules are available and whether a dependency forces a built-in.
        if (
            auto_modules
            and types.get(name) == "tristate"
            and name not in transitional
            and name not in choices
            and not (prefer_builtin and value == "y")
        ):
            continue
        yield line

    for name, (value, _) in settings.items():
        kind = types.get(name)
        if kind is None:
            continue  # Report unknown options together during validation.
        if kind == "string":
            value = '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'
        elif kind == "hex" and re.fullmatch(r"[0-9A-Fa-f]+", value):
            value = "0x" + value
        yield f"CONFIG_{name}={value}"


def check(config, settings, types, transitional, ignore_errors):
    actual = {}
    for line in config:
        name, value = parse_line(line)
        if name in settings:
            if value.startswith('"') and value.endswith('"'):
                value = re.sub(r'\\(["\\])', r"\1", value[1:-1])
            actual[name] = value

    failed = False
    for name, (wanted, optional) in sorted(settings.items()):
        got = actual.get(name)
        # Kconfig omits disabled options when their dependencies are unmet.
        # Still catch misspelled or removed symbols, even for an explicit n.
        if got is None and wanted == "n" and types.get(name) in ("bool", "tristate"):
            continue
        if got == wanted:
            continue
        if (
            types.get(name) == "hex"
            and got is not None
            and re.fullmatch(r"[0-9a-fA-F]+", wanted)
            and got == "0x" + wanted
        ):
            continue
        if name in transitional:
            # Only the replacement can appear in .config. It can also have
            # its own override, so validate the input independently.
            kind = types[name]
            if re.fullmatch(
                {
                    "bool": "[yn]",
                    "tristate": "[ymn]",
                    "integer": "-?(0|[1-9][0-9]*)",
                    "hex": "(0[xX])?[0-9a-fA-F]+",
                    "string": ".*",
                }[kind],
                wanted,
            ):
                continue
            message = f"invalid {kind} for transitional option {name}: {wanted!r}"
        elif got is None:
            reason = "unmet dependencies" if name in types else "unknown symbol"
            message = f"unused option: {name} ({reason}, wanted {wanted!r})"
        else:
            message = (
                f"option not set correctly: {name} (wanted {wanted!r}, got {got!r})"
            )
        warning = optional or ignore_errors
        print("warning:" if warning else "error:", message, file=sys.stderr)
        failed |= not warning
    return failed


def main(mode):
    settings = read_settings(Path(os.environ["NIX_ATTRS_JSON_FILE"]))
    types, choices, transitional = read_symbols(
        Path(".nixpkgs-symbols").read_text().splitlines()
    )
    if mode == "check":
        return check(
            Path(".config").read_text().splitlines(),
            settings,
            types,
            transitional,
            os.environ.get("ignoreConfigErrors") == "1",
        )

    seed = Path(os.environ["NIXPKGS_DEFCONFIG"])
    if not seed.exists():
        seed = Path(os.environ["srctree"]) / seed
    with Path(".nixpkgs-config").open("w") as output:
        for line in merge(
            seed.read_text().splitlines(),
            settings,
            types,
            choices,
            transitional,
            os.environ["AUTO_MODULES"] == "1",
            os.environ["PREFER_BUILTIN"] == "1",
        ):
            print(line, file=output)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
