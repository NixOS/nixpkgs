import datetime as dt
import json
import re
import shlex
import socket
import subprocess
import tempfile
import threading
import time
from dataclasses import dataclass
from pathlib import Path
from typing import TYPE_CHECKING, Any, Literal, Self

from pydantic import BaseModel

from test_driver.duration import Duration, as_seconds
from test_driver.errors import MachineError

if TYPE_CHECKING:
    from test_driver.machine import BaseMachine, NspawnMachine


DisplayBackend = Literal["x11", "wayland"]

# send_key uses QEMU key names, with "\n" as a driver alias for Return.
# QEMU names: https://www.qemu.org/docs/master/interop/qemu-qmp-ref.html#enum-QKeyCode
# xdotool names: https://github.com/jordansissel/xdotool/blob/main/xdotool.pod#keyboard-commands
# QEMU key name (or "\n") -> X11 keysym name.
KEY_ALIASES = {
    "\n": "Return",
    "alt": "Alt_L",
    "alt_r": "Alt_R",
    "backspace": "BackSpace",
    "delete": "Delete",
    "down": "Down",
    "esc": "Escape",
    "kp_enter": "KP_Enter",
    "left": "Left",
    "meta_l": "Super_L",
    "meta_r": "Super_R",
    "ret": "Return",
    "right": "Right",
    "shift": "Shift_L",
    "spc": "space",
    "tab": "Tab",
    "up": "Up",
}

# Map both Meta keys to the same modifier in a chord.
MODIFIER_ALIASES = {
    "alt": "alt",
    "ctrl": "ctrl",
    "meta_l": "super",
    "meta_r": "super",
    "shift": "shift",
}


def parse_key(key: str) -> tuple[list[str], str]:
    """Split a QEMU key chord into modifiers and a keysym.

    >>> parse_key("ctrl-alt-ret")
    (['ctrl', 'alt'], 'Return')
    >>> parse_key("meta_l-x")
    (['super'], 'x')
    >>> parse_key("alt-f4")
    (['alt'], 'F4')
    >>> parse_key("shift")
    ([], 'Shift_L')
    >>> parse_key("ctrl--")
    (['ctrl'], '-')
    """
    parts = key.split("-")
    modifiers = []
    while len(parts) > 1 and parts[0] in MODIFIER_ALIASES:
        modifiers.append(MODIFIER_ALIASES[parts.pop(0)])

    base = "-".join(parts)
    base = KEY_ALIASES.get(base, base)
    if re.fullmatch(r"f\d+", base):
        base = base.upper()
    return modifiers, base


def x11_window_names(machine: "BaseMachine") -> list[str]:
    return machine.succeed(
        r"xwininfo -root -tree | sed 's/.*0x[0-9a-f]* \"\([^\"]*\)\".*/\1/; t; d'"
    ).splitlines()


@dataclass
class X11Display:
    machine: "NspawnMachine"

    def wait_ready(self, timeout: Duration) -> None:
        self.machine.wait_until_succeeds("xwininfo -root >/dev/null", timeout=timeout)

    def window_names(self) -> list[str]:
        return x11_window_names(self.machine)

    def send_chars(self, chars: str, delay: Duration | None) -> None:
        for char in chars:
            self.send_key(char)
            if delay is not None:
                time.sleep(as_seconds(delay))

    def send_key(self, key: str) -> None:
        # Type literal characters like "+" to avoid xdotool's chord syntax.
        if len(key) == 1 and key.isprintable():
            command = ["xdotool", "type", "--clearmodifiers", "--delay", "0", "--", key]
        else:
            modifiers, keysym = parse_key(key)
            command = [
                "xdotool",
                "key",
                "--clearmodifiers",
                "+".join([*modifiers, keysym]),
            ]
        self.machine.succeed(shlex.join(command))

    def screenshot(self, directory: Path) -> Path:
        xwd = directory / "screen.xwd"
        ppm = directory / "screen.ppm"
        target = Path("/tmp/shared") / directory.name / xwd.name
        self.machine.succeed(
            shlex.join(["xwd", "-root", "-silent", "-out", str(target)])
        )
        with ppm.open("wb") as output:
            result = subprocess.run(["xwdtopnm", xwd], stdout=output)
        if result.returncode != 0:
            raise MachineError(
                f"{self.machine.name}: Cannot convert screenshot (xwdtopnm returned code {result.returncode})"
            )
        return ppm

    def vnc_command(self, server_executable: Path, socket_path: Path) -> list[str]:
        return [
            str(server_executable),
            "-display",
            ":0",
            "-auth",
            "/root/.Xauthority",
            "-unixsock",
            str(socket_path),
            "-desktop",
            f"{self.machine.name} (nspawn)",
            # Suppress the password warning for our private Unix socket.
            "-nopw",
            # Disable IPv4 and IPv6 TCP listeners; use only the Unix socket.
            "-rfbport",
            "0",
            "-rfbportv6",
            "0",
        ]


@dataclass
class WaylandDisplay:
    machine: "NspawnMachine"

    def wait_ready(self, timeout: Duration) -> None:
        self.machine.wait_until_succeeds(
            'test -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" && '
            "swaymsg -t get_inputs -p | grep -q 'Type: Keyboard'",
            timeout=timeout,
        )

    def window_names(self) -> list[str]:
        def walk(node: dict[str, Any]) -> list[str]:
            names = []
            if node.get("pid") is not None and node.get("name"):
                names.append(node["name"])

            for child in node.get("nodes", []) + node.get("floating_nodes", []):
                names.extend(walk(child))
            return names

        return walk(json.loads(self.machine.succeed("swaymsg -t get_tree -r")))

    def send_chars(self, chars: str, delay: Duration | None) -> None:
        milliseconds = round(as_seconds(delay) * 1000) if delay is not None else 0
        options = ["-d", str(milliseconds)] if milliseconds else []
        self.machine.succeed(shlex.join(["wtype", *options, "--", chars]))

    def send_key(self, key: str) -> None:
        if len(key) == 1 and key.isprintable():
            self.send_chars(key, None)
            return

        modifiers, keysym = parse_key(key)
        modifiers = ["logo" if name == "super" else name for name in modifiers]
        command = ["wtype"]
        for modifier in modifiers:
            command.extend(["-M", modifier])
        command.extend(["-k", keysym])
        for modifier in reversed(modifiers):
            command.extend(["-m", modifier])
        self.machine.succeed(shlex.join(command))

    def screenshot(self, directory: Path) -> Path:
        ppm = directory / "screen.ppm"
        target = Path("/tmp/shared") / directory.name / ppm.name
        self.machine.succeed(shlex.join(["grim", "-t", "ppm", str(target)]))
        return ppm

    def vnc_command(self, server_executable: Path, socket_path: Path) -> list[str]:
        # Forward the test shell's session to the transient service.
        return [
            "--setenv=XDG_RUNTIME_DIR",
            "--setenv=WAYLAND_DISPLAY",
            str(server_executable),
            "--config=/dev/null",
            "--unix-socket",
            "--disable-resizing",
            "--name",
            f"{self.machine.name} (nspawn)",
            str(socket_path),
        ]


class NspawnVncConfiguration(BaseModel):
    server: Path
    viewer: Path


def _container_running(machine: "NspawnMachine") -> bool:
    process = machine.process
    return process is not None and process.poll() is None


class VncServer:
    unit = "nixos-test-vnc"

    def __init__(
        self,
        machine: "NspawnMachine",
        server_executable: Path,
        socket_path: Path,
        stop_event: threading.Event,
    ) -> None:
        self.machine = machine
        self.server_executable = server_executable
        self.socket_path = socket_path
        self.stop_event = stop_event

    def _command(self) -> list[str]:
        container_socket = Path("/tmp/shared") / self.socket_path.relative_to(
            self.machine.shared_dir
        )
        return self.machine.display.vnc_command(
            self.server_executable, container_socket
        )

    def __enter__(self) -> Self:
        command = shlex.join(
            [
                "systemd-run",
                "--quiet",
                "--collect",
                "--service-type=exec",
                f"--unit={self.unit}",
                *self._command(),
            ]
        )
        try:
            self.machine.succeed(command, timeout=dt.timedelta(seconds=5))
        except BaseException:
            self._stop()
            raise
        return self

    def wait_ready(self) -> bool:
        while not self.stop_event.is_set() and _container_running(self.machine):
            with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as connection:
                connection.settimeout(1)
                try:
                    connection.connect(str(self.socket_path))
                    return True
                except (FileNotFoundError, ConnectionRefusedError, TimeoutError):
                    pass

            status, _ = self.machine.execute(
                f"systemctl is-active --quiet {self.unit}.service",
                timeout=dt.timedelta(seconds=5),
            )
            if status != 0:
                raise RuntimeError("VNC server exited before accepting connections")
            self.stop_event.wait(0.5)
        return False

    def _stop(self) -> None:
        if _container_running(self.machine):
            try:
                self.machine.execute(
                    f"systemctl stop {self.unit}.service",
                    timeout=dt.timedelta(seconds=5),
                )
            except Exception as error:
                self.machine.log(f"failed to stop the VNC server: {error}")

    def __exit__(self, *_: object) -> None:
        self._stop()


class VncViewer:
    def __init__(
        self,
        machine: "NspawnMachine",
        tigervnc_executable: Path,
        socket_path: Path,
        stop_event: threading.Event,
    ) -> None:
        self.machine = machine
        self.tigervnc_executable = tigervnc_executable
        self.socket_path = socket_path
        self.stop_event = stop_event

    def __enter__(self) -> Self:
        self.process = subprocess.Popen(
            [str(self.tigervnc_executable), str(self.socket_path)],
            # Keep terminal Ctrl-C from reaching the viewer; driver cleanup stops it.
            start_new_session=True,
        )
        self.machine.log(f"VNC viewer running (pid {self.process.pid})")
        return self

    def wait(self) -> None:
        while not self.stop_event.is_set() and _container_running(self.machine):
            if self.process.poll() is not None:
                self.machine.log(
                    f"VNC viewer exited (status {self.process.returncode})"
                )
                return
            self.stop_event.wait(0.5)

    def __exit__(self, *_: object) -> None:
        self.process.terminate()
        try:
            self.process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            self.process.kill()
            self.process.wait()


class NspawnVnc:
    """Show a container's configured graphical display in TigerVNC."""

    def __init__(
        self, machine: "NspawnMachine", configuration: NspawnVncConfiguration
    ) -> None:
        self.machine = machine
        self.configuration = configuration
        self.stop_event = threading.Event()
        self.thread = threading.Thread(target=self._run, daemon=True)

    def start(self) -> None:
        self.thread.start()

    def stop(self) -> None:
        self.stop_event.set()
        self.thread.join(timeout=15)
        if self.thread.is_alive():
            self.machine.log("VNC worker did not stop within 15 seconds")

    def _run(self) -> None:
        try:
            self.machine.wait_for_display()
            if self.stop_event.is_set():
                return

            with tempfile.TemporaryDirectory(dir=self.machine.shared_dir) as directory:
                host_socket = Path(directory) / "vnc.sock"
                with VncServer(
                    self.machine,
                    self.configuration.server,
                    host_socket,
                    self.stop_event,
                ) as server:
                    if not server.wait_ready() or self.stop_event.is_set():
                        return

                    with VncViewer(
                        self.machine,
                        self.configuration.viewer,
                        host_socket,
                        self.stop_event,
                    ) as viewer:
                        viewer.wait()
        except Exception as error:
            if not self.stop_event.is_set():
                self.machine.log(f"failed to open the VNC viewer: {error}")
