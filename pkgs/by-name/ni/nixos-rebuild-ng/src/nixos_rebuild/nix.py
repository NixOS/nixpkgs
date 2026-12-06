import json
import logging
import os
import re
import sys
import textwrap
import uuid
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from importlib.resources import files
from pathlib import Path
from string import Template
from subprocess import PIPE, CalledProcessError
from textwrap import dedent
from typing import Final, Literal

from . import tmpdir
from .elevate import NO_ELEVATOR, PRESERVE_ENV, Elevator
from .models import (
    Action,
    BuildAttr,
    Flake,
    FlakeMetadataJson,
    Generation,
    GenerationJson,
    ImageVariants,
    NixOSRebuildError,
    NixOSVersionJson,
    Profile,
    Remote,
)
from .process import run_wrapper, ssh_default_opts
from .utils import Args, dict_to_flags

local_tz: Final = datetime.now().astimezone().tzinfo

FLAKE_FLAGS: Final = ["--extra-experimental-features", "nix-command flakes"]
FLAKE_REPL_TEMPLATE: Final = "repl.nix.template"
SWITCH_TO_CONFIGURATION_CMD_PREFIX: Final = [
    "systemd-run",
    "-E",
    # Will be set to new value early in switch-to-configuration script,
    # but interpreter starts out with old value
    "LOCALE_ARCHIVE",
    "-E",
    "NIXOS_INSTALL_BOOTLOADER",
    "-E",
    "NIXOS_NO_CHECK",
    "--collect",
    "--no-ask-password",
    "--quiet",
    "--service-type=exec",
    "--unit=nixos-rebuild-switch-to-configuration",
]
logger: Final = logging.getLogger(__name__)


def build(
    attr: str,
    build_attr: BuildAttr,
    build_flags: Args | None = None,
) -> Path:
    """Build NixOS attribute using classic Nix.

    Returns the built attribute as path.
    """
    run_args = [
        "nix-build",
        build_attr.path,
        "--attr",
        build_attr.to_attr(attr),
        *dict_to_flags(build_flags),
    ]
    r = run_wrapper(run_args, stdout=PIPE)
    return Path(r.stdout.strip())


def build_flake(
    attr: str,
    flake: Flake,
    flake_build_flags: Args | None = None,
) -> Path:
    """Build NixOS attribute using Flakes.

    Returns the built attribute as path.
    """
    run_args = [
        "nix",
        *FLAKE_FLAGS,
        "build",
        "--print-out-paths",
        flake.to_attr(attr),
        *dict_to_flags(flake_build_flags),
    ]
    r = run_wrapper(run_args, stdout=PIPE)
    return Path(r.stdout.strip())


def build_remote(
    attr: str,
    build_attr: BuildAttr,
    build_host: Remote | None,
    realise_flags: Args | None = None,
    instantiate_flags: Args | None = None,
    copy_flags: Args | None = None,
) -> Path:
    # We need to use `--add-root` otherwise Nix will print this warning:
    # > warning: you did not specify '--add-root'; the result might be removed
    # > by the garbage collector
    r = run_wrapper(
        [
            "nix-instantiate",
            build_attr.path,
            "--attr",
            build_attr.to_attr(attr),
            "--add-root",
            tmpdir.TMPDIR_PATH / uuid.uuid4().hex,
            *dict_to_flags(instantiate_flags),
        ],
        stdout=PIPE,
    )
    drv = Path(r.stdout.strip()).resolve()
    copy_closure(drv, to_host=build_host, from_host=None, copy_flags=copy_flags)

    # Need a temporary directory in remote to use in `nix-store --add-root`
    r = run_wrapper(
        ["mktemp", "-d", "-t", "nixos-rebuild.XXXXX"], remote=build_host, stdout=PIPE
    )
    remote_tmpdir = Path(r.stdout.strip())
    try:
        r = run_wrapper(
            [
                "nix-store",
                "--realise",
                drv,
                "--add-root",
                remote_tmpdir / uuid.uuid4().hex,
                *dict_to_flags(realise_flags),
            ],
            remote=build_host,
            stdout=PIPE,
        )
        # When you use `--add-root`, `nix-store` returns the root and not the
        # path inside Nix store
        r = run_wrapper(
            ["readlink", "-f", r.stdout.strip()], remote=build_host, stdout=PIPE
        )
        return Path(r.stdout.strip())
    finally:
        run_wrapper(["rm", "-rf", remote_tmpdir], remote=build_host, check=False)


def build_remote_flake(
    attr: str,
    flake: Flake,
    build_host: Remote,
    eval_flags: Args | None = None,
    copy_flags: Args | None = None,
    flake_build_flags: Args | None = None,
) -> Path:
    r = run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "eval",
            "--raw",
            flake.to_attr(attr, "drvPath"),
            *dict_to_flags(eval_flags),
        ],
        stdout=PIPE,
    )
    drv = Path(r.stdout.strip())
    copy_closure(drv, to_host=build_host, from_host=None, copy_flags=copy_flags)
    r = run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "build",
            f"{drv}^*",
            "--print-out-paths",
            *dict_to_flags(flake_build_flags),
        ],
        remote=build_host,
        stdout=PIPE,
    )
    return Path(r.stdout.strip())


def copy_closure(
    closure: Path,
    to_host: Remote | None,
    from_host: Remote | None = None,
    copy_flags: Args | None = None,
) -> None:
    """Copy a nix closure to or from host to localhost.

    Also supports copying a closure from a remote to another remote."""

    sshopts = os.getenv("NIX_SSHOPTS", "")
    env = {"NIX_SSHOPTS": " ".join(filter(lambda x: x, [sshopts, *ssh_default_opts()]))}

    def nix_copy_closure(host: Remote, to: bool) -> None:
        run_wrapper(
            [
                "nix-copy-closure",
                *dict_to_flags(copy_flags),
                "--to" if to else "--from",
                host.host,
                closure,
            ],
            append_local_env=env,
        )

    def nix_copy(to_host: Remote | None, from_host: Remote | None) -> None:
        host_flags = []
        if from_host is not None:
            host_flags += ["--from", f"{from_host.store_type}://{from_host.host}"]
        if to_host is not None:
            host_flags += ["--to", f"{to_host.store_type}://{to_host.host}"]

        run_wrapper(
            [
                "nix",
                *FLAKE_FLAGS,
                "copy",
                *dict_to_flags(copy_flags),
                *host_flags,
                closure,
            ],
            append_local_env=env,
        )

    match (to_host, from_host):
        case (x, y) if x == y:
            return
        # nix-copy-closure doesn't support store types other than "ssh".
        case (Remote(_) as host, None) | (None, Remote(_) as host) if (
            host.store_type == "ssh"
        ):
            nix_copy_closure(host, to=bool(to_host))
        case (Remote(_), _) | (_, Remote(_)):
            nix_copy(to_host, from_host)


def edit() -> None:
    "Try to find and open NixOS configuration file in editor."
    nixos_config = Path(
        os.getenv("NIXOS_CONFIG") or find_file("nixos-config") or "/etc/nixos"
    )
    if nixos_config.is_dir():
        nixos_config /= "default.nix"

    if nixos_config.exists():
        run_wrapper([os.getenv("EDITOR", "nano"), nixos_config], check=False)
    else:
        raise NixOSRebuildError("cannot find NixOS config file")


def edit_flake(flake: Flake | None, flake_flags: Args | None = None) -> None:
    "Try to find and open NixOS configuration file in editor for Flake config."
    run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "edit",
            *dict_to_flags(flake_flags),
            "--",
            str(flake),
        ],
        check=False,
    )


def find_file(file: str, nix_flags: Args | None = None) -> Path | None:
    "Find classic Nix file location."
    r = run_wrapper(
        ["nix-instantiate", "--find-file", file, *dict_to_flags(nix_flags)],
        check=False,
        capture_output=True,
    )
    if r.returncode:
        return None
    return Path(r.stdout.strip())


def get_build_image_name(
    build_attr: BuildAttr,
    image_variant: str,
    specialisation: str | None,
    instantiate_flags: Args | None = None,
) -> str:
    path = build_attr.resolved_path()
    r = run_wrapper(
        [
            "nix-instantiate",
            "--eval",
            "--strict",
            "--json",
            "--expr",
            textwrap.dedent(f"""
            let
              value = import {path};
              set = if builtins.isFunction value then value {{}} else value;
            in
              set.{build_attr.to_attr(get_build_image_attr(specialisation), image_variant, "passthru", "filePath")}
            """),
            *dict_to_flags(instantiate_flags),
        ],
        stdout=PIPE,
    )
    j: str = json.loads(r.stdout.strip())
    return j


def get_build_image_name_flake(
    flake: Flake,
    image_variant: str,
    specialisation: str | None,
    eval_flags: Args | None = None,
) -> str:
    r = run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "eval",
            "--json",
            flake.to_attr(
                get_build_image_attr(specialisation),
                image_variant,
                "passthru",
                "filePath",
            ),
            *dict_to_flags(eval_flags),
        ],
        stdout=PIPE,
    )
    j: str = json.loads(r.stdout.strip())
    return j


def get_build_image_variants(
    build_attr: BuildAttr,
    specialisation: str | None,
    instantiate_flags: Args | None = None,
) -> ImageVariants:
    path = build_attr.resolved_path()
    r = run_wrapper(
        [
            "nix-instantiate",
            "--eval",
            "--strict",
            "--json",
            "--expr",
            textwrap.dedent(f"""
            let
              value = import {path};
              set = if builtins.isFunction value then value {{}} else value;
            in
              builtins.attrNames set.{build_attr.to_attr(get_build_image_attr(specialisation))}
            """),
            *dict_to_flags(instantiate_flags),
        ],
        stdout=PIPE,
    )
    j: ImageVariants = json.loads(r.stdout.strip())
    return j


def get_nixpkgs_path_from_build_attr(
    build_attr: BuildAttr,
    instantiate_flags: Args | None = None,
) -> Path | None:
    path = build_attr.resolved_path()
    r = run_wrapper(
        [
            "nix-instantiate",
            "--eval",
            "--strict",
            "--expr",
            textwrap.dedent(f"""
            let
              value = import {path};
              set = if builtins.isFunction value then value {{}} else value;
            in
              set.{build_attr.to_attr("pkgs.path")}
            """),
            *dict_to_flags(instantiate_flags),
        ],
        stdout=PIPE,
        check=False,
    )
    if r.returncode:
        return None
    return Path(r.stdout.strip())


def get_build_image_variants_flake(
    flake: Flake,
    specialisation: str | None,
    eval_flags: Args | None = None,
) -> ImageVariants:
    r = run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "eval",
            "--json",
            flake.to_attr(get_build_image_attr(specialisation)),
            "--apply",
            "builtins.attrNames",
            *dict_to_flags(eval_flags),
        ],
        stdout=PIPE,
    )
    j: ImageVariants = json.loads(r.stdout.strip())
    return j

def get_system(
    build_attr: BuildAttr,
    instantiate_flags: Args | None = None,
) -> str:
    "Get the Nix system (e.g.: x86_64-linux) a NixOS configuration runs on."
    path = (
        f'"{build_attr.path.resolve()}"'
        if isinstance(build_attr.path, Path)
        else build_attr.path
    )
    r = run_wrapper(
        [
            "nix-instantiate",
            "--eval",
            "--strict",
            "--json",
            build_attr.path,
            "--attr",
            build_attr.to_attr("pkgs.stdenv.hostPlatform.system"),
            *dict_to_flags(instantiate_flags),
        ],
        stdout=PIPE,
    )
    j: str = json.loads(r.stdout.strip())
    return j

def get_system_flake(
    flake: Flake,
    eval_flags: Args | None = None,
) -> ImageVariants:
    r = run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "eval",
            "--json",
            flake.to_attr("pkgs.stdenv.hostPlatform.system"),
            *dict_to_flags(eval_flags),
        ],
        stdout=PIPE,
    )
    j: str = json.loads(r.stdout.strip())
    return j

def get_build_image_attr(specialisation: str | None) -> str:
    if specialisation:
        return (
            f"config.specialisation.{specialisation}.configuration.system.build.images"
        )
    return "config.system.build.images"


def get_nixpkgs_rev(nixpkgs_path: Path | None) -> str | None:
    """Get Nixpkgs path as a Git revision.

    Can be used to generate `.version-suffix` file."""
    if not nixpkgs_path:
        return None

    if not (nixpkgs_path / ".git").exists():
        return None

    try:
        # Get current revision
        r = run_wrapper(
            ["git", "-C", nixpkgs_path, "rev-parse", "--short", "HEAD"],
            check=False,
            # https://github.com/NixOS/nixpkgs/issues/365222
            capture_output=True,
        )
    except FileNotFoundError:
        # Git is not included in the closure so we need to check
        logger.warning(f"Git not found; cannot figure out revision of '{nixpkgs_path}'")
        return None

    if rev := r.stdout.strip():
        # Check if repo is dirty
        if run_wrapper(
            ["git", "-C", nixpkgs_path, "diff", "--quiet"],
            check=False,
        ).returncode:
            rev += "M"
        return f".git.{rev}"
    else:
        return None


def get_generations(profile: Profile) -> list[Generation]:
    """Get all NixOS generations from profile.

    Includes generation ID (e.g.: 1, 2), timestamp (e.g.: when it was created)
    and if this is the current active profile or not.
    """
    if not profile.path.exists():
        raise NixOSRebuildError(f"no profile '{profile.name}' found")

    def parse_path(path: Path, profile: Profile) -> Generation:
        entry_id = path.name.split("-")[1]
        current = path.name == profile.path.readlink().name
        timestamp = datetime.fromtimestamp(
            timestamp=path.stat().st_ctime,
            tz=local_tz,
        ).strftime("%Y-%m-%d %H:%M:%S")

        return Generation(
            id=int(entry_id),
            timestamp=timestamp,
            current=current,
        )

    return sorted(
        [
            parse_path(p, profile)
            for p in profile.path.parent.glob(f"{profile.name}-*-link")
        ],
        key=lambda d: d.id,
    )


def get_generations_from_nix_env(
    profile: Profile,
    target_host: Remote | None = None,
    elevate: Elevator = NO_ELEVATOR,
) -> list[Generation]:
    """Get all NixOS generations from profile with nix-env. Needs root.

    Includes generation ID (e.g.: 1, 2), timestamp (e.g.: when it was created)
    and if this is the current active profile or not.
    """
    if not profile.path.exists():
        raise NixOSRebuildError(f"no profile '{profile.name}' found")

    # Using `nix-env --list-generations` needs root to lock the profile
    r = run_wrapper(
        ["nix-env", "-p", profile.path, "--list-generations"],
        stdout=PIPE,
        remote=target_host,
        elevate=elevate,
    )

    def parse_line(line: str) -> Generation:
        parts = line.split()

        entry_id = parts[0]
        timestamp = f"{parts[1]} {parts[2]}"
        current = "(current)" in parts

        return Generation(
            id=int(entry_id),
            timestamp=timestamp,
            current=current,
        )

    return sorted(
        [parse_line(line) for line in r.stdout.splitlines()],
        key=lambda d: d.id,
    )


def list_generations(profile: Profile) -> list[GenerationJson]:
    """Get all NixOS generations from profile, including extra information.

    Includes OS information like the commit, kernel version, configuration
    revision and specialisations.

    Will be formatted in a way that is expected by the output of
    `nixos-rebuild list-generations --json`.
    """

    def get_generation_info(generation: Generation) -> GenerationJson:
        generation_path = (
            profile.path.parent / f"{profile.path.name}-{generation.id}-link"
        )

        j: NixOSVersionJson
        try:
            result = run_wrapper(
                [generation_path / "sw/bin/nixos-version", "--json"],
                capture_output=True,
            ).stdout
            j = json.loads(result)
        except (OSError, CalledProcessError, json.JSONDecodeError) as ex:
            logger.debug("could not get configuration revision: %s", ex)
            j = {}

        return GenerationJson(
            generation=generation.id,
            date=generation.timestamp,
            nixosVersion=j.get("nixosVersion", "Unknown"),
            kernelVersion=j.get("kernelVersion", "Unknown"),
            configurationRevision=j.get("configurationRevision", "Unknown"),
            specialisations=j.get("specialisations", []),
            current=generation.current,
        )

    # This can be surprisingly slow, especially with lots of generations,
    # but it is basically IO work so we can run in parallel
    with ThreadPoolExecutor() as executor:
        return sorted(
            executor.map(get_generation_info, get_generations(profile)),
            key=lambda x: x["generation"],
            reverse=True,
        )


def diff_closures(
    current_config: Path,
    new_config: Path,
    target_host: Remote | None = None,
) -> None:
    print(f"<<< {current_config}\n>>> {new_config}", file=sys.stderr)
    run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "store",
            "diff-closures",
            current_config,
            new_config,
        ],
        remote=target_host,
        stdout=sys.stderr,
    )


def repl(build_attr: BuildAttr, nix_flags: Args | None = None) -> None:
    run_args = ["nix", "repl", "--file", build_attr.path]
    if build_attr.attr:
        run_args.append(build_attr.attr)
    run_wrapper([*run_args, *dict_to_flags(nix_flags)])


def get_flake_metadata(
    flake: Flake, flake_flags: Args | None = None
) -> FlakeMetadataJson:
    r = run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "flake",
            "metadata",
            "--json",
            flake.resolve_path_if_exists(),
            *dict_to_flags(flake_flags),
        ],
        stdout=PIPE,
    )
    j: FlakeMetadataJson = json.loads(r.stdout.strip())
    return j


def repl_flake(flake: Flake, flake_flags: Args | None = None) -> None:
    expr = Template(
        files(__package__).joinpath(FLAKE_REPL_TEMPLATE).read_text()
    ).substitute(
        flake=flake,
        # Normalize flake url to respect VSC if present:
        flake_path=get_flake_metadata(flake, flake_flags)["resolvedUrl"],
        flake_attr=flake.attr,
        bold="\033[1m",
        blue="\033[34;1m",
        attention="\033[35;1m",
        reset="\033[0m",
    )
    run_wrapper(
        [
            "nix",
            *FLAKE_FLAGS,
            "repl",
            "--impure",
            "--expr",
            expr,
            *dict_to_flags(flake_flags),
        ]
    )


def rollback(profile: Profile, target_host: Remote | None, elevate: Elevator) -> Path:
    "Rollback Nix profile, like one created by `nixos-rebuild switch`."
    run_wrapper(
        ["nix-env", "--rollback", "-p", profile.path],
        remote=target_host,
        elevate=elevate,
    )
    # Rollback config PATH is the own profile
    return profile.path


def rollback_temporary_profile(
    profile: Profile,
    target_host: Remote | None,
    elevate: Elevator,
) -> Path | None:
    "Rollback a temporary Nix profile, like one created by `nixos-rebuild test`."
    generations = get_generations_from_nix_env(
        profile, target_host=target_host, elevate=elevate
    )
    previous_gen_id = None
    for generation in generations:
        if not generation.current:
            previous_gen_id = generation.id

    if previous_gen_id:
        return profile.path.parent / f"{profile.name}-{previous_gen_id}-link"
    else:
        return None


def set_profile(
    profile: Profile,
    path_to_config: Path,
    target_host: Remote | None,
    elevate: Elevator,
) -> None:
    "Set a path as the current active Nix profile."
    if not os.environ.get(
        "NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM"
    ):
        r = run_wrapper(
            ["test", "-f", path_to_config / "nixos-version"],
            remote=target_host,
            check=False,
        )
        if r.returncode:
            msg = dedent(
                # the lowercase for the first letter below is proposital
                f"""
                    your NixOS configuration path seems to be missing essential files.
                    To avoid corrupting your current NixOS installation, the activation will abort.

                    This could be caused by Nix bug: https://github.com/NixOS/nix/issues/13367.
                    This is the evaluated NixOS configuration path: {path_to_config}.
                    Change the directory to somewhere else (e.g., `cd $HOME`) before trying again.

                    If you think this is a mistake, you can set the environment variable
                    NIXOS_REBUILD_I_UNDERSTAND_THE_CONSEQUENCES_PLEASE_BREAK_MY_SYSTEM to 1
                    and re-run the command to continue.
                    Please open an issue if this is the case.
                """
            ).strip()
            raise NixOSRebuildError(msg)

    if profile.is_custom():
        # Using custom profile, the target profile directory may not exist yet,
        # so we need to create it first
        run_wrapper(
            ["mkdir", "-p", profile.path.parent],
            remote=target_host,
            elevate=elevate,
        )

    run_wrapper(
        ["nix-env", "-p", profile.path, "--set", path_to_config],
        remote=target_host,
        elevate=elevate,
    )


def switch_to_configuration(
    path_to_config: Path,
    action: Literal[Action.SWITCH, Action.BOOT, Action.TEST, Action.DRY_ACTIVATE],
    target_host: Remote | None,
    elevate: Elevator,
    install_bootloader: bool = False,
    specialisation: str | None = None,
) -> None:
    """Call `<config>/bin/switch-to-configuration <action>`.

    Expects a built path to run, like one generated with `nixos_build` or
    `nixos_build_flake` functions.
    """
    if specialisation:
        if action not in (Action.SWITCH, Action.TEST):
            raise NixOSRebuildError(
                "'--specialisation' can only be used with 'switch' and 'test'"
            )
        path_to_config = path_to_config / f"specialisation/{specialisation}"

        if not path_to_config.exists():
            raise NixOSRebuildError(f"specialisation not found: {specialisation}")

    r = run_wrapper(
        ["test", "-d", "/run/systemd/system"],
        remote=target_host,
        check=False,
    )
    cmd = SWITCH_TO_CONFIGURATION_CMD_PREFIX
    if r.returncode:
        logger.debug(
            "skipping systemd-run to switch configuration since systemd is "
            "not working in target host"
        )
        cmd = []
    elif os.environ.get("NIXOS_REBUILD_NO_SYSTEMD_RUN"):
        cmd = []
    elif _systemd_run_supports_output_cat(target_host):
        cmd = [*cmd, "--wait", "--verbose", "--output=cat"]
    else:
        cmd = [*cmd, "--pipe"]

    run_wrapper(
        [*cmd, path_to_config / "bin/switch-to-configuration", str(action)],
        env={
            "LOCALE_ARCHIVE": PRESERVE_ENV,
            "NIXOS_NO_CHECK": PRESERVE_ENV,
            "NIXOS_INSTALL_BOOTLOADER": "1" if install_bootloader else "0",
        },
        remote=target_host,
        elevate=elevate,
        # switch-to-configuration is not expected to produce meaningful
        # stdout, but if it (or any of its children) does, it would leak
        # into our stdout and break the "only the store path on stdout"
        # contract documented in services.py (see print_result). Redirect
        # its stdout to our stderr defensively.
        stdout=sys.stderr,
    )


# TODO: remove this after release-27.05 and assume systemd 261+
def _systemd_run_supports_output_cat(target_host: Remote | None) -> bool:
    """Check whether the target's systemd-run supports --output=cat (systemd 261+)."""
    try:
        result = run_wrapper(
            ["systemd-run", "--version"],
            remote=target_host,
            capture_output=True,
        )
    except CalledProcessError:
        logger.debug("systemd-run version detection failed, assuming <261")
        return False

    match = re.search(r"^systemd (\d+)(?:\D|$)", result.stdout, re.MULTILINE)
    return match is not None and int(match.group(1)) >= 261


def upgrade_channels(
    all_channels: bool = False,
    elevate: Elevator = NO_ELEVATOR,
    channels_dir: Path = Path("/nix/var/nix/profiles/per-user/root/channels/"),
) -> None:
    """Upgrade channels for classic Nix.

    It will either upgrade just the `nixos` channel (including any channel
    that has a `.update-on-nixos-rebuild` file) or all.
    """
    if not elevate.elevates and os.geteuid() != 0:
        raise NixOSRebuildError(
            "if you pass the '--upgrade' or '--upgrade-all' flag, you must "
            "also pass '--elevate' or run the command as root"
        )

    channel_updated = False
    for channel_path in channels_dir.glob("*"):
        if channel_path.is_dir() and (
            all_channels
            or channel_path.name == "nixos"
            or (channel_path / ".update-on-nixos-rebuild").exists()
        ):
            run_wrapper(
                ["nix-channel", "--update", channel_path.name],
                check=False,
                elevate=elevate,
            )
            channel_updated = True

    if not channel_updated:
        logger.warning("'--upgrade(-all)' flag passed but no channels to update")
