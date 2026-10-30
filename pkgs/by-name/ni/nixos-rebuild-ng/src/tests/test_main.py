import logging
import os
import textwrap
import uuid
from pathlib import Path
from subprocess import PIPE, CompletedProcess
from typing import Any
from unittest.mock import ANY, Mock, call, patch

import pytest

import nixos_rebuild as nr
import nixos_rebuild.tmpdir

from .helpers import get_qualified_name

DEFAULT_RUN_KWARGS = {
    "env": ANY,
    "input": None,
    "text": True,
    "errors": "surrogateescape",
}


def test_parse_args_elevate() -> None:
    r, _ = nr.parse_args(["nixos-rebuild", "switch"])
    assert r.elevator is nr.elevate.NO_ELEVATOR

    r, _ = nr.parse_args(["nixos-rebuild", "switch", "--elevate=sudo"])
    assert isinstance(r.elevator, nr.elevate.SudoElevator)

    r, _ = nr.parse_args(["nixos-rebuild", "switch", "--elevate=run0"])
    assert isinstance(r.elevator, nr.elevate.Run0Elevator)

    # back-compat aliases
    for flag in ("--sudo", "--use-remote-sudo"):
        r, _ = nr.parse_args(["nixos-rebuild", "switch", flag])
        assert isinstance(r.elevator, nr.elevate.SudoElevator)

    r, _ = nr.parse_args(["nixos-rebuild", "switch", "--ask-sudo-password"])
    assert isinstance(r.elevator, nr.elevate.SudoElevator)
    assert r.ask_elevate_password

    # -S without --elevate implies sudo
    r, _ = nr.parse_args(["nixos-rebuild", "switch", "-S"])
    assert isinstance(r.elevator, nr.elevate.SudoElevator)

    # explicit --elevate wins over the --sudo alias
    r, _ = nr.parse_args(["nixos-rebuild", "switch", "--elevate=none", "--sudo"])
    assert isinstance(r.elevator, nr.elevate.NoElevator)

    with pytest.raises(SystemExit):
        nr.parse_args(["nixos-rebuild", "switch", "--elevate=doas"])


def test_parse_args() -> None:
    with pytest.raises(SystemExit) as e:
        nr.parse_args(["nixos-rebuild", "unknown-action"])
    assert e.value.code == 2

    with pytest.raises(SystemExit) as e:
        nr.parse_args(["nixos-rebuild", "test", "--flake", "--file", "abc"])
    assert e.value.code == 2

    with pytest.raises(SystemExit) as e:
        nr.parse_args(["nixos-rebuild", "edit", "--attr", "attr"])
    assert e.value.code == 2

    # --store-path validation tests
    with pytest.raises(SystemExit) as e:
        nr.parse_args(
            ["nixos-rebuild", "switch", "--store-path", "/nix/store/foo", "--rollback"]
        )
    assert e.value.code == 2

    with pytest.raises(SystemExit) as e:
        nr.parse_args(
            ["nixos-rebuild", "switch", "--store-path", "/nix/store/foo", "--flake"]
        )
    assert e.value.code == 2

    with pytest.raises(SystemExit) as e:
        nr.parse_args(["nixos-rebuild", "build", "--store-path", "/nix/store/foo"])
    assert e.value.code == 2

    # --store-path should disable flake auto-detection
    r_store_path, _ = nr.parse_args(
        ["nixos-rebuild", "switch", "--store-path", "/nix/store/foo"]
    )
    assert r_store_path.flake is False
    assert r_store_path.store_path == "/nix/store/foo"

    # --file and --attr should disable flake auto-detection
    r_file, _ = nr.parse_args(["nixos-rebuild", "switch", "--file", "foo.nix"])
    assert r_file.flake is False
    assert r_file.file == "foo.nix"

    r_attr, _ = nr.parse_args(["nixos-rebuild", "switch", "--attr", "bar"])
    assert r_attr.flake is False
    assert r_attr.attr == "bar"

    r_file_attr, _ = nr.parse_args(
        ["nixos-rebuild", "switch", "--file", "foo.nix", "--attr", "bar"]
    )
    assert r_file_attr.flake is False
    assert r_file_attr.file == "foo.nix"
    assert r_file_attr.attr == "bar"

    r1, g1 = nr.parse_args(
        [
            "nixos-rebuild",
            "switch",
            "--install-grub",
            "--flake",
            "/etc/nixos",
            "--option",
            "foo1",
            "bar1",
            "--option",
            "foo2",
            "bar2",
            "--override-input",
            "override1",
            "input1",
            "--override-input",
            "override2",
            "input2",
            "--update-input",
            "input1",
            "--update-input",
            "input2",
        ]
    )
    assert nr.logger.level == logging.INFO
    assert r1.flake == "/etc/nixos"
    assert r1.install_bootloader is True
    assert r1.install_grub is True
    assert r1.profile_name == "system"
    assert r1.action == "switch"
    assert nr.utils.dict_to_flags(g1.common_flags) == [
        "--option",
        "foo1",
        "bar1",
        "--option",
        "foo2",
        "bar2",
    ]
    # flake_eval_flags contains only eval-specific flags
    assert nr.utils.dict_to_flags(g1.flake_eval_flags) == [
        "--update-input",
        "input1",
        "--update-input",
        "input2",
        "--override-input",
        "override1",
        "input1",
        "--override-input",
        "override2",
        "input2",
    ]
    # flake_build_flags contains common build flags (for remote builds)
    assert nr.utils.dict_to_flags(g1.flake_build_flags) == [
        "--option",
        "foo1",
        "bar1",
        "--option",
        "foo2",
        "bar2",
    ]

    r2, g2 = nr.parse_args(
        [
            "nixos-rebuild",
            "dry-run",
            "--flake",
            "--no-flake",
            "-f",
            "foo",
            "--attr",
            "bar",
            "-I",
            "include1",
            "-I",
            "include2",
            "-vvv",
            "--quiet",
            "--quiet",
        ]
    )
    assert nr.logger.level == logging.DEBUG
    assert r2.v == 3
    assert r2.flake is False
    assert r2.action == "dry-build"
    assert r2.file == "foo"
    assert r2.attr == "bar"
    assert nr.utils.dict_to_flags(g2.common_flags) == [
        "-vvv",
        "--quiet",
        "--quiet",
    ]
    assert nr.utils.dict_to_flags(g2.build_flags) == [
        "-vvv",
        "--quiet",
        "--quiet",
        "--include",
        "include1",
        "--include",
        "include2",
    ]


@patch.dict(
    os.environ,
    {"NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM": "1"},
    clear=True,
)
@patch("subprocess.run", autospec=True)
def test_execute_nix_boot(mock_run: Mock, tmp_path: Path) -> None:
    nixpkgs_path = tmp_path / "nixpkgs"
    (nixpkgs_path / ".git").mkdir(parents=True)
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix-instantiate":
            return CompletedProcess([], 0, str(nixpkgs_path))
        elif args[0] == "git" and "rev-parse" in args:
            return CompletedProcess([], 0, "nixpkgs-rev")
        elif args[0] == "nix-build":
            return CompletedProcess([], 0, str(config_path))
        elif "systemd-run" in args and "--version" in args:
            return CompletedProcess([], 0, "systemd 261 (261.2)")
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(["nixos-rebuild", "boot", "--no-flake", "-vvv", "--no-reexec"])

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            capture_output=True,
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "<nixos-system>",
                "--attr",
                "pkgs.path",
                "-vvv",
            ],
            capture_output=True,
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["git", "-C", nixpkgs_path, "rev-parse", "--short", "HEAD"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["git", "-C", nixpkgs_path, "diff", "--quiet"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-build",
                "<nixos-system>",
                "--attr",
                "config.system.build.toplevel",
                "--argstr",
                "nixosVersionSuffix",
                ".git.nixpkgs-rev",
                "--no-out-link",
                "-vvv",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-env",
                "-p",
                Path("/nix/var/nix/profiles/system"),
                "--set",
                config_path,
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["test", "-d", "/run/systemd/system"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["systemd-run", "--version"],
            check=True,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                *nr.nix.SWITCH_TO_CONFIGURATION_CMD_PREFIX,
                "--wait",
                "--verbose",
                "--output=cat",
                config_path / "bin/switch-to-configuration",
                "boot",
            ],
            check=True,
            stdout=ANY,
            **(
                DEFAULT_RUN_KWARGS
                | {
                    "env": {
                        "NIXOS_INSTALL_BOOTLOADER": "0",
                    }
                }
            ),
        ),
    ]


# https://github.com/NixOS/nixpkgs/issues/437872
@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
def test_execute_nix_build(mock_run: Mock, tmp_path: Path) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        return CompletedProcess([], 0, str(config_path))

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "build",
            "--flake",
            "/path/to/config#hostname",
            "--no-build-output",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "build",
                "--print-out-paths",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.toplevel',
                "--no-link",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
def test_execute_nix_build_vm(mock_run: Mock, tmp_path: Path) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix-build":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "build-vm",
            "--no-flake",
            "-I",
            "nixos-config=./configuration.nix",
            "-I",
            "nixpkgs=$HOME/.nix-defexpr/channels/pinned_nixpkgs",
            "--no-reexec",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "<nixpkgs/nixos>",
                "--attr",
                "pkgs.path",
                "--include",
                "nixos-config=./configuration.nix",
                "--include",
                "nixpkgs=$HOME/.nix-defexpr/channels/pinned_nixpkgs",
            ],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-build",
                "<nixpkgs/nixos>",
                "--attr",
                "config.system.build.vm",
                "--include",
                "nixos-config=./configuration.nix",
                "--include",
                "nixpkgs=$HOME/.nix-defexpr/channels/pinned_nixpkgs",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
def test_execute_nix_build_vm_with_bootloader_and_specialisation(
    mock_run: Mock, tmp_path: Path
) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix-build":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "build-vm-with-bootloader",
            "--specialisation",
            "custom-specialisation",
            "--no-flake",
            "--no-reexec",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "<nixpkgs/nixos>",
                "--attr",
                "pkgs.path",
            ],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-build",
                "<nixpkgs/nixos>",
                "--attr",
                "config.specialisation.custom-specialisation.configuration.system.build.vmWithBootLoader",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
def test_execute_nix_build_image(mock_run: Mock, tmp_path: Path) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix-instantiate" and "--expr" in args:
            return CompletedProcess(
                [],
                0,
                '"nixos-image-azure-25.05.20250102.6df2492-x86_64-linux.vhd"',
            )
        elif args[0] == "nix-build":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "build-image",
            "--image-variant",
            "azure",
            "--no-flake",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "--json",
                "--expr",
                "\nlet\n  value = import <nixpkgs/nixos>;\n  set = if builtins.isFunction value then value {} else value;\nin\n  builtins.attrNames set.config.system.build.images\n",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "<nixpkgs/nixos>",
                "--attr",
                "pkgs.path",
            ],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-build",
                "<nixpkgs/nixos>",
                "--attr",
                "config.system.build.images.azure",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "--json",
                "--expr",
                "\nlet\n  value = import <nixpkgs/nixos>;\n  set = if builtins.isFunction value then value {} else value;\nin\n  set.config.system.build.images.azure.passthru.filePath\n",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
def test_execute_nix_build_image_and_specialisation(
    mock_run: Mock,
    tmp_path: Path,
) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix-instantiate" and "--expr" in args:
            return CompletedProcess(
                [],
                0,
                '"nixos-image-azure-25.05.20250102.6df2492-x86_64-linux.vhd"',
            )
        elif args[0] == "nix-build":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "build-image",
            "--image-variant",
            "azure",
            "--no-flake",
            "--specialisation",
            "custom-specialisation",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "--json",
                "--expr",
                "\nlet\n  value = import <nixpkgs/nixos>;\n  set = if builtins.isFunction value then value {} else value;\nin\n  builtins.attrNames set.config.specialisation.custom-specialisation.configuration.system.build.images\n",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "<nixpkgs/nixos>",
                "--attr",
                "pkgs.path",
            ],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-build",
                "<nixpkgs/nixos>",
                "--attr",
                "config.specialisation.custom-specialisation.configuration.system.build.images.azure",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "--json",
                "--expr",
                "\nlet\n  value = import <nixpkgs/nixos>;\n  set = if builtins.isFunction value then value {} else value;\nin\n  set.config.specialisation.custom-specialisation.configuration.system.build.images.azure.passthru.filePath\n",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
def test_execute_nix_build_image_flake(mock_run: Mock, tmp_path: Path) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix" and "eval" in args:
            return CompletedProcess(
                [],
                0,
                '"nixos-image-azure-25.05.20250102.6df2492-x86_64-linux.vhd"',
            )
        elif args[0] == "nix":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "build-image",
            "--image-variant",
            "azure",
            "--flake",
            "/path/to/config#hostname",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "eval",
                "--json",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.images',
                "--apply",
                "builtins.attrNames",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "build",
                "--print-out-paths",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.images.azure',
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "eval",
                "--json",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.images.azure.passthru.filePath',
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
def test_execute_nix_build_image_flake_and_specialisation(
    mock_run: Mock, tmp_path: Path
) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix" and "eval" in args:
            return CompletedProcess(
                [],
                0,
                '"nixos-image-azure-25.05.20250102.6df2492-x86_64-linux.vhd"',
            )
        elif args[0] == "nix":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "build-image",
            "--image-variant",
            "azure",
            "--flake",
            "/path/to/config#hostname",
            "--specialisation",
            "custom-specialisation",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "eval",
                "--json",
                '/path/to/config#nixosConfigurations."hostname".config.specialisation.custom-specialisation.configuration.system.build.images',
                "--apply",
                "builtins.attrNames",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "build",
                "--print-out-paths",
                '/path/to/config#nixosConfigurations."hostname".config.specialisation.custom-specialisation.configuration.system.build.images.azure',
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "eval",
                "--json",
                '/path/to/config#nixosConfigurations."hostname".config.specialisation.custom-specialisation.configuration.system.build.images.azure.passthru.filePath',
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(
    os.environ,
    {"NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM": "1"},
    clear=True,
)
@patch("subprocess.run", autospec=True)
def test_execute_nix_switch_flake(mock_run: Mock, tmp_path: Path) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        elif "systemd-run" in args and "--version" in args:
            return CompletedProcess([], 0, "systemd 258 (258.2)")
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "switch",
            "--flake",
            "/path/to/config#hostname",
            "--install-bootloader",
            "--sudo",
            "--verbose",
            "--no-reexec",
            # https://github.com/NixOS/nixpkgs/issues/374050
            "--option",
            "narinfo-cache-negative-ttl",
            "1200",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "build",
                "--print-out-paths",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.toplevel',
                "--no-link",
                "-v",
                "--option",
                "narinfo-cache-negative-ttl",
                "1200",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "sudo",
                "nix-env",
                "-p",
                Path("/nix/var/nix/profiles/system"),
                "--set",
                config_path,
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["test", "-d", "/run/systemd/system"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["systemd-run", "--version"],
            check=True,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "sudo",
                "env",
                "-i",
                "NIXOS_INSTALL_BOOTLOADER=1",
                *nr.nix.SWITCH_TO_CONFIGURATION_CMD_PREFIX,
                "--pipe",
                config_path / "bin/switch-to-configuration",
                "switch",
            ],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(
    os.environ,
    {"NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM": "1"},
    clear=True,
)
@patch("subprocess.run", autospec=True)
@patch("uuid.uuid4", autospec=True)
@patch(get_qualified_name(nr.services.cleanup_ssh), autospec=True)
def test_execute_nix_switch_build_target_host_custom_profile(
    mock_cleanup_ssh: Mock,
    mock_uuid4: Mock,
    mock_run: Mock,
    tmp_path: Path,
) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate" and (
            "--find-file" in args or "--eval" in args
        ):
            return CompletedProcess([], 1)
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "ssh" and "nix-store" in args:
            return CompletedProcess([], 0, "/tmp/tmpdir/config")
        elif args[0] == "ssh" and "mktemp" in args:
            return CompletedProcess([], 0, "/tmp/tmpdir")
        elif args[0] == "ssh" and "readlink" in args:
            return CompletedProcess([], 0, str(config_path))
        elif "systemd-run" in args and "--version" in args:
            return CompletedProcess([], 0, "systemd 258 (258.2)")
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect
    mock_uuid4.return_value = uuid.UUID(int=0)

    nr.execute(
        [
            "nixos-rebuild",
            "switch",
            "--no-flake",
            "--sudo",
            "--build-host",
            "user@build-host",
            "--target-host",
            "user@target-host",
            "--no-reexec",
            # https://github.com/NixOS/nixpkgs/issues/381457
            "-I",
            "nixos-config=./configuration.nix",
            "-I",
            "nixpkgs=$HOME/.nix-defexpr/channels/pinned_nixpkgs",
            "--profile-name",
            "custom-profile",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            capture_output=True,
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                "<nixpkgs/nixos>",
                "--attr",
                "pkgs.path",
                "--include",
                "nixos-config=./configuration.nix",
                "--include",
                "nixpkgs=$HOME/.nix-defexpr/channels/pinned_nixpkgs",
            ],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-instantiate",
                "<nixpkgs/nixos>",
                "--attr",
                "config.system.build.toplevel",
                "--add-root",
                nr.tmpdir.TMPDIR_PATH / "00000000000000000000000000000000",
                "--include",
                "nixos-config=./configuration.nix",
                "--include",
                "nixpkgs=$HOME/.nix-defexpr/channels/pinned_nixpkgs",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["nix-copy-closure", "--to", "user@build-host", config_path],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@build-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "mktemp",
                "-d",
                "-t",
                "nixos-rebuild.XXXXX",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@build-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "nix-store",
                "--realise",
                str(config_path),
                "--add-root",
                "/tmp/tmpdir/00000000000000000000000000000000",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@build-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "readlink",
                "-f",
                "/tmp/tmpdir/config",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@build-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "rm",
                "-rf",
                "/tmp/tmpdir",
            ],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "copy",
                "--from",
                "ssh://user@build-host",
                "--to",
                "ssh://user@target-host",
                config_path,
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@target-host",
                "--",
                "sudo",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "mkdir",
                "-p",
                "/nix/var/nix/profiles/system-profiles",
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@target-host",
                "--",
                "sudo",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "nix-env",
                "-p",
                "/nix/var/nix/profiles/system-profiles/custom-profile",
                "--set",
                str(config_path),
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@target-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "test",
                "-d",
                "/run/systemd/system",
            ],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@target-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "systemd-run",
                "--version",
            ],
            check=True,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@target-host",
                "--",
                "sudo",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" LOCALE_ARCHIVE="${LOCALE_ARCHIVE-}" NIXOS_NO_CHECK="${NIXOS_NO_CHECK-}" NIXOS_INSTALL_BOOTLOADER=0 "$@"'""",
                "sh",
                *nr.nix.SWITCH_TO_CONFIGURATION_CMD_PREFIX,
                "--pipe",
                str(config_path / "bin/switch-to-configuration"),
                "switch",
            ],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(
    os.environ,
    {"NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM": "1"},
    clear=True,
)
@patch("subprocess.run", autospec=True)
@patch(get_qualified_name(nr.services.cleanup_ssh), autospec=True)
def test_execute_nix_switch_flake_target_host(
    mock_cleanup_ssh: Mock,
    mock_run: Mock,
    tmp_path: Path,
) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        elif "systemd-run" in args and "--version" in args:
            return CompletedProcess([], 0, "systemd 258 (258.2)")
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "switch",
            "--flake",
            "/path/to/config#hostname",
            "--use-remote-sudo",
            "--target-host",
            "user@localhost",
            "--no-reexec",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "build",
                "--print-out-paths",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.toplevel',
                "--no-link",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["nix-copy-closure", "--to", "user@localhost", config_path],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@localhost",
                "--",
                "sudo",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "nix-env",
                "-p",
                "/nix/var/nix/profiles/system",
                "--set",
                str(config_path),
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@localhost",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "test",
                "-d",
                "/run/systemd/system",
            ],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@localhost",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "systemd-run",
                "--version",
            ],
            check=True,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@localhost",
                "--",
                "sudo",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" LOCALE_ARCHIVE="${LOCALE_ARCHIVE-}" NIXOS_NO_CHECK="${NIXOS_NO_CHECK-}" NIXOS_INSTALL_BOOTLOADER=0 "$@"'""",
                "sh",
                *nr.nix.SWITCH_TO_CONFIGURATION_CMD_PREFIX,
                "--pipe",
                str(config_path / "bin/switch-to-configuration"),
                "switch",
            ],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(
    os.environ,
    {"NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM": "1"},
    clear=True,
)
@patch("subprocess.run", autospec=True)
@patch(get_qualified_name(nr.services.cleanup_ssh), autospec=True)
def test_execute_nix_switch_flake_build_host(
    mock_cleanup_ssh: Mock,
    mock_run: Mock,
    tmp_path: Path,
) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if (args[0] == "nix" and "eval" in args) or (
            args[0] == "ssh" and "nix" in args
        ):
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate":
            return CompletedProcess([], 1)
        elif "systemd-run" in args and "--version" in args:
            return CompletedProcess([], 0, "systemd 258 (258.2)")
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "switch",
            "--flake",
            "/path/to/config#hostname",
            "--build-host",
            "user@localhost",
            "--no-reexec",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "eval",
                "--raw",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.toplevel.drvPath',
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["nix-copy-closure", "--to", "user@localhost", config_path],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@localhost",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "nix",
                "--extra-experimental-features",
                "'nix-command flakes'",
                "build",
                f"'{config_path}^*'",
                "--print-out-paths",
                "--no-link",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-copy-closure",
                "--from",
                "user@localhost",
                config_path,
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-env",
                "-p",
                Path("/nix/var/nix/profiles/system"),
                "--set",
                config_path,
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["test", "-d", "/run/systemd/system"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["systemd-run", "--version"],
            check=True,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                *nr.nix.SWITCH_TO_CONFIGURATION_CMD_PREFIX,
                "--pipe",
                config_path / "bin/switch-to-configuration",
                "switch",
            ],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch("subprocess.run", autospec=True)
def test_execute_switch_rollback(mock_run: Mock) -> None:
    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix-instantiate" or args[0] == "test":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        [
            "nixos-rebuild",
            "switch",
            "--rollback",
            "--install-bootloader",
            "--no-reexec",
            "--no-flake",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            capture_output=True,
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-env",
                "--rollback",
                "-p",
                Path("/nix/var/nix/profiles/system"),
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["test", "-d", "/run/systemd/system"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                Path("/nix/var/nix/profiles/system/bin/switch-to-configuration"),
                "switch",
            ],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch("subprocess.run", autospec=True)
def test_execute_build(mock_run: Mock, tmp_path: Path) -> None:
    nixpkgs_path = tmp_path / "nixpkgs"
    (nixpkgs_path / ".git").mkdir(parents=True)
    config_path = tmp_path / "test"
    config_path.touch()
    system_file = tmp_path / "system.nix"
    mock_run.side_effect = [
        # nix-instantiate --eval ... --attr machine.pkgs.path
        CompletedProcess([], 0, str(nixpkgs_path)),
        # git rev-parse --short HEAD
        CompletedProcess([], 0, "0f7c82403fd6\n"),
        # git diff --quiet
        CompletedProcess([], 1),
        # nix-build
        CompletedProcess([], 0, str(config_path)),
    ]

    nr.execute(
        [
            "nixos-rebuild",
            "build",
            "--no-flake",
            "--no-reexec",
            "--file",
            str(system_file),
            "--attr",
            "machine",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            [
                "nix-instantiate",
                "--eval",
                "--strict",
                system_file,
                "--attr",
                "machine.pkgs.path",
            ],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["git", "-C", nixpkgs_path, "rev-parse", "--short", "HEAD"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["git", "-C", nixpkgs_path, "diff", "--quiet"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-build",
                system_file,
                "--attr",
                "machine.config.system.build.toplevel",
                "--argstr",
                "nixosVersionSuffix",
                ".git.0f7c82403fd6M",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch("subprocess.run", autospec=True)
def test_execute_build_dry_run_build_and_target_remote(
    mock_run: Mock, tmp_path: Path
) -> None:
    config_path = tmp_path / "test"
    config_path.touch()
    mock_run.side_effect = [
        # nix-instantiate --find-file nixos-system
        CompletedProcess([], 1),
        CompletedProcess([], 0, str(config_path)),
        CompletedProcess([], 0),
        CompletedProcess([], 0, str(config_path)),
    ]

    nr.execute(
        [
            "nixos-rebuild",
            "dry-build",
            "--flake",
            "/path/to/config#hostname",
            "--build-host",
            "user@build-host",
            "--target-host",
            "user@target-host",
        ]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            capture_output=True,
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "eval",
                "--raw",
                '/path/to/config#nixosConfigurations."hostname".config.system.build.toplevel.drvPath',
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["nix-copy-closure", "--to", "user@build-host", config_path],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@build-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "nix",
                "--extra-experimental-features",
                "'nix-command flakes'",
                "build",
                f"'{config_path}^*'",
                "--print-out-paths",
                "--dry-run",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch("subprocess.run", autospec=True)
def test_execute_test_flake(mock_run: Mock, tmp_path: Path) -> None:
    config_path = tmp_path / "test"
    config_path.touch()

    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix":
            return CompletedProcess([], 0, str(config_path))
        elif args[0] == "nix-instantiate" or args[0] == "test":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        ["nixos-rebuild", "test", "--flake", "github:user/repo#hostname", "--no-reexec"]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            capture_output=True,
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix",
                "--extra-experimental-features",
                "nix-command flakes",
                "build",
                "--print-out-paths",
                'github:user/repo#nixosConfigurations."hostname".config.system.build.toplevel',
                "--no-link",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["test", "-d", "/run/systemd/system"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [config_path / "bin/switch-to-configuration", "test"],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch("subprocess.run", autospec=True)
@patch("pathlib.Path.exists", autospec=True, return_value=True)
@patch("pathlib.Path.mkdir", autospec=True)
def test_execute_test_rollback(
    mock_path_mkdir: Mock,
    mock_path_exists: Mock,
    mock_run: Mock,
) -> None:
    def run_side_effect(args: list[str], **kwargs: Any) -> CompletedProcess[str]:
        if args[0] == "nix-env":
            return CompletedProcess(
                [],
                0,
                stdout=textwrap.dedent("""\
                2082   2024-11-07 22:58:56
                2083   2024-11-07 22:59:41
                2084   2024-11-07 23:54:17   (current)
                """),
            )
        elif (args[0] == "nix-instantiate" and "nixos-system" in args) or args[
            0
        ] == "test":
            return CompletedProcess([], 1)
        else:
            return CompletedProcess([], 0)

    mock_run.side_effect = run_side_effect

    nr.execute(
        ["nixos-rebuild", "test", "--rollback", "--profile-name", "foo", "--no-reexec"]
    )

    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-env",
                "-p",
                Path("/nix/var/nix/profiles/system-profiles/foo"),
                "--list-generations",
            ],
            check=True,
            stdout=PIPE,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["test", "-d", "/run/systemd/system"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                Path(
                    "/nix/var/nix/profiles/system-profiles/foo-2083-link/bin/switch-to-configuration"
                ),
                "test",
            ],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]


@patch.dict(
    os.environ,
    {"NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM": "1"},
    clear=True,
)
@patch("subprocess.run", autospec=True)
def test_execute_switch_store_path(mock_run: Mock, tmp_path: Path) -> None:
    config_path = tmp_path / "test-system"
    config_path.mkdir()

    mock_run.return_value = CompletedProcess([], 0, stdout="")

    nr.execute(
        [
            "nixos-rebuild",
            "switch",
            "--store-path",
            str(config_path),
            "--no-reexec",
        ]
    )

    # --store-path skips building, so only activation calls
    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            capture_output=True,
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "nix-env",
                "-p",
                Path("/nix/var/nix/profiles/system"),
                "--set",
                config_path,
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["test", "-d", "/run/systemd/system"],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["systemd-run", "--version"],
            check=True,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                *nr.nix.SWITCH_TO_CONFIGURATION_CMD_PREFIX,
                "--pipe",
                config_path / "bin/switch-to-configuration",
                "switch",
            ],
            check=True,
            stdout=ANY,
            **(
                DEFAULT_RUN_KWARGS
                | {
                    "env": {
                        "NIXOS_INSTALL_BOOTLOADER": "0",
                    }
                }
            ),
        ),
    ]


@patch.dict(os.environ, {}, clear=True)
@patch("subprocess.run", autospec=True)
@patch(get_qualified_name(nr.services.cleanup_ssh), autospec=True)
def test_execute_switch_store_path_target_host(
    mock_cleanup_ssh: Mock,
    mock_run: Mock,
    tmp_path: Path,
) -> None:
    config_path = tmp_path / "test-system"
    config_path.mkdir()

    mock_run.return_value = CompletedProcess([], 0, stdout="")

    nr.execute(
        [
            "nixos-rebuild",
            "switch",
            "--store-path",
            str(config_path),
            "--target-host",
            "user@remote-host",
            "--sudo",
            "--no-reexec",
        ]
    )

    # --store-path skips building, so only copy/activation calls
    assert mock_run.mock_calls == [
        call(
            ["nix-instantiate", "--find-file", "nixos-system"],
            check=False,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            ["nix-copy-closure", "--to", "user@remote-host", config_path],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@remote-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "test",
                "-f",
                str(config_path / "nixos-version"),
            ],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@remote-host",
                "--",
                "sudo",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "nix-env",
                "-p",
                "/nix/var/nix/profiles/system",
                "--set",
                str(config_path),
            ],
            check=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@remote-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "test",
                "-d",
                "/run/systemd/system",
            ],
            check=False,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@remote-host",
                "--",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" "$@"'""",
                "sh",
                "systemd-run",
                "--version",
            ],
            check=True,
            capture_output=True,
            **DEFAULT_RUN_KWARGS,
        ),
        call(
            [
                "ssh",
                *nr.process.SSH_DEFAULT_OPTS,
                "user@remote-host",
                "--",
                "sudo",
                "/bin/sh",
                "-c",
                """'exec /usr/bin/env -i PATH="${PATH-}" LOCALE_ARCHIVE="${LOCALE_ARCHIVE-}" NIXOS_NO_CHECK="${NIXOS_NO_CHECK-}" NIXOS_INSTALL_BOOTLOADER=0 "$@"'""",
                "sh",
                *nr.nix.SWITCH_TO_CONFIGURATION_CMD_PREFIX,
                "--pipe",
                str(config_path / "bin/switch-to-configuration"),
                "switch",
            ],
            check=True,
            stdout=ANY,
            **DEFAULT_RUN_KWARGS,
        ),
    ]
