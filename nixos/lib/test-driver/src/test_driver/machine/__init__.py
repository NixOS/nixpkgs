import base64
import datetime as dt
import io
import os
import platform
import queue
import re
import selectors
import shlex
import shutil
import socket
import subprocess
import sys
import tempfile
import threading
import time
import warnings
from abc import ABC, abstractmethod
from collections.abc import Callable, Generator
from contextlib import _GeneratorContextManager, contextmanager, nullcontext
from functools import cached_property
from pathlib import Path
from queue import Queue
from typing import Any

from test_driver.duration import (
    Duration,
    _warn_if_numeric_duration,
    as_seconds,
    as_timedelta,
)
from test_driver.efi import EfiVariable, EfiVars
from test_driver.errors import MachineError, RequestedAssertionFailed
from test_driver.logger import AbstractLogger
from test_driver.machine.nspawn_display import NspawnVnc, NspawnVncConfiguration
from test_driver.machine.ocr import (
    perform_ocr_on_screenshot,
    perform_ocr_variants_on_screenshot,
)
from test_driver.machine.qmp import QMPSession

CHAR_TO_KEY = {
    "A": "shift-a",
    "N": "shift-n",
    "-": "0x0C",
    "_": "shift-0x0C",
    "B": "shift-b",
    "O": "shift-o",
    "=": "0x0D",
    "+": "shift-0x0D",
    "C": "shift-c",
    "P": "shift-p",
    "[": "0x1A",
    "{": "shift-0x1A",
    "D": "shift-d",
    "Q": "shift-q",
    "]": "0x1B",
    "}": "shift-0x1B",
    "E": "shift-e",
    "R": "shift-r",
    ";": "0x27",
    ":": "shift-0x27",
    "F": "shift-f",
    "S": "shift-s",
    "'": "0x28",
    '"': "shift-0x28",
    "G": "shift-g",
    "T": "shift-t",
    "`": "0x29",
    "~": "shift-0x29",
    "H": "shift-h",
    "U": "shift-u",
    "\\": "0x2B",
    "|": "shift-0x2B",
    "I": "shift-i",
    "V": "shift-v",
    ",": "0x33",
    "<": "shift-0x33",
    "J": "shift-j",
    "W": "shift-w",
    ".": "0x34",
    ">": "shift-0x34",
    "K": "shift-k",
    "X": "shift-x",
    "/": "0x35",
    "?": "shift-0x35",
    "L": "shift-l",
    "Y": "shift-y",
    " ": "spc",
    "M": "shift-m",
    "Z": "shift-z",
    "\n": "ret",
    "!": "shift-0x02",
    "@": "shift-0x03",
    "#": "shift-0x04",
    "$": "shift-0x05",
    "%": "shift-0x06",
    "^": "shift-0x07",
    "&": "shift-0x08",
    "*": "shift-0x09",
    "(": "shift-0x0A",
    ")": "shift-0x0B",
}

# send_key uses QEMU key names, with "\n" as a driver alias for Return.
# QEMU names: https://www.qemu.org/docs/master/interop/qemu-qmp-ref.html#enum-QKeyCode
# xdotool names: https://github.com/jordansissel/xdotool/blob/main/xdotool.pod#keyboard-commands
# QEMU key name (or "\n") -> X11 keysym name.
XDOTOOL_KEY_ALIASES = {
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

# QEMU modifier name -> xdotool modifier name.
XDOTOOL_MODIFIER_ALIASES = {
    "alt": "alt",
    "ctrl": "ctrl",
    "meta_l": "super",
    "meta_r": "super",
    "shift": "shift",
}


def xdotool_key_sequence(key: str) -> str:
    """Translate a QEMU-style key chord to xdotool syntax.

    >>> xdotool_key_sequence("ctrl-alt-ret")
    'ctrl+alt+Return'
    >>> xdotool_key_sequence("meta_l-x")
    'super+x'
    >>> xdotool_key_sequence("alt-f4")
    'alt+F4'

    A modifier on its own is a regular key:

    >>> xdotool_key_sequence("shift")
    'Shift_L'

    A "-" that follows a modifier is the key itself, not a separator:

    >>> xdotool_key_sequence("ctrl--")
    'ctrl+-'
    """
    parts = key.split("-")
    modifiers = []
    while len(parts) > 1 and parts[0] in XDOTOOL_MODIFIER_ALIASES:
        modifiers.append(XDOTOOL_MODIFIER_ALIASES[parts.pop(0)])

    base = "-".join(parts)
    base = XDOTOOL_KEY_ALIASES.get(base, base)
    if re.fullmatch(r"f\d+", base):
        base = base.upper()
    return "+".join([*modifiers, base])


def make_command(args: list) -> str:
    """Join arguments into a shell command, quoting each one as a single word.

    >>> make_command(["echo", "a b", 1])
    "echo 'a b' 1"
    >>> make_command(["ls", "*"])
    "ls '*'"
    """
    return " ".join(map(shlex.quote, (map(str, args))))


def parse_systemctl_property(line: str) -> tuple[str, str] | None:
    """Split a line of `systemctl show` output into its property and value.

    >>> parse_systemctl_property("Id=foo.service")
    ('Id', 'foo.service')

    Only the first "=" separates the two, and values can be empty:

    >>> parse_systemctl_property("Environment=A=1 B=2")
    ('Environment', 'A=1 B=2')
    >>> parse_systemctl_property("Description=")
    ('Description', '')

    Lines that aren't properties yield `None`:

    >>> parse_systemctl_property("") is None
    True
    >>> parse_systemctl_property("no property") is None
    True
    """
    match = re.match(r"^([^=]+)=(.*)$", line)
    if match is None:
        return None
    return match[1], match[2]


def retry(
    fn: Callable,
    timeout_seconds: int | dt.timedelta | None = None,
    timeout: dt.timedelta | None = None,
) -> None:
    """Call the given function until it returns True or a timeout is reached,
    at intervals doubling from 0.1 second to one second between retries.

    Note that the timeout shown will include the time of the last attempted run.

    Has a default timeout of 15 minutes which can be modified.
    The ``timeout_seconds`` argument is deprecated. Use ``timeout`` instead.
    """
    if timeout_seconds is not None:
        if timeout is not None:
            raise TypeError(
                "retry() got both 'timeout' and 'timeout_seconds' arguments. Pass only 'timeout'"
            )
        if not isinstance(timeout_seconds, dt.timedelta):
            warnings.warn(
                "retry(): The 'timeout_seconds' argument is deprecated. Use 'timeout' instead.",
            )
        timeout = as_timedelta(timeout_seconds)

    if timeout is None:
        timeout = dt.timedelta(minutes=15)
    start_time = time.monotonic()

    def elapsed() -> dt.timedelta:
        return dt.timedelta(seconds=time.monotonic() - start_time)

    delay = 0.1
    while elapsed() < timeout:
        if fn(False):
            return
        time.sleep(delay)
        delay = min(delay * 2, 1.0)

    if not fn(True):
        raise RequestedAssertionFailed(
            f"action timed out after {elapsed().total_seconds():.2f} seconds "
            f"(timeout={timeout.total_seconds()})"
        )


class QemuStartCommand:
    """This class knows how to append the necessary
    runtime qemu options as determined by a particular test driver
    run.
    """

    _cmd: str

    def __init__(self, script: str):
        self._cmd = script

    @property
    def machine_name(self) -> str:
        """A start script from nixos/modules/virtualiation/qemu-vm.nix.
        These Nix commands have the particular characteristic that the
        machine name can be extracted out of them via a regex match.
        (Admittedly a _very_ implicit contract, TODO fix this eventually.)

        >>> QemuStartCommand("/nix/store/hash-nixos-vm/bin/run-foo-vm").machine_name
        'foo'
        >>> QemuStartCommand("run-foo-bar-vm").machine_name
        'foo-bar'
        >>> QemuStartCommand("/some/script").machine_name
        'machine'
        """
        match = re.search("run-(.+)-vm$", self._cmd)
        name = "machine"
        if match:
            name = match.group(1)
        return name

    def cmd(
        self,
        monitor_socket_path: Path,
        qmp_socket_path: Path,
        shell_socket_path: Path,
        allow_reboot: bool = False,
        vsock_guest: Path | None = None,
    ) -> str:
        display_opts = ""

        display_available = any(x in os.environ for x in ["DISPLAY", "WAYLAND_DISPLAY"])
        if platform.system() == "Darwin":
            # We have no DISPLAY variables on macOS and seemingly no better way
            # to find out
            display_available = "TERM_PROGRAM" in os.environ

        if not display_available:
            display_opts += " -nographic"

        # qemu options
        qemu_opts = (
            " -device virtio-serial"
            # Note: virtconsole will map to /dev/hvc0 in Linux guests
            " -device virtconsole,chardev=shell"
            " -device virtio-rng-pci"
            " -serial stdio"
        )
        if not allow_reboot:
            qemu_opts += " -no-reboot"

        if vsock_guest is not None:
            qemu_opts += (
                f" -chardev socket,id=vsock_ssh,path={vsock_guest} "
                f"-device vhost-user-vsock-pci,chardev=vsock_ssh "
            )

        return (
            f"{self._cmd}"
            f" -qmp unix:{qmp_socket_path},server=on,wait=off"
            f" -monitor unix:{monitor_socket_path}"
            f" -chardev socket,id=shell,path={shell_socket_path}"
            f"{qemu_opts}"
            f"{display_opts}"
        )

    @staticmethod
    def build_environment(
        state_dir: Path,
        shared_dir: Path,
        efi_vars_path: Path | None = None,
    ) -> dict:
        # We make a copy to not update the current environment
        env = dict(os.environ)
        env.update(
            {
                "TMPDIR": str(state_dir),
                "SHARED_DIR": str(shared_dir),
                "USE_TMPDIR": "1",
            }
        )
        if efi_vars_path is not None:
            env.update(
                {
                    "NIX_EFI_VARS": str(efi_vars_path),
                }
            )

        return env

    def run(
        self,
        state_dir: Path,
        shared_dir: Path,
        monitor_socket_path: Path,
        qmp_socket_path: Path,
        shell_socket_path: Path,
        allow_reboot: bool,
        efi_vars_path: Path | None = None,
        vsock_guest: Path | None = None,
    ) -> subprocess.Popen:
        return subprocess.Popen(
            self.cmd(
                monitor_socket_path,
                qmp_socket_path,
                shell_socket_path,
                allow_reboot,
                vsock_guest,
            ),
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            shell=True,
            cwd=state_dir,
            env=self.build_environment(
                state_dir, shared_dir, efi_vars_path=efi_vars_path
            ),
        )


class BaseMachine(ABC):
    name: str
    callbacks: list[Callable]
    tmp_dir: Path
    keep_machine_state: bool

    def __repr__(self) -> str:
        return f"<{self.__class__.__name__} '{self.name}'>"

    def __init__(
        self,
        out_dir: Path,
        name: str,
        logger: AbstractLogger,
        tmp_dir: Path,
        callbacks: list[Callable] | None,
        keep_machine_state: bool,
    ) -> None:
        self.out_dir = out_dir
        self.name = name
        self.logger = logger
        self.callbacks = callbacks if callbacks is not None else []
        self.tmp_dir = tmp_dir

        self.keep_machine_state = keep_machine_state

        self.state_dir = self.tmp_dir / f"vm-state-{self.name}"
        if (not self.keep_machine_state) and self.state_dir.exists():
            self.cleanup_statedir()
        self.state_dir.mkdir(mode=0o700, exist_ok=True)

        self.shared_dir = self.tmp_dir / "shared-xchg"
        self.shared_dir.mkdir(mode=0o700, exist_ok=True)

    def log(self, msg: str) -> None:
        """
        Log a message to console.
        """
        self.logger.log(msg, {"machine": self.name})

    def log_serial(self, msg: str) -> None:
        self.logger.log_serial(msg, self.name)

    def nested(self, msg: str, attrs: dict[str, str] = {}) -> _GeneratorContextManager:
        """
        Get nested logger, optionally with extra attributes.
        """
        my_attrs = {"machine": self.name}
        my_attrs.update(attrs)
        return self.logger.nested(msg, my_attrs)

    @abstractmethod
    def is_up(self) -> bool: ...

    @abstractmethod
    def requires_sync(self) -> bool: ...

    @abstractmethod
    def start(self) -> None:
        """
        Start the machine. This method is asynchronous --- it does
        not wait for the machine to finish booting.
        """
        ...

    @abstractmethod
    def wait_for_shutdown(self, timeout: dt.timedelta | None = None) -> None:
        """Wait for the machine to power off. This does *not* initiate a shutdown;
        that's usually done via `shutdown()`.
        """
        ...

    @abstractmethod
    def shutdown(self) -> None:
        """Shutdown the machine gracefully, waiting for it to exit."""
        ...

    @staticmethod
    def _systemctl_command(q: str, user: str | None = None) -> str:
        r"""Build a `systemctl` command, or a `systemctl --user` one for `user`.

        >>> print(BaseMachine._systemctl_command("list-jobs --no-pager"))
        systemctl list-jobs --no-pager
        >>> print(BaseMachine._systemctl_command("list-jobs --no-pager", "alice"))
        su -l alice --shell /bin/sh -c $'XDG_RUNTIME_DIR=/run/user/`id -u` systemctl --user list-jobs --no-pager'

        Single quotes survive the surrounding `$'...'`:

        >>> print(BaseMachine._systemctl_command("show 'foo bar'", "alice"))
        su -l alice --shell /bin/sh -c $'XDG_RUNTIME_DIR=/run/user/`id -u` systemctl --user show \'foo bar\''
        """
        if user is None:
            return f"systemctl {q}"
        escaped = q.replace("'", "\\'")
        return (
            f"su -l {user} --shell /bin/sh -c "
            "$'XDG_RUNTIME_DIR=/run/user/`id -u` "
            f"systemctl --user {escaped}'"
        )

    def systemctl(self, q: str, user: str | None = None) -> tuple[int, str]:
        """
        Runs `systemctl` commands with optional support for
        `systemctl --user`

        ```py
        # run `systemctl list-jobs --no-pager`
        machine.systemctl("list-jobs --no-pager")

        # spawn a shell for `any-user` and run
        # `systemctl --user list-jobs --no-pager`
        machine.systemctl("list-jobs --no-pager", "any-user")
        ```
        """
        return self.execute(self._systemctl_command(q, user))

    def wait_for_unit(
        self,
        unit: str,
        user: str | None = None,
        timeout: Duration = dt.timedelta(minutes=15),
    ) -> None:
        """
        Wait for a systemd unit to get into "active" state.
        Throws exceptions on "failed" and "inactive" states as well as after
        timing out.
        """
        _warn_if_numeric_duration(timeout, "wait_for_unit")

        def check_active(_last_try: bool) -> bool:
            state = self.get_unit_property(unit, "ActiveState", user)
            if state == "failed":
                raise RequestedAssertionFailed(f'unit "{unit}" reached state "{state}"')

            if state == "inactive":
                status, jobs = self.systemctl("list-jobs --full 2>&1", user)
                if "No jobs" in jobs:
                    info = self.get_unit_info(unit, user)
                    if info["ActiveState"] == state:
                        raise RequestedAssertionFailed(
                            f'unit "{unit}" is inactive and there are no pending jobs'
                        )

            return state == "active"

        with self.nested(
            f"waiting for unit {unit}"
            + (f" with user {user}" if user is not None else "")
        ):
            retry(check_active, as_timedelta(timeout))

    def get_unit_info(self, unit: str, user: str | None = None) -> dict[str, str]:
        """
        Get a dictionary of systemd unit properties, as obtained via `systemctl show`.
        """
        status, lines = self.systemctl(f'--no-pager show "{unit}"', user)
        if status != 0:
            raise RequestedAssertionFailed(
                f'retrieving systemctl info for unit "{unit}"'
                + ("" if user is None else f' under user "{user}"')
                + f" failed with exit code {status}"
            )

        return dict(
            parsed
            for line in lines.split("\n")
            if (parsed := parse_systemctl_property(line)) is not None
        )

    def get_unit_property(
        self,
        unit: str,
        property: str,
        user: str | None = None,
    ) -> str:
        """
        Get the string value of a single systemd unit property
        """
        status, lines = self.systemctl(
            f'--no-pager show "{unit}" --property="{property}"',
            user,
        )
        if status != 0:
            raise RequestedAssertionFailed(
                f'retrieving systemctl property "{property}" for unit "{unit}"'
                + ("" if user is None else f' under user "{user}"')
                + f" failed with exit code {status}"
            )

        invalid_output_message = (
            f'systemctl show --property "{property}" "{unit}"'
            f"produced invalid output: {lines}"
        )

        parsed = parse_systemctl_property(lines)
        assert parsed is not None, invalid_output_message

        name, value = parsed
        assert name == property, invalid_output_message
        return value

    def require_unit_state(self, unit: str, require_state: str = "active") -> None:
        """
        Assert that the current state of a unit has a specific value. The default state is "active".
        """
        with self.nested(
            f"checking if unit '{unit}' has reached state '{require_state}'"
        ):
            info = self.get_unit_info(unit)
            state = info["ActiveState"]
            if state != require_state:
                raise RequestedAssertionFailed(
                    f"Expected unit '{unit}' to to be in state "
                    f"'{require_state}' but it is in state '{state}'"
                )

    def succeed(self, *commands: str, timeout: Duration | None = None) -> str:
        """
        Execute a shell command, raising an exception if the exit status is
        not zero, otherwise returning the standard output. Similar to `execute`,
        except that the timeout is `None` by default. See `execute` for details on
        command execution.
        """
        _warn_if_numeric_duration(timeout, "succeed")
        output = ""
        for command in commands:
            with self.nested(f"must succeed: {command}"):
                (status, out) = self.execute(command, timeout=timeout)
                if status != 0:
                    self.log(f"output: {out}")
                    raise RequestedAssertionFailed(
                        f"command `{command}` failed (exit code {status})"
                    )
                output += out
        return output

    def fail(self, *commands: str, timeout: Duration | None = None) -> str:
        """
        Like `succeed`, but raising an exception if the command returns a zero
        status.
        """
        _warn_if_numeric_duration(timeout, "fail")
        output = ""
        for command in commands:
            with self.nested(f"must fail: {command}"):
                (status, out) = self.execute(command, timeout=timeout)
                if status == 0:
                    raise RequestedAssertionFailed(
                        f"command `{command}` unexpectedly succeeded"
                    )
                output += out
        return output

    def wait_until_succeeds(
        self, command: str, timeout: Duration = dt.timedelta(minutes=15)
    ) -> str:
        """
        Repeat a shell command on 1-second intervals until it succeeds.
        Has a default timeout of 15 minutes which can be modified.
        Example:
            ```py
            import datetime as dt

            wait_until_succeeds(cmd, timeout=dt.timedelta(seconds=10))
            ```
        A bare number is still accepted and interpreted as a number of seconds.
        See `execute` for details on command execution.
        Throws an exception on timeout.
        """
        _warn_if_numeric_duration(timeout, "wait_until_succeeds")
        output = ""

        def check_success(_last_try: bool) -> bool:
            nonlocal output
            status, output = self.execute(command, timeout=timeout)
            return status == 0

        with self.nested(f"waiting for success: {command}"):
            retry(check_success, as_timedelta(timeout))
            return output

    def wait_until_fails(
        self, command: str, timeout: Duration = dt.timedelta(minutes=15)
    ) -> str:
        """
        Like `wait_until_succeeds`, but repeating the command until it fails.
        """
        _warn_if_numeric_duration(timeout, "wait_until_fails")
        output = ""

        def check_failure(_last_try: bool) -> bool:
            nonlocal output
            status, output = self.execute(command, timeout=timeout)
            return status != 0

        with self.nested(f"waiting for failure: {command}"):
            retry(check_failure, as_timedelta(timeout))
            return output

    def sleep(
        self,
        secs: dt.timedelta | int | None = None,
        duration: dt.timedelta | None = None,
    ) -> None:
        if secs is not None:
            if duration is not None:
                raise TypeError(
                    "sleep() got both 'duration' and 'secs'. Pass only 'duration'"
                )
            if not isinstance(secs, dt.timedelta):
                warnings.warn(
                    "sleep(): The 'secs' argument is deprecated. Use 'duration' instead.",
                )
            duration = as_timedelta(secs)

        if duration is None:
            raise TypeError("sleep() missing required argument 'duration'")

        # We want to sleep in *guest* time, not *host* time.
        self.succeed(f"sleep {as_seconds(duration)}")

    def wait_for_file(
        self, filename: str, timeout: Duration = dt.timedelta(minutes=15)
    ) -> None:
        """
        Waits until the file exists in the machine's file system.
        """
        _warn_if_numeric_duration(timeout, "wait_for_file")

        def check_file(_last_try: bool) -> bool:
            status, _ = self.execute(f"test -e {filename}")
            return status == 0

        with self.nested(f"waiting for file '{filename}'"):
            retry(check_file, as_timedelta(timeout))

    def get_window_names(self) -> list[str]:
        return self.succeed(
            r"xwininfo -root -tree | sed 's/.*0x[0-9a-f]* \"\([^\"]*\)\".*/\1/; t; d'"
        ).splitlines()

    def wait_for_window(
        self, regexp: str, timeout: Duration = dt.timedelta(minutes=15)
    ) -> None:
        """
        Wait until an X11 window has appeared whose name matches the given
        regular expression, e.g., `wait_for_window("Terminal")`.
        """
        _warn_if_numeric_duration(timeout, "wait_for_window")
        pattern = re.compile(regexp)

        def window_is_visible(last_try: bool) -> bool:
            names = self.get_window_names()
            if last_try:
                self.log(
                    f"Last chance to match {regexp} on the window list,"
                    + " which currently contains: "
                    + ", ".join(names)
                )
            return any(pattern.search(name) for name in names)

        with self.nested("waiting for a window to appear"):
            retry(window_is_visible, as_timedelta(timeout))

    @abstractmethod
    def send_key(
        self,
        key: str,
        delay: Duration | None = dt.timedelta(milliseconds=10),
        log: bool | None = True,
    ) -> None:
        """
        Simulate pressing a key or key chord, e.g.,
        `send_key("ctrl-alt-delete")`.

        Key names follow QEMU's sendkey vocabulary: `ret` means Enter and
        `spc` means Space. Named keys and modifiers are case-sensitive;
        use lowercase names, e.g. `f1` or `ctrl-alt-f1`. Literal characters
        preserve case: `F` types uppercase F, while `f` types lowercase f.
        See https://www.qemu.org/docs/master/interop/qemu-qmp-ref.html#enum-QKeyCode.

        Portable key names include printable ASCII characters, function keys,
        `tab`, `ret`, `esc`, `spc`, `backspace`, `delete`, `left`, `right`,
        `up`, `down`, and `kp_enter`. Chords may use the `ctrl`, `alt`,
        `shift`, `meta_l`, and `meta_r` modifiers. Machine backends may accept
        additional key names.
        """
        ...

    def send_chars(
        self, chars: str, delay: Duration | None = dt.timedelta(milliseconds=10)
    ) -> None:
        r"""
        Simulate typing a sequence of characters on the virtual keyboard,
        e.g., `send_chars("foobar\n")` will type the string `foobar`
        followed by the Enter key.
        """
        _warn_if_numeric_duration(delay, "send_chars")
        with self.nested(f"sending keys {repr(chars)}"):
            for char in chars:
                self.send_key(char, delay, log=False)

    @contextmanager
    def _managed_screenshot(self) -> Generator[Path]:
        """
        Take a screenshot and yield the path to its PPM file.
        The file will be deleted when leaving the generator.
        """
        raise MachineError(f"Screenshots are not supported by {type(self).__name__}")
        yield Path()

    def screenshot(self, filename: str) -> None:
        """
        Take a picture of the display of the machine, in PNG format.
        The screenshot will be available in the derivation output.
        """
        if "." not in filename:
            filename += ".png"
        if "/" not in filename:
            filename = os.path.join(self.out_dir, filename)

        with self.nested(
            f"making screenshot {filename}",
            {"image": os.path.basename(filename)},
        ):
            with self._managed_screenshot() as screenshot_path:
                ret = subprocess.run(
                    f"pnmtopng '{screenshot_path}' > '{filename}'", shell=True
                )
                if ret.returncode != 0:
                    raise MachineError(
                        f"{self.name}: Cannot convert screenshot (pnmtopng returned code {ret.returncode})"
                    )

    def get_screen_text_variants(self) -> list[str]:
        """
        Return a list of different interpretations of what is currently
        visible on the machine's screen using optical character
        recognition. The number and order of the interpretations is not
        specified and is subject to change, but if no exception is raised at
        least one will be returned.

        ::: {.note}
        This requires [`enableOCR`](#test-opt-enableOCR) to be set to `true`.
        :::
        """
        with self._managed_screenshot() as screenshot_path:
            return perform_ocr_variants_on_screenshot(screenshot_path)

    def get_screen_text(self) -> str:
        """
        Return a textual representation of what is currently visible on the
        machine's screen using optical character recognition.

        ::: {.note}
        This requires [`enableOCR`](#test-opt-enableOCR) to be set to `true`.
        :::
        """
        with self._managed_screenshot() as screenshot_path:
            return perform_ocr_on_screenshot(screenshot_path)

    def wait_for_text(
        self, regex: str, timeout: Duration = dt.timedelta(minutes=15)
    ) -> None:
        """
        Wait until the supplied regular expressions matches the textual
        contents of the screen by using optical character recognition (see
        `get_screen_text` and `get_screen_text_variants`).

        ::: {.note}
        This requires [`enableOCR`](#test-opt-enableOCR) to be set to `true`.
        :::
        """

        _warn_if_numeric_duration(timeout, "wait_for_text")

        def screen_matches(last_try: bool) -> bool:
            variants = self.get_screen_text_variants()
            for text in variants:
                if re.search(regex, text) is not None:
                    return True

            if last_try:
                self.log(f"Last OCR attempt failed. Text was: {variants}")

            return False

        with self.nested(f"waiting for {regex} to appear on screen"):
            retry(screen_matches, as_timedelta(timeout))

    def wait_for_open_port(
        self,
        port: int,
        addr: str = "localhost",
        timeout: Duration = dt.timedelta(minutes=15),
    ) -> None:
        """
        Wait until a process is listening on the given TCP port and IP address
        (default `localhost`).
        """
        _warn_if_numeric_duration(timeout, "wait_for_open_port")

        def port_is_open(_last_try: bool) -> bool:
            status, _ = self.execute(f"nc -z {addr} {port}")
            return status == 0

        with self.nested(f"waiting for TCP port {port} on {addr}"):
            retry(port_is_open, as_timedelta(timeout))

    def wait_for_open_unix_socket(
        self,
        addr: str,
        is_datagram: bool = False,
        timeout: Duration = dt.timedelta(minutes=15),
    ) -> None:
        """
        Wait until a process is listening on the given UNIX-domain socket
        (default to a UNIX-domain stream socket).
        """
        _warn_if_numeric_duration(timeout, "wait_for_open_unix_socket")

        nc_flags = [
            "-z",
            "-uU" if is_datagram else "-U",
        ]

        def socket_is_open(_last_try: bool) -> bool:
            status, _ = self.execute(f"nc {' '.join(nc_flags)} {addr}")
            return status == 0

        with self.nested(
            f"waiting for UNIX-domain {'datagram' if is_datagram else 'stream'} on '{addr}'"
        ):
            retry(socket_is_open, as_timedelta(timeout))

    def wait_for_closed_port(
        self,
        port: int,
        addr: str = "localhost",
        timeout: Duration = dt.timedelta(minutes=15),
    ) -> None:
        """
        Wait until nobody is listening on the given TCP port and IP address
        (default `localhost`).
        """
        _warn_if_numeric_duration(timeout, "wait_for_closed_port")

        def port_is_closed(_last_try: bool) -> bool:
            status, _ = self.execute(f"nc -z {addr} {port}")
            return status != 0

        with self.nested(f"waiting for TCP port {port} on {addr} to be closed"):
            retry(port_is_closed, as_timedelta(timeout))

    def start_job(self, jobname: str, user: str | None = None) -> tuple[int, str]:
        """
        Start systemd service.
        """
        return self.systemctl(f"start {jobname}", user)

    def stop_job(self, jobname: str, user: str | None = None) -> tuple[int, str]:
        """
        Stop systemd service.
        """
        return self.systemctl(f"stop {jobname}", user)

    def execute(
        self,
        command: str,
        check_return: bool = True,
        check_output: bool = True,
        timeout: Duration | None = dt.timedelta(minutes=15),
    ) -> tuple[int, str]:
        """
        Execute a shell command, returning a list `(status, stdout)`.

        Commands are run with `set -euo pipefail` set:

        -   If several commands are separated by `;` and one fails, the
            command as a whole will fail.

        -   For pipelines, the last non-zero exit status will be returned
            (if there is one; otherwise zero will be returned).

        -   Dereferencing unset variables fails the command.

        -   It will wait for stdout to be closed.

        If the command detaches, it must close stdout, as `execute` will wait
        for this to consume all output reliably. This can be achieved by
        redirecting stdout to stderr `>&2`, to `/dev/console`, `/dev/null` or
        a file. Examples of detaching commands are `sleep 365d &`, where the
        shell forks a new process that can write to stdout and `xclip -i`, where
        the `xclip` command itself forks without closing stdout.

        Takes an optional parameter `check_return` that defaults to `True`.
        Setting this parameter to `False` will not check for the return code
        and return -1 instead. This can be used for commands that shut down
        the machine and would therefore break the pipe that would be used for
        retrieving the return code.

        Has a default timeout of 15 minutes which can be modified.
        Example:
            ```py
            import datetime as dt

            execute(cmd, timeout=dt.timedelta(seconds=10))
            execute(cmd, timeout=None)
            ```
        A bare number is still accepted and interpreted as a number of seconds.
        """
        _warn_if_numeric_duration(timeout, "execute")
        self.run_callbacks()
        return self._execute(
            command=command,
            check_return=check_return,
            check_output=check_output,
            timeout=as_timedelta(timeout) if timeout is not None else None,
        )

    @abstractmethod
    def _execute(
        self,
        command: str,
        check_return: bool = True,
        check_output: bool = True,
        timeout: dt.timedelta | None = dt.timedelta(minutes=15),
    ) -> tuple[int, str]: ...

    def run_callbacks(self) -> None:
        for callback in self.callbacks:
            callback()

    def cleanup_statedir(self) -> None:
        shutil.rmtree(self.state_dir)
        self.log(f"deleting machine state directory {self.state_dir}")
        self.log("if you want to keep the machine state, pass --keep-machine-state")

    def copy_from_machine(self, source: str, target_dir: str = "") -> None:
        """Copy a file from the machine (specified by an in-machine source path) to a path
        relative to `$out`. The file is copied via the `shared_dir` shared among
        all the machines.
        """
        # Compute the source, target, and intermediate shared file names
        vm_src = Path(source)
        vm_intermediate = Path("/tmp/shared") / target_dir / vm_src.name
        intermediate = self.shared_dir / target_dir / vm_src.name
        # Copy the file to the shared directory inside machines
        self.succeed(make_command(["mkdir", "-p", vm_intermediate.parent]))
        self.succeed(make_command(["cp", "-r", vm_src, vm_intermediate]))
        abs_target = self.out_dir / target_dir / vm_src.name
        abs_target.parent.mkdir(exist_ok=True, parents=True)
        # Copy the file from the shared directory outside machines
        if intermediate.is_dir():
            shutil.copytree(intermediate, abs_target)
        else:
            shutil.copy(intermediate, abs_target)

    @warnings.deprecated("Use copy_from_machine() instead")
    def copy_from_vm(self, source: str, target_dir: str = "") -> None:
        self.copy_from_machine(source, target_dir)

    def copy_from_host_via_shell(self, source: str, target: str) -> None:
        """Copy a file from the host into the guest by piping it over the
        shell into the destination file. Works without host-guest shared folder.
        Prefer copy_from_host for whenever possible.
        """
        with open(source, "rb") as fh:
            content_b64 = base64.b64encode(fh.read()).decode()
            self.succeed(
                f"mkdir -p $(dirname {target})",
                f"echo -n {content_b64} | base64 -d > {target}",
            )

    def copy_from_host(self, source: str, target: str) -> None:
        """
        Copies a file from host to machine, e.g.,
        `copy_from_host("myfile", "/etc/my/important/file")`.

        The first argument is the file on the host. Note that the "host" refers
        to the environment in which the test driver runs, which is typically the
        Nix build sandbox.

        The second argument is the location of the file on the machine that will
        be written to.

        The file is copied via the `shared_dir` directory which is shared among
        all the machines (using a temporary directory).
        The access rights bits will mimic the ones from the host file and
        user:group will be root:root.
        """
        host_src = Path(source)
        vm_target = Path(target)
        with tempfile.TemporaryDirectory(dir=self.shared_dir) as shared_td:
            shared_temp = Path(shared_td)
            host_intermediate = shared_temp / host_src.name
            vm_shared_temp = Path("/tmp/shared") / shared_temp.name
            vm_intermediate = vm_shared_temp / host_src.name

            self.succeed(make_command(["mkdir", "-p", vm_shared_temp]))
            if host_src.is_dir():
                shutil.copytree(host_src, host_intermediate)
            else:
                shutil.copy(host_src, host_intermediate)
            self.succeed(make_command(["mkdir", "-p", vm_target.parent]))
            self.succeed(make_command(["cp", "-r", vm_intermediate, vm_target]))


class QemuMachine(BaseMachine):
    """A handle to the machine with this name, that also knows how to manage
    the machine lifecycle with the help of a start script / command."""

    name: str
    out_dir: Path
    shared_dir: Path
    state_dir: Path
    monitor_path: Path
    qmp_path: Path
    shell_path: Path

    start_command: QemuStartCommand

    process: subprocess.Popen | None
    pid: int | None
    monitor: socket.socket | None
    qmp_client: QMPSession | None
    shell: socket.socket | None
    serial_thread: threading.Thread | None

    vsock_guest: Path | None
    vsock_host: Path | None

    booted: bool
    connected: bool
    # Store last serial console lines for use
    # of wait_for_console_text
    last_lines: Queue = Queue()
    # Store all console output for full log retrieval
    full_console_log: list[str]

    efi_vars_path: Path
    efi_vars: EfiVars

    def __init__(
        self,
        out_dir: Path,
        tmp_dir: Path,
        start_command: str,
        logger: AbstractLogger,
        name: str | None = None,
        keep_machine_state: bool = False,
        callbacks: list[Callable] | None = None,
        vsock_guest: Path | None = None,
        vsock_host: Path | None = None,
    ) -> None:
        self.start_command = QemuStartCommand(start_command)
        super().__init__(
            out_dir=out_dir,
            name=name or self.start_command.machine_name,
            logger=logger,
            callbacks=callbacks,
            tmp_dir=tmp_dir,
            keep_machine_state=keep_machine_state,
        )

        self.full_console_log = []
        self.vsock_guest = vsock_guest
        self.vsock_host = vsock_host

        # set up directories
        self.monitor_path = self.state_dir / "monitor"
        self.qmp_path = self.state_dir / "qmp"
        self.shell_path = self.state_dir / "shell"

        self.process = None
        self.pid = None
        self.monitor = None
        self.qmp_client = None
        self.shell = None
        self.serial_thread = None

        self.booted = False
        self.connected = False

        self.efi_vars_path = self.state_dir / f"{self.name}-efi-vars.fd"
        self.efi_vars = EfiVars(self.efi_vars_path, self)

    def ssh_backdoor_command(self) -> str:
        assert self.vsock_host is not None
        return f"ssh -o User=root vsock-mux/{self.vsock_host}"

    def is_up(self) -> bool:
        return self.booted and self.connected

    def requires_sync(self) -> bool:
        # The guest has its own page cache. Without a sync, its dirty pages do
        # not get to the disk image.
        return True

    def wait_for_monitor_prompt(self) -> str:
        assert self.monitor is not None
        answer = ""
        while True:
            undecoded_answer = self.monitor.recv(1024)
            if not undecoded_answer:
                break
            answer += undecoded_answer.decode()
            if answer.endswith("(qemu) "):
                break
        return answer

    def send_monitor_command(self, command: str) -> str:
        """
        Send a command to the QEMU monitor. This allows attaching
        virtual USB disks to a running machine, among other things.
        """
        self.run_callbacks()
        message = f"{command}\n".encode()
        assert self.monitor is not None
        self.monitor.send(message)
        return self.wait_for_monitor_prompt()

    def _next_newline_closed_block_from_shell(self) -> str:
        assert self.shell
        output_buffer = []
        while True:
            # This receives up to 4096 bytes from the socket
            chunk = self.shell.recv(4096)
            if not chunk:
                # Probably a broken pipe, return the output we have
                break

            decoded = chunk.decode()
            output_buffer += [decoded]
            if decoded[-1] == "\n":
                break
        return "".join(output_buffer)

    def get_tty_text(self, tty: str) -> str:
        """
        Get the output printed to a given TTY.
        """
        status, output = self.execute(
            f"fold -w$(stty -F /dev/tty{tty} size | awk '{{print $2}}') /dev/vcs{tty}"
        )
        return output

    def wait_until_tty_matches(
        self, tty: str, regexp: str, timeout: Duration = dt.timedelta(minutes=15)
    ) -> None:
        """Wait until the visible output on the chosen TTY matches regular
        expression. Throws an exception on timeout.
        """
        _warn_if_numeric_duration(timeout, "wait_until_tty_matches")
        matcher = re.compile(regexp)

        def tty_matches(last_try: bool) -> bool:
            text = self.get_tty_text(tty)
            if last_try:
                self.log(
                    f"Last chance to match /{regexp}/ on TTY{tty}, "
                    f"which currently contains: {text}"
                )
            return len(matcher.findall(text)) > 0

        with self.nested(f"waiting for {regexp} to appear on tty {tty}"):
            retry(tty_matches, as_timedelta(timeout))

    def dump_tty_contents(self, tty: str) -> None:
        """Debugging: Dump the contents of the TTY<n>"""
        self.execute(f"fold -w 80 /dev/vcs{tty} | systemd-cat")

    @staticmethod
    def _shell_command(command: str, timeout: dt.timedelta | None) -> str:
        """Build the line that runs `command` over the shell of the machine.

        The command runs with strict shell options, and its output gets
        base64-encoded so that it can be read back as a single line:

        >>> print(QemuMachine._shell_command("echo 'hi'", dt.timedelta(seconds=10)))
        timeout 10.0 bash -c 'set -euo pipefail; echo '"'"'hi'"'"'' | (base64 -w 0; echo)
        >>> print(QemuMachine._shell_command("true", None).strip())
        bash -c 'set -euo pipefail; true' | (base64 -w 0; echo)
        """
        # Always run command with shell opts
        command = f"set -euo pipefail; {command}"

        timeout_str = ""
        if timeout is not None:
            timeout_str = f"timeout {timeout.total_seconds()}"

        # While sh is bash on NixOS, this is not the case for every distro.
        # We explicitly call bash here to allow for the driver to boot other distros as well.
        return f"{timeout_str} bash -c {shlex.quote(command)} | (base64 -w 0; echo)"

    def _execute(
        self,
        command: str,
        check_return: bool = True,
        check_output: bool = True,
        timeout: dt.timedelta | None = dt.timedelta(minutes=15),
    ) -> tuple[int, str]:
        self.connect()

        assert self.shell
        self.shell.send(f"{self._shell_command(command, timeout)}\n".encode())

        if not check_output:
            return (-2, "")

        # Get the output
        output = base64.b64decode(self._next_newline_closed_block_from_shell())

        if not check_return:
            return (-1, output.decode())

        # Get the return code
        self.shell.send(b"echo ${PIPESTATUS[0]}\n")
        rc = int(self._next_newline_closed_block_from_shell().strip())

        return (rc, output.decode(errors="replace"))

    @warnings.deprecated("Use the SSH backdoor instead")
    def shell_interact(self, address: str | None = None) -> None:
        """
        Allows you to directly interact with the guest shell. This should
        only be used during test development, not in production tests.
        Killing the interactive session with `Ctrl-d` or `Ctrl-c` also ends
        the guest session.
        """
        self.connect()

        if address is None:
            address = "READLINE,prompt=$ "
            self.log("Terminal is ready (there is no initial prompt):")

        assert self.shell
        try:
            subprocess.run(
                ["socat", address, f"FD:{self.shell.fileno()}"],
                pass_fds=[self.shell.fileno()],
            )
            # allow users to cancel this command without breaking the test
        except KeyboardInterrupt:
            pass

    def console_interact(self) -> None:
        """
        Allows you to directly interact with QEMU's stdin, by forwarding
        terminal input to the QEMU process.
        This is for use with the interactive test driver, not for production
        tests, which run unattended.
        Output from QEMU is only read line-wise. `Ctrl-c` kills QEMU and
        `Ctrl-d` closes console and returns to the test runner.
        """
        self.log("Terminal is ready (there is no prompt):")

        assert self.process
        assert self.process.stdin

        while True:
            try:
                char = sys.stdin.buffer.read(1)
            except KeyboardInterrupt:
                break
            if char == b"":  # ctrl+d
                self.log("Closing connection to the console")
                break
            self.send_console(char.decode())

    def wait_for_shutdown(self, timeout: dt.timedelta | None = None) -> None:
        """
        Wait for the VM to power off. This does *not* initiate a shutdown;
        that's usually done via `shutdown()`.
        """
        if not self.booted:
            return

        with self.nested("waiting for the VM to power off"):
            sys.stdout.flush()
            assert self.process
            self.process.wait(
                timeout=timeout.total_seconds() if timeout is not None else None
            )

            self.pid = None
            self.booted = False
            self.connected = False

    def wait_for_qmp_event(
        self,
        event_filter: Callable[[dict[str, Any]], bool],
        timeout: Duration = dt.timedelta(minutes=10),
    ) -> dict[str, Any]:
        """
        Wait for a QMP event which you can filter with the `event_filter` function.
        The function takes as an input a dictionary of the event and if it returns True, we return that event,
        if it does not, we wait for the next event and retry.

        It will skip all events received in the meantime, if you want to keep them,
        you have to do the bookkeeping yourself and store them somewhere.

        By default, it will wait up to 10 minutes.
        """
        _warn_if_numeric_duration(timeout, "wait_for_qmp_event")
        if self.qmp_client is None:
            raise RuntimeError("QMP API is not ready yet, is the VM ready?")

        timeout = as_timedelta(timeout)
        start = time.monotonic()
        while True:
            evt = self.qmp_client.wait_for_event(timeout=timeout)
            if event_filter(evt):
                return evt

            elapsed = dt.timedelta(seconds=time.monotonic() - start)
            if elapsed >= timeout:
                raise TimeoutError

    def wait_for_file(
        self, filename: str, timeout: Duration = dt.timedelta(minutes=15)
    ) -> None:
        """
        Waits until the file exists in the machine's file system.
        """
        _warn_if_numeric_duration(timeout, "wait_for_file")

        def check_file(_last_try: bool) -> bool:
            status, _ = self.execute(f"test -e {filename}")
            return status == 0

        with self.nested(f"waiting for file '{filename}'"):
            retry(check_file, as_timedelta(timeout))

    def connect(self) -> None:
        """
        Wait for a connection to the guest root shell
        """

        if self.connected:
            return

        with self.nested("waiting for the VM to finish booting"):
            self.start()

            assert self.shell

            tic = time.monotonic()
            sel = selectors.DefaultSelector()
            sel.register(self.shell, selectors.EVENT_READ)

            for _ in range(10):
                # We sent some data from the backdoor service running on the guest
                # to indicate that the backdoor shell is ready.
                # As soon as we read some data from the socket here, we assume that
                # our root shell is operational.
                if sel.select(timeout=30):
                    break
                self.log("Guest root shell did not produce any data yet...")
                self.log(
                    "  To debug, enter the VM and run 'systemctl status backdoor.service'."
                )
            else:
                raise RuntimeError("Shell did not start in time")

            while True:
                chunk = self.shell.recv(1024)
                if len(chunk) == 0:
                    raise RuntimeError("Shell disconnected")
                self.log(f"Guest shell says: {chunk!r}")
                # NOTE: for this to work, nothing must be printed after this line!
                if b"Spawning backdoor root shell..." in chunk:
                    break

            toc = time.monotonic()

            self.log("connected to guest root shell")
            self.log(f"(connecting took {toc - tic:.2f} seconds)")
            self.connected = True

    @contextmanager
    def _managed_screenshot(self) -> Generator[Path]:
        """
        Take a screenshot and yield the screenshot filepath.
        The file will be deleted when leaving the generator.
        """
        with tempfile.TemporaryDirectory() as tmpdir:
            screenshot_path: Path = Path(tmpdir) / "ppm"
            self.send_monitor_command(f"screendump {screenshot_path}")
            yield screenshot_path

    def wait_for_console_text(
        self, regex: str, timeout: Duration | None = None
    ) -> None:
        """
        Wait until the supplied regular expressions match a line of the
        serial console output.
        This method is useful when OCR is not possible or inaccurate.

        When this method returns, the console output that includes the match has already become part of get_console_log().
        """
        _warn_if_numeric_duration(timeout, "wait_for_console_text")
        # Buffer the console output, this is needed
        # to match multiline regexes.
        console = io.StringIO()

        def console_matches(_last_try: bool, block: bool = False) -> bool:
            nonlocal console
            try:
                while True:
                    # This will return as soon as possible and
                    # sleep 1 second.
                    console.write(self.last_lines.get(block=block))
                    console.seek(0)
                    matches = re.search(regex, console.read())
                    if matches is not None:
                        return True
            except queue.Empty:
                return False

        with self.nested(f"waiting for {regex} to appear on console"):
            if timeout is not None:
                retry(console_matches, as_timedelta(timeout))
            else:
                console_matches(False, block=True)

    def get_console_log(self) -> str:
        """
        Get the full console output from the machine since boot.
        Returns all serial console output as a single string.
        """
        return "\n".join(self.full_console_log)

    def send_key(
        self,
        key: str,
        delay: Duration | None = dt.timedelta(milliseconds=10),
        log: bool | None = True,
    ) -> None:
        _warn_if_numeric_duration(delay, "send_key")
        key = CHAR_TO_KEY.get(key, key)
        context = self.nested(f"sending key {repr(key)}") if log else nullcontext()
        with context:
            self.send_monitor_command(f"sendkey {key}")
            if delay is not None:
                time.sleep(as_seconds(delay))

    def send_console(self, chars: str) -> None:
        r"""
        Send keys to the kernel console. This allows interaction with the systemd
        emergency mode, for example. Takes a string that is sent, e.g.,
        `send_console("\n\nsystemctl default\n")`.
        """
        assert self.process
        assert self.process.stdin
        self.process.stdin.write(chars.encode())
        self.process.stdin.flush()

    def start(self, allow_reboot: bool = False) -> None:
        """
        Start the virtual machine. This method is asynchronous --- it does
        not wait for the machine to finish booting.
        """
        if self.booted:
            return

        self.log("starting vm")

        def clear(path: Path) -> Path:
            if path.exists():
                path.unlink()
            return path

        def create_socket(path: Path) -> socket.socket:
            s = socket.socket(family=socket.AF_UNIX, type=socket.SOCK_STREAM)
            s.bind(str(path))
            s.listen(1)
            s.setblocking(False)
            return s

        monitor_socket = create_socket(clear(self.monitor_path))
        shell_socket = create_socket(clear(self.shell_path))
        self.process = self.start_command.run(
            self.state_dir,
            self.shared_dir,
            self.monitor_path,
            self.qmp_path,
            self.shell_path,
            allow_reboot,
            self.efi_vars_path,
            self.vsock_guest,
        )

        def accept_or_fail(sock: socket.socket, name: str) -> socket.socket:
            """Accept a connection on a socket, polling the status to check
            if the QEMU process is still alive. Without this, socket.accept()
            would block forever if QEMU exits before connecting.
            """
            assert self.process
            sel = selectors.DefaultSelector()
            sel.register(sock, selectors.EVENT_READ)
            attempts = 0
            while True:
                readable = sel.select(1)
                if readable:
                    conn, _ = sock.accept()
                    # accept() inherits O_NONBLOCK on darwin
                    conn.setblocking(True)
                    return conn
                rc = self.process.poll()
                if rc is not None:
                    output = ""
                    if self.process.stdout:
                        output = self.process.stdout.read().decode(errors="ignore")
                    raise MachineError(
                        f"{self.name}: QEMU process exited with code {rc} before connecting to {name} socket.\n{output}"
                    )
                attempts += 1
                if attempts % 30 == 0:
                    self.logger.warning(
                        f"{self.name}: still waiting for QEMU connection on {name} socket (attempts={attempts})"
                    )

        self.monitor = accept_or_fail(monitor_socket, "monitor")
        self.shell = accept_or_fail(shell_socket, "shell")
        self.qmp_client = QMPSession.from_path(self.qmp_path)

        # Store last serial console lines for use
        # of wait_for_console_text
        self.last_lines: Queue = Queue()
        # Re-initialize (if this is not the first start)
        self.full_console_log: list[str] = []

        def process_serial_output() -> None:
            assert self.process
            assert self.process.stdout
            for _line in self.process.stdout:
                # Ignore undecodable bytes that may occur in boot menus
                line = _line.decode(errors="ignore").replace("\r", "").rstrip()
                self.full_console_log.append(line)
                # Put on queue after adding to full_console_log to guarantee ordering
                self.last_lines.put(line)
                self.log_serial(line)

        self.serial_thread = threading.Thread(target=process_serial_output)
        self.serial_thread.start()

        self.wait_for_monitor_prompt()

        self.pid = self.process.pid
        self.booted = True

        self.log(f"QEMU running (pid {self.pid})")

    def shutdown(self) -> None:
        """
        Shut down the machine, waiting for the VM to exit.
        """
        if not self.booted:
            return

        assert self.shell
        self.shell.send(b"poweroff\n")
        self.wait_for_shutdown()

    def crash(self) -> None:
        """
        Simulate a sudden power failure, by telling the VM to exit immediately.
        """
        if not self.booted:
            return

        self.log("forced crash")
        self.send_monitor_command("quit")
        self.wait_for_shutdown()

    def reboot(self) -> None:
        """Press Ctrl+Alt+Delete in the guest.

        Prepares the machine to be reconnected which is useful if the
        machine was started with `allow_reboot = True`
        """
        self.send_key("ctrl-alt-delete")
        self.connected = False

    def wait_for_x(self, timeout: Duration = dt.timedelta(minutes=15)) -> None:
        """
        Wait until it is possible to connect to the X server.
        """
        _warn_if_numeric_duration(timeout, "wait_for_x")

        # Keep this separate from nspawn's authenticated X probe: QEMU tests may
        # install the session user's Xauthority cookie only after this returns.
        def check_x(_last_try: bool) -> bool:
            cmd = (
                "journalctl -b SYSLOG_IDENTIFIER=systemd | "
                + 'grep "Reached target Current graphical"'
            )
            status, _ = self.execute(cmd)
            if status != 0:
                return False
            status, _ = self.execute("[ -e /tmp/.X11-unix/X0 ]")
            return status == 0

        with self.nested("waiting for the X11 server"):
            retry(check_x, as_timedelta(timeout))

    def forward_port(self, host_port: int = 8080, guest_port: int = 80) -> None:
        """
        Forward a TCP port on the host to a TCP port on the guest.
        Useful during interactive testing.
        """
        self.send_monitor_command(f"hostfwd_add tcp::{host_port}-:{guest_port}")

    def block(self) -> None:
        """
        Simulate unplugging the Ethernet cable that connects the machine to
        the other machines.
        This happens by shutting down eth1 (the multicast interface used to talk
        to the other VMs). eth0 is kept online to still enable the test driver
        to communicate with the machine.
        """
        self.send_monitor_command("set_link virtio-net-pci.1 off")

    def unblock(self) -> None:
        """
        Undo the effect of `block`.
        """
        self.send_monitor_command("set_link virtio-net-pci.1 on")

    def release(self) -> None:
        if self.pid is None:
            return
        self.logger.info(f"kill QemuMachine (pid {self.pid})")
        assert self.process
        assert self.shell
        assert self.monitor
        assert self.serial_thread

        self.process.terminate()
        self.shell.close()
        self.monitor.close()
        self.serial_thread.join()

        if self.qmp_client:
            self.qmp_client.close()

    def switch_root(self) -> None:
        """
        Transition from stage 1 to stage 2. This requires the
        machine to be configured with `testing.initrdBackdoor = true`.
        """
        self.wait_for_unit("initrd.target")
        self.execute(
            "systemctl isolate --no-block initrd-switch-root.target 2>/dev/null >/dev/null",
            check_return=False,
            check_output=False,
        )
        self.connected = False
        self.connect()

    def dump_efi_vars(self) -> None:
        for var in self.read_efi_vars():
            var.print()

    def read_efi_vars(self) -> list[EfiVariable]:
        config = self.efi_vars.read_content()
        if not config:
            return []

        out = []
        for vendor, variables in config.items():
            for name, v in variables.items():
                out.append(v)

        return out

    def create_efi_vars(self) -> None:
        self.efi_vars.create_empty()

    def write_efi_vars(self, add: list[EfiVariable]) -> None:
        self.efi_vars.write(add)


class NspawnMachine(BaseMachine):
    """
    A handle to a systemd-nspawn container machine with this name, that also
    knows how to manage the machine lifecycle with the help of a start script / command.
    """

    start_command: str
    tmp_dir: Path
    process: subprocess.Popen | None
    pid: int | None

    machine_sock_path: Path
    machine_sock: socket.socket | None
    notify_thread: threading.Thread | None
    vnc: NspawnVnc | None

    @staticmethod
    def _machine_name_from_start_command(start_command: str) -> str:
        """Extract the machine name from a start script of a container.

        >>> NspawnMachine._machine_name_from_start_command(
        ...     "/nix/store/hash-container/bin/run-foo-nspawn"
        ... )
        'foo'
        >>> NspawnMachine._machine_name_from_start_command("run-foo-bar-nspawn")
        'foo-bar'
        >>> NspawnMachine._machine_name_from_start_command("/some/script")
        Traceback (most recent call last):
        AssertionError: Could not extract node name from /some/script
        """
        match = re.search("run-(.+)-nspawn", os.path.basename(start_command))
        assert match is not None, f"Could not extract node name from {start_command}"
        return match.group(1)

    def __init__(
        self,
        out_dir: Path,
        name: str | None,
        start_command: str,
        tmp_dir: Path,
        logger: AbstractLogger,
        callbacks: list[Callable] | None = None,
        keep_machine_state: bool = False,
        vnc: NspawnVncConfiguration | None = None,
    ):
        # TODO: don't compute `name` from `start_command` path, instead thread it down explicitly.
        # See analogous TODO in `QemuStartCommand::machine_name`.
        super().__init__(
            out_dir=out_dir,
            name=name or self._machine_name_from_start_command(start_command),
            logger=logger,
            callbacks=callbacks,
            tmp_dir=tmp_dir,
            keep_machine_state=keep_machine_state,
        )

        self.start_command = start_command
        self.vnc_configuration = vnc
        self.vnc = None
        self.process = None
        self.notify_thread = None
        # State maintained by the notify-socket drainer thread (see
        # `_drain_notify_socket`). Guarded by `_notify_lock`.
<<<<<<< HEAD
<<<<<<< HEAD
        self._notify_lock = threading.Lock()
=======
<<<<<<< HEAD
        self._notify_lock = threading.Lock()
=======
        self._notify_lock = threading.Condition()
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        self._notify_lock = threading.Condition()
=======
        self._notify_lock = threading.Lock()
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        self._notify_ready = False
        self._notify_leader_pid: int | None = None

        self.machine_sock_path = self.tmp_dir / f"{self.name}-nspawn.sock"

    def wait_for_x(self, timeout: Duration = dt.timedelta(minutes=15)) -> None:
        """
        Wait until it is possible to connect to the X server.
        """
        _warn_if_numeric_duration(timeout, "wait_for_x")

        def check_x(_last_try: bool) -> bool:
            status, _ = self.execute("xwininfo -root >/dev/null")
            return status == 0

        with self.nested("waiting for the X11 server"):
            retry(check_x, as_timedelta(timeout))

    @staticmethod
    def _xdotool_command(key: str) -> str:
        """Build the xdotool command that presses a QEMU-style key.

        Literal characters get typed to avoid key syntax, e.g. "+" as a chord
        separator:

        >>> print(NspawnMachine._xdotool_command("a"))
        xdotool type --clearmodifiers --delay 0 -- a
        >>> print(NspawnMachine._xdotool_command("+"))
        xdotool type --clearmodifiers --delay 0 -- +

        Everything else is a key chord:

        >>> print(NspawnMachine._xdotool_command("ctrl-alt-ret"))
        xdotool key --clearmodifiers ctrl+alt+Return
        >>> print(NspawnMachine._xdotool_command("\\n"))
        xdotool key --clearmodifiers Return
        """
        if len(key) == 1 and key.isprintable():
            return make_command(
                ["xdotool", "type", "--clearmodifiers", "--delay", 0, "--", key]
            )
        return make_command(
            ["xdotool", "key", "--clearmodifiers", xdotool_key_sequence(key)]
        )

    def send_key(
        self,
        key: str,
        delay: Duration | None = dt.timedelta(milliseconds=10),
        log: bool | None = True,
    ) -> None:
        _warn_if_numeric_duration(delay, "send_key")
        context = self.nested(f"sending key {repr(key)}") if log else nullcontext()
        with context:
            self.succeed(self._xdotool_command(key))
            if delay is not None:
                time.sleep(as_seconds(delay))

    @contextmanager
    def _managed_screenshot(self) -> Generator[Path]:
        # xwd writes inside the container and xwdtopnm reads on the host, so
        # the intermediate files must live in their shared directory.
        with tempfile.TemporaryDirectory(dir=self.shared_dir) as shared_td:
            shared_path = Path(shared_td)
            xwd_path = shared_path / "screen.xwd"
            ppm_path = shared_path / "screen.ppm"
            machine_xwd_path = Path("/tmp/shared") / shared_path.name / xwd_path.name

            self.succeed(
                make_command(
                    [
                        "xwd",
                        "-root",
                        "-silent",
                        "-out",
                        machine_xwd_path,
                    ]
                )
            )
            with ppm_path.open("wb") as ppm:
                ret = subprocess.run(["xwdtopnm", xwd_path], stdout=ppm)
            if ret.returncode != 0:
                raise MachineError(
                    f"{self.name}: Cannot convert screenshot (xwdtopnm returned code {ret.returncode})"
                )
            yield ppm_path

    def ssh_backdoor_command(self) -> str:
        # documented in systemd-ssh-generator(8) and https://systemd.io/CONTAINER_INTERFACE/
        socket_path = f"/run/systemd/nspawn/{self.name}/unix-export/ssh"
        proxy_cmd = f"socat - UNIX-CLIENT:{socket_path}"
        return f'ssh -o User=root -o ProxyCommand="{proxy_cmd}" bash'

    def release(self) -> None:
        self._stop_vnc()

        if self.process is None:
            return

        if self.machine_sock:
            self.machine_sock.close()

        self.logger.info(f"kill NspawnMachine (pid {self.process.pid})")
        self.process.terminate()
        # Wait for the wrapper to finish its context-manager cleanups
        # (veth/bridge/netns teardown) before returning, so the driver's
        # subsequent vlan teardown does not race against it.
        try:
            self.process.wait(timeout=30)
        except subprocess.TimeoutExpired:
            self.logger.error(
                f"NspawnMachine {self.name} (pid {self.process.pid}) did not exit after SIGTERM; sending SIGKILL"
            )
            self.process.kill()
            self.process.wait()
        self.process = None

    def is_up(self) -> bool:
        return self.process is not None

    def requires_sync(self) -> bool:
        # The container uses the page cache of the host, thus the host sees its
        # writes without a sync. sync() is not namespaced: it waits for the
        # writeback of all disks of the host.
        return False

    @staticmethod
    def _parse_sd_notify(data: bytes) -> tuple[bool, int | None]:
        """Extract readiness and the leader PID from an `sd_notify` datagram.

        >>> NspawnMachine._parse_sd_notify(b"READY=1\\n")
        (True, None)
        >>> NspawnMachine._parse_sd_notify(b"X_NSPAWN_LEADER_PID=42\\n")
        (False, 42)
        >>> NspawnMachine._parse_sd_notify(b"X_NSPAWN_LEADER_PID=42\\nREADY=1\\n")
        (True, 42)
        >>> NspawnMachine._parse_sd_notify(b"STATUS=Starting up\\n")
        (False, None)
        """
        ready = False
        leader_pid = None
        for line in data.decode(errors="replace").splitlines():
            if line == "READY=1":
                ready = True
            if line.startswith("X_NSPAWN_LEADER_PID="):
                leader_pid = int(line.split("=")[1])
        return ready, leader_pid

    def _drain_notify_socket(self) -> None:
        """Continuously drain the container's `sd_notify` socket (NOTIFY_SOCKET)
        for the whole lifetime of the container, recording readiness and the
        leader PID as they arrive.

        Draining must not stop after boot: the container's PID 1 re-sends
        `READY=1` on every `systemctl daemon-reexec` (the same Manager.Reexecute
        that switch-to-configuration issues on a systemd change). If nothing
        reads the socket, its receive buffer fills and PID 1 blocks in
        `sendmsg()` to NOTIFY_SOCKET while re-executing -- it never finishes
        re-initializing, and every later `systemctl` call inside the container
        hangs or fails with `Transport endpoint is not connected`.
        """
        assert self.machine_sock is not None
        sock = self.machine_sock
        proc = self.process
        assert proc is not None
        # Bound the thread to the container's lifetime: on
        # `wait_for_shutdown()` only non-None `proc.poll()` ends the loop.
        # On exit of PID 1, any datagrams still queued are stale, so drop them.
        while proc.poll() is None:
            try:
                # Block (with a timeout so we notice the container exiting)
                # rather than busy-poll; we just need to keep the buffer empty.
                sock.settimeout(0.5)
                data, _ = sock.recvfrom(4096)
            except (TimeoutError, BlockingIOError):
                continue
            except OSError:
                break
            ready, leader_pid = self._parse_sd_notify(data)
            if ready or leader_pid is not None:
                with self._notify_lock:
                    if ready:
                        self._notify_ready = True
                    if leader_pid is not None:
                        self._notify_leader_pid = leader_pid
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
                    self._notify_lock.notify_all()
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
                    self._notify_lock.notify_all()
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    @cached_property
    def get_systemd_process(self) -> int:
        """Block until startup is complete and return the PID of the container's systemd process.

        Readiness and the leader PID are reported over NOTIFY_SOCKET, which is
        drained by `_drain_notify_socket` (started in `start()`); we just wait
        for that thread to record both.
        """
        assert self.process is not None

        start_time = time.monotonic()
        last_warning = start_time
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        delay = 0.01
        max_delay = 0.5

        # Poll the socket until we have the container leader PID
<<<<<<< HEAD
=======
=======

        # Wait for the notify thread to record the container leader PID
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======

        # Wait for the notify thread to record the container leader PID
=======
        delay = 0.01
        max_delay = 0.5

        # Poll the socket until we have the container leader PID
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        while True:
            if self.process.poll() is not None:
                raise MachineError(
                    f"{self.name}: systemd-nspawn process exited unexpectedly"
                )

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
            with self._notify_lock:
                is_ready = self._notify_ready
                container_pid = self._notify_leader_pid
            if is_ready and container_pid is not None:
                return container_pid

<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
            # Print periodic warnings every 10s so the user knows we aren't deadlocked
            now = time.monotonic()
            if now - last_warning > 10.0:
                self.log(
                    f"still waiting for container '{self.name}' to reach ready state..."
                )
                last_warning = now

<<<<<<< HEAD
<<<<<<< HEAD
            time.sleep(delay)
            delay = min(delay * 2, max_delay)
=======
<<<<<<< HEAD
<<<<<<< HEAD
            time.sleep(delay)
            delay = min(delay * 2, max_delay)
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
            with self._notify_lock:
                is_ready = self._notify_ready
                container_pid = self._notify_leader_pid
                if is_ready and container_pid is not None:
                    return container_pid
                # Wake on notify, keeping the exit check
                self._notify_lock.wait(timeout=0.5)
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
            time.sleep(delay)
            delay = min(delay * 2, max_delay)
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    def _execute(
        self,
        command: str,
        check_return: bool = True,
        check_output: bool = True,
        timeout: dt.timedelta | None = dt.timedelta(minutes=15),
    ) -> tuple[int, str]:
        self.start()

        container_pid = self.get_systemd_process
        nsenter = shutil.which("nsenter")
        assert nsenter is not None

        # Sourcing /etc/profile on every call of `_execute` ensures a correct shell
        # environment (correct PATH, etc.). This is slower than the QEMU version.
        #
        # NOTE If the test calls switch-to-configuration (with a differently configured specialization)
        # this will use the /etc/profile of the new specialisation while `QemuMachine` nodes
        # will continue to use the original /etc/profile.
        command = (
            "set -eo pipefail; "
            "export USER=root HOME=/root DISPLAY=:0.0; "
            f"source /etc/profile; set -u; {command}"
        )

        cp = subprocess.run(
            [
                nsenter,
                "--target",
                str(container_pid),
                "--mount",
                "--uts",
                "--ipc",
                "--net",
                "--pid",
                "--cgroup",
                "/bin/sh",
                "-c",
                command,
            ],
            env={},
            timeout=timeout.total_seconds() if timeout is not None else None,
            stdout=subprocess.PIPE,
            text=True,
        )
        return (cp.returncode, cp.stdout)

    def _stream_journal(self) -> None:
        assert self.process is not None, "Container not started"
        journal_path = self.state_dir / "var/log/journal"

        # Grab a reference to the process here so we can continue polling
        # the container process to see if it has exited.
        proc = self.process

        # 1. Wait for the directory to actually be created by the container
        self.log(f"Waiting for journal at {journal_path}...")
        warn_after = 10
        attempts = 0
        while not journal_path.exists():
            if proc.poll() is not None:
                self.log(f"Error: Journal directory {journal_path} never appeared.")
                return
            time.sleep(1)
            attempts += 1
            if attempts == warn_after:
                self.log(f"Still waiting for journal at {journal_path}...")

        # 2. Start the journalctl process
        # Using a loop here handles cases where journalctl might exit unexpectedly
        while proc.poll() is None:  # While the container is still running
            with subprocess.Popen(
                [
                    "journalctl",
                    "--follow",
                    f"--directory={journal_path}",
                    "--lines=all",
                    "--output=short-monotonic",
                ],
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1,  # Line buffered.
            ) as log_proc:
                assert log_proc.stdout is not None, (
                    "Failed to capture journalctl output"
                )
                try:
                    for line in iter(log_proc.stdout.readline, ""):
                        if line:
                            self.log_serial(line.rstrip())
                        if proc.poll() is not None:
                            break
                except Exception as e:
                    self.log(f"Error while reading journalctl output: {e}")
                finally:
                    log_proc.terminate()
                    log_proc.wait()

            # If we reach here, journalctl stopped while the container is still running.
            # Wait a moment before retrying to avoid CPU pegging if something is wrong.
            if proc.poll() is None:
                time.sleep(1)

    def start(self) -> None:
        """
        Start the systemd-nspawn container. This method is asynchronous --- it does
        not wait for the container to finish booting.
        """
        if self.process is not None:
            return

        if self.machine_sock_path is not None and self.machine_sock_path.exists():
            self.machine_sock_path.unlink()

        self.machine_sock = socket.socket(family=socket.AF_UNIX, type=socket.SOCK_DGRAM)
        self.machine_sock.bind(str(self.machine_sock_path))

        self.process = subprocess.Popen(
            [self.start_command],
            cwd=self.state_dir,
            env={
                "RUN_NSPAWN_ROOT_DIR": str(self.state_dir),
                "RUN_NSPAWN_SHARED_DIR": str(self.shared_dir),
                "NOTIFY_SOCKET": self.machine_sock_path.as_posix(),
            },
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
        )

        self.log(f"systemd-nspawn running (pid {self.process.pid})")

        # Keep the notify socket drained for the container's whole lifetime, so
        # PID 1 never blocks re-sending `READY=1` on `daemon-reexec`.
        self.notify_thread = threading.Thread(
            target=self._drain_notify_socket, daemon=True
        )
        self.notify_thread.start()

        journal_thread = threading.Thread(target=self._stream_journal, daemon=True)
        journal_thread.start()

        if self.vnc_configuration is not None:
            if any(name in os.environ for name in ("DISPLAY", "WAYLAND_DISPLAY")):
                self.vnc = NspawnVnc(self, self.vnc_configuration)
                self.vnc.start()
            else:
                self.log("no graphical host display available; VNC viewer disabled")

    def _stop_vnc(self) -> None:
        if self.vnc is not None:
            self.vnc.stop()
            self.vnc = None

    def shutdown(self) -> None:
        """
        Shut down the container, waiting for it to exit.
        """
        if self.process is None:
            return
        self.systemctl("poweroff")
        self.wait_for_shutdown()

    def wait_for_shutdown(self, timeout: dt.timedelta | None = None) -> None:
        """
        Wait for the container to power off. This does *not* initiate a shutdown;
        that's usually done via `shutdown()`.
        """
        if self.process is None:
            return

        with self.nested("waiting for the container to power off"):
            self.process.wait(
                timeout=timeout.total_seconds() if timeout is not None else None
            )
            self.process = None
            self._stop_vnc()


class MachineDeprecationWrapper:
    def __init__(self, msg: str, machine: QemuMachine | NspawnMachine):
        self.msg = msg
        self.machine = machine

    def __getattribute__(self, name: str):
        if name in ("msg", "machine"):
            return object.__getattribute__(self, name)
        typename = self.machine.__class__.__name__
        warnings.warn(
            f"invoking '{typename}.{name}' is deprecated: {self.msg}",
        )
        return self.machine.__getattribute__(name)
