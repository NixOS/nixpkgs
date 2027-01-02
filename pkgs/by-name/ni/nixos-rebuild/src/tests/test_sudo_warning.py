import logging
import os
from subprocess import CompletedProcess
from typing import Any
from unittest.mock import Mock, patch

import pytest

import nixos_rebuild as nr

from .helpers import get_qualified_name


@pytest.mark.parametrize(
    ("env", "argv", "flake_exists", "expected_wrapper", "expected_flag"),
    [
        (
            {"SUDO_USER": "alice"},
            ["nixos-rebuild", "switch", "--flake", "."],
            False,
            "sudo",
            "'--sudo'",
        ),
        (
            {"DOAS_USER": "alice"},
            ["nixos-rebuild", "boot", "--flake", "."],
            False,
            "doas",
            "'--elevate'",
        ),
        (
            {"PKEXEC_UID": "1000"},
            ["nixos-rebuild", "test", "--flake", "."],
            False,
            "pkexec",
            "'--elevate'",
        ),
        (
            {"SUDO_USER": "alice"},
            ["nixos-rebuild", "dry-activate", "--flake", "."],
            False,
            "sudo",
            "'--sudo'",
        ),
        (
            {"SUDO_USER": "alice"},
            [
                "nixos-rebuild",
                "switch",
                "--flake",
                ".",
                "--target-host",
                "user@host",
            ],
            False,
            "sudo",
            "'--sudo'",
        ),
        (
            {"SUDO_USER": "alice"},
            ["nixos-rebuild", "switch"],
            True,
            "sudo",
            "'--sudo'",
        ),
    ],
)
@patch("os.geteuid", autospec=True, return_value=0)
def test_warn_if_sudo_flake_warns(
    mock_geteuid: Mock,
    caplog: pytest.LogCaptureFixture,
    env: dict[str, str],
    argv: list[str],
    flake_exists: bool,
    expected_wrapper: str,
    expected_flag: str,
) -> None:
    args, _ = nr.parse_args(argv)
    action = nr.Action(args.action)

    with (
        patch.dict(os.environ, env, clear=True),
        patch("pathlib.Path.exists", autospec=True, return_value=flake_exists),
        caplog.at_level(logging.WARNING, logger=nr.logger.name),
    ):
        nr._warn_if_sudo_flake(args, action)

    assert len(caplog.records) == 1
    message = caplog.records[0].getMessage()
    assert f"under {expected_wrapper}" in message
    assert expected_flag in message


@pytest.mark.parametrize(
    ("env", "euid", "argv", "flake_exists"),
    [
        # Already re-exec'd process
        (
            {"SUDO_USER": "alice", nr.services.NIXOS_REBUILD_REEXEC_ENV: "1"},
            0,
            ["nixos-rebuild", "switch", "--flake", "."],
            False,
        ),
        # Non-root user
        (
            {"SUDO_USER": "alice"},
            1000,
            ["nixos-rebuild", "switch", "--flake", "."],
            False,
        ),
        # Direct root login
        (
            {},
            0,
            ["nixos-rebuild", "switch", "--flake", "."],
            False,
        ),
        # Root wrapper values
        (
            {"SUDO_USER": "root"},
            0,
            ["nixos-rebuild", "switch", "--flake", "."],
            False,
        ),
        (
            {"DOAS_USER": "root"},
            0,
            ["nixos-rebuild", "switch", "--flake", "."],
            False,
        ),
        (
            {"PKEXEC_UID": "0"},
            0,
            ["nixos-rebuild", "switch", "--flake", "."],
            False,
        ),
        # Channel-based systems
        (
            {"SUDO_USER": "alice"},
            0,
            ["nixos-rebuild", "switch", "--no-flake"],
            True,
        ),
        (
            {"SUDO_USER": "alice"},
            0,
            ["nixos-rebuild", "switch"],
            False,
        ),
        # Rollback and store-path activations
        (
            {"SUDO_USER": "alice"},
            0,
            ["nixos-rebuild", "switch", "--rollback", "--flake", "."],
            False,
        ),
        (
            {"SUDO_USER": "alice"},
            0,
            ["nixos-rebuild", "switch", "--store-path", "/nix/store/foo"],
            True,
        ),
        # Non-activating actions
        (
            {"SUDO_USER": "alice"},
            0,
            ["nixos-rebuild", "build", "--flake", "."],
            False,
        ),
        (
            {"SUDO_USER": "alice"},
            0,
            ["nixos-rebuild", "dry-build", "--flake", "."],
            False,
        ),
        (
            {"SUDO_USER": "alice"},
            0,
            ["nixos-rebuild", "list-generations"],
            True,
        ),
    ],
)
def test_warn_if_sudo_flake_silent(
    caplog: pytest.LogCaptureFixture,
    env: dict[str, str],
    euid: int,
    argv: list[str],
    flake_exists: bool,
) -> None:
    args, _ = nr.parse_args(argv)
    action = nr.Action(args.action)

    with (
        patch.dict(os.environ, env, clear=True),
        patch("os.geteuid", autospec=True, return_value=euid),
        patch("pathlib.Path.exists", autospec=True, return_value=flake_exists),
        caplog.at_level(logging.WARNING, logger=nr.logger.name),
    ):
        nr._warn_if_sudo_flake(args, action)

    assert len(caplog.records) == 0


@patch("os.geteuid", autospec=True, return_value=0)
@patch("subprocess.run", autospec=True, return_value=CompletedProcess([], 1))
@patch(get_qualified_name(nr.services.build_and_activate_system), autospec=True)
def test_execute_warns_before_reexec(
    mock_build_and_activate: Mock,
    mock_run: Mock,
    mock_geteuid: Mock,
    caplog: pytest.LogCaptureFixture,
) -> None:
    argv = ["nixos-rebuild", "switch", "--flake", "/path/to/config#hostname"]

    def check_warned_before_reexec(*args: Any, **kwargs: Any) -> None:
        assert len(caplog.records) == 1
        assert "under sudo" in caplog.records[0].getMessage()

    with (
        patch.dict(os.environ, {"SUDO_USER": "alice"}, clear=True),
        patch(
            get_qualified_name(nr.services.reexec),
            autospec=True,
            side_effect=check_warned_before_reexec,
        ) as mock_reexec,
        caplog.at_level(logging.WARNING, logger=nr.logger.name),
    ):
        nr.execute(argv)

    mock_reexec.assert_called_once()
    mock_build_and_activate.assert_called_once()
    assert len(caplog.records) == 1

    caplog.clear()
    mock_build_and_activate.reset_mock()

    with (
        patch.dict(
            os.environ,
            {
                "SUDO_USER": "alice",
                nr.services.NIXOS_REBUILD_REEXEC_ENV: "1",
            },
            clear=True,
        ),
        patch(get_qualified_name(nr.services.reexec), autospec=True) as mock_reexec,
        caplog.at_level(logging.WARNING, logger=nr.logger.name),
    ):
        nr.execute(argv)

    mock_reexec.assert_called_once()
    mock_build_and_activate.assert_called_once()
    assert len(caplog.records) == 0
