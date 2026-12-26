import os
import stat
from collections.abc import Iterator
from pathlib import Path
from unittest.mock import Mock

import pytest

from test_driver.logger import AbstractLogger
from test_driver.vlan import VLan


@pytest.fixture
def fake_plug(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> Iterator[tuple[Path, Path]]:
    """
    Return an empty `vde_plug2tap` script in `PATH`, and a TAP marker file,
    once the VLAN's TAP device exists.
    """
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    script = bin_dir / "vde_plug2tap"
    marker = tmp_path / "tap"
    monkeypatch.setenv("PATH", str(bin_dir), prepend=os.pathsep)
    monkeypatch.setattr(VLan, "_tap_exists", lambda self: marker.exists())
    yield script, marker


def write_script(script: Path, body: str) -> None:
    script.write_text(f"#!/bin/sh\n{body}\n")
    script.chmod(script.stat().st_mode | stat.S_IXUSR)


def test_waits_for_tap(tmp_path: Path, fake_plug: tuple[Path, Path]) -> None:
    script, marker = fake_plug
    write_script(script, f"sleep 0.5; touch {marker}; exec sleep 60")
    logger = Mock(spec=AbstractLogger)
    vlan = VLan(1, tmp_path, logger)
    try:
        assert marker.exists()
        logger.warning.assert_not_called()
    finally:
        vlan.stop()


def test_plug_stops(tmp_path: Path, fake_plug: tuple[Path, Path]) -> None:
    script, marker = fake_plug
    write_script(script, "exit 3")
    logger = Mock(spec=AbstractLogger)
    vlan = VLan(1, tmp_path, logger)
    try:
        assert not marker.exists()
        logger.warning.assert_called_once()
        assert "exit code 3" in logger.warning.call_args.args[0]
    finally:
        vlan.stop()
