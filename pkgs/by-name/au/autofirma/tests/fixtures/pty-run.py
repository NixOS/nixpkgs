#!/usr/bin/env python3
"""Self-contained PTY test helper for AutoFirma package tests.

The child receives a real controlling terminal on stdin while stdout and stderr
remain separate captured pipes. Prompts are synchronized from stderr; responders
send passwords, Ctrl-D (EOF) or Ctrl-C cancellation bytes to the terminal.
Bounded timeouts kill the whole child process group and reap it.
"""

import fcntl
import os
import pty
import select
import signal
import subprocess
import termios
import time
from types import SimpleNamespace


def run_pty(argv, env, cwd=None, responder=None, timeout=30):
    """Run argv with stdin on a PTY and stdout/stderr on separate pipes.

    responder(stderr_bytes, stdout_bytes, tty_bytes) is called after every read
    and may return bytes to write to the PTY master or None. It is responsible
    for tracking which prompts it already answered.
    """
    master, slave = pty.openpty()
    before = termios.tcgetattr(slave)
    echo_disabled_seen = False

    def preexec():
        os.setsid()
        fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

    proc = subprocess.Popen(
        argv,
        stdin=slave,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        env=env,
        cwd=cwd,
        preexec_fn=preexec,
        close_fds=True,
    )
    os.close(slave)
    os.set_blocking(master, False)
    out = bytearray()
    err = bytearray()
    tty = bytearray()
    fds = [proc.stdout.fileno(), proc.stderr.fileno(), master]
    start = time.monotonic()
    timed_out = False
    rc = None
    try:
        while True:
            if time.monotonic() - start > timeout:
                timed_out = True
                try:
                    os.killpg(proc.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
                break
            readable, _, _ = select.select(fds, [], [], 0.05)
            for fd in readable:
                try:
                    data = os.read(fd, 4096)
                except OSError:
                    data = b""
                if not data:
                    if fd in fds:
                        fds.remove(fd)
                    continue
                if fd == master:
                    tty.extend(data)
                elif fd == proc.stdout.fileno():
                    out.extend(data)
                else:
                    err.extend(data)
            try:
                attrs = termios.tcgetattr(master)
                if not (attrs[3] & termios.ECHO):
                    echo_disabled_seen = True
            except OSError:
                pass
            if responder is not None:
                action = responder(bytes(err), bytes(out), bytes(tty))
                if action:
                    try:
                        os.write(master, action)
                    except OSError:
                        pass
            if proc.poll() is not None:
                break
        if timed_out:
            try:
                rc = proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                rc = None
        else:
            try:
                rc = proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                timed_out = True
                try:
                    os.killpg(proc.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
                rc = proc.wait(timeout=5)
        deadline = time.monotonic() + 0.5
        while time.monotonic() < deadline:
            readable, _, _ = select.select(fds, [], [], 0.05)
            if not readable:
                break
            for fd in readable:
                try:
                    data = os.read(fd, 4096)
                except OSError:
                    data = b""
                if not data:
                    if fd in fds:
                        fds.remove(fd)
                    continue
                if fd == master:
                    tty.extend(data)
                elif fd == proc.stdout.fileno():
                    out.extend(data)
                else:
                    err.extend(data)
    finally:
        if proc.poll() is None:
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            proc.wait(timeout=5)
        try:
            after = termios.tcgetattr(master)
        except OSError:
            after = before
        try:
            os.close(master)
        except OSError:
            pass
        try:
            proc.stdout.close()
        except Exception:
            pass
        try:
            proc.stderr.close()
        except Exception:
            pass

    echo_restored = bool(after[3] & termios.ECHO)
    initial_echo = bool(before[3] & termios.ECHO)
    return SimpleNamespace(
        rc=rc,
        stdout=bytes(out),
        stderr=bytes(err),
        tty=bytes(tty),
        timed_out=timed_out,
        echo_disabled_seen=echo_disabled_seen,
        echo_restored=echo_restored,
        initial_echo=initial_echo,
    )
