"""Exercise the packaged Nebular sidecar offline, the way the app launches it."""

import hashlib
import json
import os
from pathlib import Path
import selectors
import subprocess
import sys
import tempfile
import time

service = Path(sys.argv[1])
payload = Path(sys.argv[2])


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


# The app authenticates the sidecar runtime and every payload file by SHA-256
# before it spawns the service; fixup must not have changed any of them.
manifest = json.loads((payload / "manifest.json").read_text())
assert manifest["runtime"]["sha256"] == sha256(service), "sidecar runtime changed"
assert manifest["runtime"]["size"] == service.stat().st_size, "sidecar runtime size changed"
for record in manifest["files"]:
    member = payload / record["path"]
    assert member.is_file() and not member.is_symlink(), record["path"]
    assert sha256(member) == record["sha256"], f"payload file changed: {record['path']}"
print(f"Nebular: sidecar runtime and {len(manifest['files'])} payload files match the manifest")

# Same command line, working directory and environment as sidecar/process.rs.
with tempfile.TemporaryDirectory() as td:
    work = Path(td)
    pending = bytearray()
    proc = subprocess.Popen(
        [str(service), str(payload / manifest["entrypoint"])],
        cwd=payload,
        env={"LANG": "C", "LC_ALL": "C", "TZ": "UTC", "TMPDIR": str(work)},
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
    )
    sel = selectors.DefaultSelector()
    sel.register(proc.stdout, selectors.EVENT_READ)

    def send(method, params, ident=None):
        message = {"jsonrpc": "2.0", "method": method, "params": params}
        if ident is not None:
            message["id"] = ident
        proc.stdin.write((json.dumps(message) + "\n").encode())
        proc.stdin.flush()

    def receive(ident, timeout=30):
        deadline = time.monotonic() + timeout
        while True:
            while b"\n" in pending:
                frame, _, rest = pending.partition(b"\n")
                pending[:] = rest
                message = json.loads(frame)
                if message.get("id") == ident:
                    assert "error" not in message, message
                    return message["result"]
            remaining = deadline - time.monotonic()
            assert remaining > 0 and sel.select(remaining), f"{ident}: timed out"
            chunk = os.read(proc.stdout.fileno(), 65536)
            assert chunk, f"{ident}: service closed stdout"
            pending.extend(chunk)

    try:
        send(
            "initialize",
            {
                "protocol": "tfsb.studio",
                "minVersion": "1.2",
                "maxVersion": "1.2",
                "client": {"name": "nixpkgs-smoke-test", "version": "1"},
                "capabilities": {"progress": False, "cancellation": True},
            },
            "init",
        )
        init = receive("init")
        # The checks sidecar/supervisor.rs applies before it adopts a session.
        assert init["protocol"] == "tfsb.studio" and init["selectedVersion"] == "1.2", init
        assert init["server"] == {"name": "tfsb-studio-service", "version": "0.1.0"}, init
        nonce = init["sessionNonce"]
        assert len(nonce) == 43, nonce
        send("initialized", {"sessionNonce": nonce})
        send("shutdown", {"sessionNonce": nonce}, "shutdown")
        assert receive("shutdown") is None
        send("exit", {})
        proc.stdin.close()
        assert proc.wait(timeout=30) == 0
    finally:
        sel.close()
        if proc.poll() is None:
            proc.kill()
            proc.wait(timeout=10)
        proc.stdout.close()
print("Nebular: sidecar protocol 1.2 initialize and shutdown passed")
