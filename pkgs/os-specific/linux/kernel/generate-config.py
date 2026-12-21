"""Answer make config prompts using the architecture defaults and Nixpkgs overrides."""

import json
import os
import re
import shlex
import subprocess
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


def answer_prompts(proc, settings, auto_modules, prefer_builtin):
    debug = os.environ.get("DEBUG")
    choices = {}
    previous = None
    line = bytearray()
    while char := proc.stdout.read(1):
        line.extend(char)
        if char == b"\n":
            text = line.decode()
            if debug:
                print(f"GOT: {text}", end="", file=sys.stderr)
            match = re.fullmatch(
                r"\s*>?\s*(\d+)\.\s+.*?\(([A-Za-z0-9_]+)\)(?:\s+\(NEW\))?\s*", text
            )
            if match:
                choices[match[2]] = match[1]
            else:
                choices.clear()
            line.clear()
        elif line.endswith(b"###"):
            text = line.decode()
            line.clear()
            answer = ""
            if match := re.search(r"(.*) \(([A-Za-z0-9_]+)\) \[(.*)\].*###$", text):
                question, name, alternatives = match.groups()
                if (
                    auto_modules
                    and re.fullmatch(r"(\w/)+m/(\w/)*\?", alternatives)
                    and not (prefer_builtin and "Y" in alternatives)
                ):
                    answer = "m"
                if name in settings:
                    answer = settings[name][0]
                if previous == (question, name):
                    sys.exit(f"repeated question: {question}")
                previous = question, name
            elif match := re.search(r"choice\[(.*)\]: ###$", text):
                for name, number in choices.items():
                    if name in settings and settings[name][0] == "y":
                        if answer:
                            sys.exit("conflicting answers!")
                        answer = number
                if "-" not in match[1]:
                    choices.clear()
                    continue
            elif not re.search(r"(.*) \[(.*)\] ###$", text):
                print(
                    f"don't know how to answer this question: {text}", file=sys.stderr
                )
            if debug:
                print(f"QUESTION: {text}, ANSWER: {answer}", file=sys.stderr)
            proc.stdin.write((answer + "\n").encode())
            proc.stdin.flush()
            choices.clear()


def run_config(root, settings):
    command = [
        "make",
        "-C",
        os.environ["SRC"],
        f"O={root}",
        "config",
        "SHELL=bash",
        "ARCH=" + os.environ["ARCH"],
        "CROSS_COMPILE=" + os.environ["CROSS_COMPILE"],
        *shlex.split(os.environ["MAKE_FLAGS"]),
    ]
    with subprocess.Popen(
        command, stdin=subprocess.PIPE, stdout=subprocess.PIPE
    ) as proc:
        answer_prompts(
            proc,
            settings,
            os.environ["AUTO_MODULES"] == "1",
            os.environ["PREFER_BUILTIN"] == "1",
        )


def parse_line(line):
    if match := re.fullmatch(r"CONFIG_([A-Za-z0-9_]+)=(.*)", line):
        return match.groups()
    if match := re.fullmatch(r"# CONFIG_([A-Za-z0-9_]+) is not set", line):
        return match[1], "n"
    return None, None


def check(config, settings, ignore_errors):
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
        if got is None:
            message = f"unused option: {name}"
        elif got != wanted:
            message = (
                f"option not set correctly: {name} (wanted {wanted!r}, got {got!r})"
            )
        else:
            continue
        warning = optional or ignore_errors
        print("warning:" if warning else "error:", message, file=sys.stderr)
        failed |= not warning
    return failed


def main():
    root = Path(os.environ["BUILD_ROOT"])
    settings = read_settings(Path(os.environ["NIX_ATTRS_JSON_FILE"]))
    # The first pass can make additional questions visible in the second.
    run_config(root, settings)
    run_config(root, settings)

    # An empty answer keeps the default. Clear explicitly empty strings
    # after make config, including nonempty architecture defaults.
    path = root / ".config"
    config = path.read_text().splitlines()
    for i, line in enumerate(config):
        name, _ = parse_line(line)
        if line.startswith("CONFIG_") and name in settings and settings[name][0] == "":
            config[i] = f'CONFIG_{name}=""'
    path.write_text("\n".join(config) + "\n")
    return (
        255 if check(config, settings, os.environ["ignoreConfigErrors"] == "1") else 0
    )


if __name__ == "__main__":
    sys.exit(main())
