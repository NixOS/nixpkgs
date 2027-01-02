import argparse
import asyncio
import logging
import os
import shlex
import signal
import subprocess
from collections import defaultdict
from contextlib import AsyncExitStack, asynccontextmanager
from pathlib import Path
from string import Template
from sys import exit, platform

from pydantic import BaseModel, ConfigDict, Field, ValidationError
from pydantic.alias_generators import to_camel

logger = logging.getLogger(__name__)


class CamelCaseModel(BaseModel):
    model_config = ConfigDict(
        alias_generator=to_camel,
        populate_by_name=True,
    )


class SharedDirectory(CamelCaseModel):
    tag: str
    source: Path
    cache: str
    flag: str


class Settings(CamelCaseModel):
    shared_directories: list[SharedDirectory]
    qemu_args: list[str]
    force_accel: bool
    empty_disk_images: list[int]
    virtiofs_dir: Path = Field(default=Path("virtiofsd"))


def extract_arguments() -> Settings:
    parser = argparse.ArgumentParser()
    parser.add_argument("settings", help="JSON settings for this script")

    # The injected QEMU args don't come from the JSON settings but are passed
    # by the test script.
    args, injected_qemu_args = parser.parse_known_args()

    try:
        settings = Settings.model_validate_json(Path(args.settings).read_bytes())
    except ValidationError as e:
        fatal_error(str(e))

    settings.qemu_args += injected_qemu_args

    return settings


def fatal_error(msg: str):
    logger.error(msg)
    exit(1)


def expand_shell_var(s: str | Path) -> str:
    """Explain a shell variable (e.g. $VAR) from the environment."""
    return Template(str(s)).substitute(defaultdict(str, os.environ))


async def create_empty_disk_image(target: Path, size: int):
    loop = asyncio.get_running_loop()
    if not await loop.run_in_executor(None, lambda: target.exists()):
        cmd = [
            "qemu-img",
            "create",
            "-f",
            "qcow2",
            target,
            f"{size}M",
        ]

        proc = await asyncio.create_subprocess_exec(*cmd)
        returncode = await proc.wait()
        if returncode != 0:
            raise subprocess.CalledProcessError(returncode=returncode, cmd=cmd)


@asynccontextmanager
async def virtiofsd(virtiofs_dir: Path, shared_directory: SharedDirectory):
    socket_path = virtiofs_dir / shared_directory.tag
    proc = await asyncio.create_subprocess_exec(
        "virtiofsd",
        f"--socket-path={socket_path}",
        f"--shared-dir={expand_shell_var(shared_directory.source)}",
        *(
            []
            if shared_directory.flag == "readwrite"
            else [f"--{shared_directory.flag}"]
        ),
        "--sandbox=none",
        "--seccomp=none",
        f"--cache={shared_directory.cache}",
        "--no-announce-submounts",
        "--translate-uid=host:65534:0:1",
        "--translate-gid=host:65534:0:1",
    )

    try:
        loop = asyncio.get_running_loop()
        while not await loop.run_in_executor(None, lambda: socket_path.exists()):
            if proc.returncode is not None:
                fatal_error(
                    f"virtiofsd process for '{shared_directory.tag}' failed to start. Aborting."
                )
            await asyncio.sleep(1)

        yield
    finally:
        try:
            proc.terminate()
            async with asyncio.timeout(2):
                await proc.communicate()
        except ProcessLookupError:
            pass
        except TimeoutError:
            logger.warning(
                f"virtiofsd process for '{shared_directory.tag}' still running after SIGTERM. Killing."
            )
            proc.kill()
            await proc.communicate()


async def assert_accelerator_available():
    if platform == "linux":
        devkvm = Path("/dev/kvm")
        if not devkvm.exists():
            logger.error("forceAccel is enabled but /dev/kvm does not exist.")
            fatal_error(
                "Hardware-accelerated virtualisation (KVM) is not available on this system."
            )

        if not (os.access(devkvm, os.W_OK) and os.access(devkvm, os.R_OK)):
            logger.error(
                "forceAccel is enabled but /dev/kvm is not accessible (permission denied)."
            )
            fatal_error(
                "Check that the nix build user is in the 'kvm' group or that /dev/kvm has the correct permissions."
            )
    elif platform == "darwin":
        proc = await asyncio.create_subprocess_exec(
            "sysctl",
            "-n",
            "kern.hv_support",
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
        )
        stdout, _ = await proc.communicate()
        if proc.returncode == 0 and stdout.decode("utf-8").strip() == "1":
            return
        fatal_error(
            "forceAccel is enabled but Hypervisor.framework is not available on this system."
        )
    else:
        fatal_error(
            "forceAccel is enabled but no known accelerator is available for this platform."
        )


async def amain():
    logging.basicConfig(format="%(levelname)s: %(funcName)s: %(message)s")
    settings = extract_arguments()

    if settings.force_accel:
        await assert_accelerator_available()

    if settings.shared_directories:
        if platform != "linux":
            fatal_error(
                "virtiofsd is only supported on Linux! Use 9pfs with this wrapper on other platforms!"
            )

        settings.virtiofs_dir.mkdir(exist_ok=True, parents=True)

    async with AsyncExitStack() as virtiofsds:
        await asyncio.gather(
            *(
                *(
                    create_empty_disk_image(Path(f"empty{idx}.qcow2"), size)
                    for idx, size in enumerate(settings.empty_disk_images)
                ),
                *(
                    virtiofsds.enter_async_context(
                        virtiofsd(settings.virtiofs_dir, shared_directory)
                    )
                    for shared_directory in settings.shared_directories
                ),
            )
        )

        proc = await asyncio.create_subprocess_exec(
            *[
                templated
                for line in settings.qemu_args
                for arg in shlex.split(line)
                if (templated := expand_shell_var(arg))
            ],
            close_fds=False,
        )
        loop = asyncio.get_running_loop()
        loop.add_signal_handler(signal.SIGTERM, lambda: proc.terminate())
        loop.add_signal_handler(signal.SIGINT, lambda: proc.terminate())
        await proc.communicate()

    return proc.returncode


def main():
    return asyncio.run(amain())


if __name__ == "__main__":
    exit(main())
