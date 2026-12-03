import functools
import graphlib
import os
import subprocess
from pathlib import Path

from .args import SecretsArgs
from .config import (
    SecretsConfig,
    SecretsFile,
    SecretsPrompt,
    SecretsSecret,
    SecretsStoreBackend,
)
from .error import SecretsError


# Prevents the terminal from getting stuck in an invalid state (i.e. no echo) after, for example, a generator script has finished running.
def reset_terminal_state():
    # https://stackoverflow.com/questions/7938402/terminal-in-broken-state-invisible-text-no-echo-after-exit-during-input
    # os.system("stty sane")
    # The above breaks the nixos-test runner, so I disabled it for now
    pass


@functools.cache
def build_binary(path: Path) -> Path:
    try:
        result = subprocess.run(
            ["nix-store", "--realise", path],
            capture_output=True,
            text=True,
            check=True,
        )

        return Path(result.stdout.strip())
    except subprocess.CalledProcessError as e:
        raise SecretsError(f"Error building '{path}':\n{e.stderr}")


def backend_env_vars(args: SecretsArgs) -> dict[str, str]:
    out = {}
    if args.json:
        out["NIXOS_SECRETS_CONFIG"] = str(args.json)
    elif args.file:
        out["NIXOS_SECRETS_CONFIG"] = str(args.file)
    elif args.flake:
        out["NIXOS_SECRETS_FLAKE"] = args.flake
    return out


def get_secret(
    args: SecretsArgs,
    config: SecretsConfig,
    generator: SecretsSecret,
    file: SecretsFile,
    out: Path,
):
    backend = config.storeBackends[file.backend]
    binary = build_binary(backend.get)
    try:
        env = os.environ.copy()
        env["out"] = str(out)
        env.update(backend_env_vars(args))
        subprocess.run(
            [binary, generator.name, file.name],
            capture_output=not args.verbose,
            env=env,
            text=True,
            check=True,
        )
    except subprocess.CalledProcessError as e:
        raise SecretsError(
            f"Error getting secret '{generator.name}/{file.name}' via the '{backend.name}' backend:\n{e.stderr}"
        )
    finally:
        reset_terminal_state()


def set_secret(
    args: SecretsArgs,
    config: SecretsConfig,
    generator: SecretsSecret,
    file: SecretsFile,
    at: Path,
):
    backend = config.storeBackends[file.backend]
    binary = build_binary(backend.set)
    try:
        env = os.environ.copy()
        env["in"] = str(at)
        env.update(backend_env_vars(args))
        subprocess.run(
            [binary, generator.name, file.name],
            capture_output=not args.verbose,
            env=env,
            text=True,
            check=True,
        )
    except subprocess.CalledProcessError as e:
        raise SecretsError(
            f"Error setting secret '{generator.name}/{file.name}' via the '{backend.name}' backend:\n{e.stderr}"
        )
    finally:
        reset_terminal_state()


# NOTE: we take strings here instead of proper SecretsBackend/SecretsFile object since
# the secrets to be deleted might no longer exist in the configuration (e.g.
# while garbage collecting).
def delete_secret(
    args: SecretsArgs,
    backend: SecretsStoreBackend,
    gen_name: str,
    file_name: str,
):
    binary = build_binary(backend.delete)
    try:
        env = os.environ.copy()
        env.update(backend_env_vars(args))
        subprocess.run(
            [binary, gen_name, file_name],
            capture_output=not args.verbose,
            env=env,
            text=True,
            check=True,
        )
    except subprocess.CalledProcessError as e:
        raise SecretsError(
            f"Error deleting secret '{gen_name}/{file_name}' via the '{backend.name}' backend:\n{e.stderr}"
        )
    finally:
        reset_terminal_state()


def list_secrets(
    args: SecretsArgs, config: SecretsConfig, backend: SecretsStoreBackend
) -> set[tuple[str, str]]:
    binary = build_binary(backend.list)
    try:
        pairs = set()
        env = os.environ.copy()
        env.update(backend_env_vars(args))
        result = subprocess.run(
            [binary],
            capture_output=True,
            text=True,
            check=True,
            env=env,
        )

        for line in result.stdout.strip().split("\n"):
            if not line:
                continue

            parts = line.strip().split()
            if len(parts) == 2:
                pairs.add((parts[0], parts[1]))
            else:
                raise SecretsError(
                    f"Malformed output for list script in backend '{backend.name}': {line}"
                )

        return pairs
    except subprocess.CalledProcessError as e:
        raise SecretsError(
            f"Error listing secrets for the '{backend.name}' backend:\n{e.stderr}"
        )


def deploy_secrets(
    args: SecretsArgs,
    config: SecretsConfig,
    backend: SecretsStoreBackend,
    files: list[tuple[str, str]],
):
    inputLines = []
    for generator, filename in files:
        inputLines.append(f"{generator} {filename}")

    local = args.local is not None
    script = backend.deployLocal if local else backend.deployRemote
    if script is None:
        scriptName = "deploy.local" if local else "deploy.remote"
        raise SecretsError(f"Backend '{backend.name}' has no '{scriptName}' script")

    binary = build_binary(script)
    try:
        env = os.environ.copy()
        env.update(backend_env_vars(args))
        subprocess.run(
            [binary, args.local] if args.local is not None else [binary],
            input="\n".join(inputLines),
            capture_output=not args.verbose,
            env=env,
            text=True,
            check=True,
        )
    except subprocess.CalledProcessError as e:
        raise SecretsError(
            f"Error running deploy via the '{backend.name}' backend:\n{e.stderr}"
        )
    finally:
        reset_terminal_state()


def run_prompt(
    args: SecretsArgs,
    config: SecretsConfig,
    secret: SecretsSecret,
    prompt: SecretsPrompt,
    out: Path,
):
    backend = config.promptBackends[prompt.backend]
    binary = build_binary(backend.ask)
    try:
        env = os.environ.copy()
        env["out"] = str(out)
        env.update(backend_env_vars(args))

        command: list[str | Path] = [
            binary,
            secret.name,
            prompt.name,
            prompt.label,
        ]

        if prompt.description:
            command.append(prompt.description)

        subprocess.run(
            command,
            env=env,
            check=True,
        )
    except subprocess.CalledProcessError:
        raise SecretsError(
            f"Error running prompt '{prompt.name}' via the '{backend.name}' backend"
        )
    finally:
        reset_terminal_state()


def execution_order(config: SecretsConfig) -> list[str]:
    ts: graphlib.TopologicalSorter[str] = graphlib.TopologicalSorter()

    for name, gen in config.generators.items():
        ts.add(name, *gen.dependencies)

    try:
        return list(ts.static_order())
    except graphlib.CycleError as e:
        raise SecretsError(f"Dependency cycle detected in configuration:\n{e}")


def fixup_all(args: SecretsArgs, config: SecretsConfig):
    errors = []

    for pbackend in config.promptBackends.values():
        prompts = config.prompts_for_backend(pbackend)

        if not pbackend.fixup:
            if args.verbose:
                print(f"Skipping fixup for 'prompt/{pbackend.name}' (no fixup script)")
            continue
        elif not prompts:
            if args.verbose:
                print(f"Skipping fixup for 'prompt/{pbackend.name}' (no prompts)")
            continue
        else:
            print(f"Running fixup for 'prompt/{pbackend.name}' ({len(prompts)} prompt(s))")

        if args.dry_run:
            continue

        inputLines = []
        for generator, prompt in prompts:
            inputLines.append(f"{generator} {prompt}")

        binary = build_binary(pbackend.fixup)
        try:
            env = os.environ.copy()
            env.update(backend_env_vars(args))
            subprocess.run(
                [binary, "\n".join(inputLines)],
                capture_output=not args.verbose,
                env=env,
                text=True,
                check=True,
            )
        except subprocess.CalledProcessError as e:
            errors.append(
                f"Error running fixup script for backend 'prompt/{pbackend.name}':\n{e.stderr}"
            )
        finally:
            reset_terminal_state()

    for sbackend in config.storeBackends.values():
        files = config.files_for_backend(sbackend)

        if not sbackend.fixup:
            if args.verbose:
                print(f"Skipping fixup for 'store/{sbackend.name}' (no fixup script)")
            continue
        elif not files:
            if args.verbose:
                print(f"Skipping fixup for 'store/{sbackend.name}' (no files)")
            continue
        else:
            print(f"Running fixup for 'store/{sbackend.name}' ({len(files)} file(s))")

        if args.dry_run:
            continue

        inputLines = []
        for generator, filename in files:
            inputLines.append(f"{generator} {filename}")

        binary = build_binary(sbackend.fixup)
        try:
            env = os.environ.copy()
            env.update(backend_env_vars(args))
            subprocess.run(
                [binary, "\n".join(inputLines)],
                capture_output=not args.verbose,
                env=env,
                text=True,
                check=True,
            )
        except subprocess.CalledProcessError as e:
            errors.append(
                f"Error running fixup script for backend 'store/{sbackend.name}':\n{e.stderr}"
            )
        finally:
            reset_terminal_state()

    if errors:
        raise SecretsError("\n".join(errors))
