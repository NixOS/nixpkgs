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


def validate(data, schema):
    protected = ("appservice.as_token", "appservice.hs_token")
    keys = (
        ("encryption", "allow", "pickle_key"),
        ("public_media", "enabled", "signing_key"),
        ("direct_media", "enabled", "server_key"),
    )
    checked = {
        f"{section}.{field}" for section, *fields in keys for field in fields
    }
    overrides = {}
    prefix = data.get("env_config_prefix") if schema == "bridgev2" else None
    if prefix:
        if not isinstance(prefix, str):
            sys.exit("env_config_prefix must be a string")
        for name, value in os.environ.items():
            if not name.startswith(prefix):
                continue
            key = name[len(prefix):]
            from_file = key.endswith("_FILE")
            key = key.removesuffix("_FILE").lower()
            if "." not in key:
                key = key.replace("__", ".")
            if key in protected:
                sys.exit(
                    f"Native override {name} is not supported. "
                    f"Reference an environment variable in settings.{key}."
                )
            if key in checked:
                if key in overrides:
                    sys.exit(f"Multiple native overrides for {key}")
                if from_file:
                    try:
                        with open(value) as f:
                            value = f.read().strip()
                    except (OSError, UnicodeError):
                        sys.exit(f"Cannot read the file referenced by {name}")
                overrides[key] = value

    def effective(section, field):
        return overrides.get(
            f"{section}.{field}", data.get(section, {}).get(field)
        )

    def enabled(section, field):
        value = effective(section, field)
        if value is True or value in ("1", "t", "T", "TRUE", "true", "True"):
            return True
        if value is None or value is False or value in (
            "0", "f", "F", "FALSE", "false", "False"
        ):
            return False
        sys.exit(f"{section}.{field} must be a boolean")

    if schema == "bridgev2":
        for section, flag, field in keys:
            if enabled(section, flag):
                key = effective(section, field)
                if not isinstance(key, str) or not key or key == "generate":
                    sys.exit(f"Set a persistent {section}.{field}")


if sys.argv[1] == "--validate":
    validate(json.load(sys.stdin), sys.argv[2])
else:
    with open(sys.argv[1]) as f:
        data = walk(json.load(f))
    validate(data, sys.argv[3])
    with open(sys.argv[2], "w") as f:
        json.dump(data, f)
