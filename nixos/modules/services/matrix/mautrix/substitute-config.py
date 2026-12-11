import json
import os
import re
import sys

VAR_RE = re.compile(
    r"\$\$|\$([A-Za-z_][A-Za-z0-9_]*)|(?:\$\{([A-Za-z_][A-Za-z0-9_]*)\})"
)


def sub(m):
    if m.group(0) == "$$":
        return "$"
    var = m.group(1) or m.group(2)
    if var not in os.environ:
        sys.exit(
            f"Error: environment variable '{var}' referenced in "
            "configuration is not set"
        )
    return os.environ[var]


def walk(n):
    if isinstance(n, dict):
        return {k: walk(v) for k, v in n.items()}
    if isinstance(n, list):
        return [walk(v) for v in n]
    if isinstance(n, str):
        res = VAR_RE.sub(sub, n)
        if n.startswith("json::"):
            return json.loads(res[6:])
        return res
    return n


with open(sys.argv[1]) as f:
    data = walk(json.load(f))

# Native env overrides are applied by the upstream binary after substitution.
if sys.argv[3] == "bridgev2" and not data.get("env_config_prefix"):
    encryption = data.get("encryption", {})
    key = encryption.get("pickle_key")
    if encryption.get("allow") and (
        not isinstance(key, str) or key in ("", "generate")
    ):
        sys.exit("Set a persistent encryption.pickle_key for encrypted rooms")

with open(sys.argv[2], "w") as f:
    json.dump(data, f)
