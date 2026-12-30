import datetime as dt
import os
import time
from collections.abc import Callable
from pathlib import Path

import pytest

from test_driver.machine.ocr import (
    perform_ocr_on_screenshot,
    perform_ocr_variants_on_screenshot,
)

WriteProgram = Callable[[str, str], None]

# Use `exec` so that killing the program leaves no child behind.
HANG = "exec sleep 60"


@pytest.fixture
def write_program(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> WriteProgram:
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    monkeypatch.setenv("PATH", f"{bin_dir}{os.pathsep}{os.environ['PATH']}")

    def write(name: str, script: str) -> None:
        program = bin_dir / name
        program.write_text(f"#!/bin/sh\n{script}\n")
        program.chmod(0o755)

    write("tesseract", 'basename "$1"')
    write("magick", "exit 0")
    return write


@pytest.fixture
def screenshot(tmp_path: Path) -> Path:
    return tmp_path / "ppm"


@pytest.mark.usefixtures("write_program")
def test_returns_the_text_of_every_variant(screenshot: Path) -> None:
    expected = ["ppm\n", "ppm.positive.png\n", "ppm.negative.png\n"]

    assert perform_ocr_variants_on_screenshot(screenshot) == expected
    assert (
        perform_ocr_variants_on_screenshot(
            screenshot, tesseract_timeout=dt.timedelta(minutes=1)
        )
        == expected
    )
    assert perform_ocr_on_screenshot(screenshot) == "ppm\n"


def test_hanging_variant_does_not_affect_the_others(
    screenshot: Path, write_program: WriteProgram, monkeypatch: pytest.MonkeyPatch
) -> None:
    # Makes the variants run one after another.
    monkeypatch.setenv("NIX_BUILD_CORES", "1")
    write_program("tesseract", f'case "$1" in *positive*) {HANG};; esac\nbasename "$1"')

    start_time = time.monotonic()
    texts = perform_ocr_variants_on_screenshot(
        screenshot, tesseract_timeout=dt.timedelta(seconds=3)
    )

    assert texts == ["ppm\n", None, "ppm.negative.png\n"]
    assert time.monotonic() - start_time < 30
