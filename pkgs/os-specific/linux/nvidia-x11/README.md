# NVIDIA driver packages

The drivers are built from the files here.
`default.nix` is a factory: without a kernel it returns the driver and the userspace tools of every branch, and `linuxPackages` calls it again with one to get the kernel modules too.

```nix
{
  # from default.nix, no kernel: the driver and tools
  driver = pkgs.nvidiaPackages.production.driver;

  # the same factory, with a kernel: the same driver, plus the modules
  kernelModule = pkgs.linuxPackages.nvidiaPackages.production.mod;
}
```

`nvidiaPackages` is a `lib.makeScope` set, so a new branch can be added with `overrideScope`.
A branch is a `lib.makeExtensible` set with these members:

- `branch`: the branch name, e.g. `production`
- `version`: the driver version
- `driver`: the driver package: `out` and `bin` always, `firmware` when the branch has open sources or fabricmanager, and `lib32` only when the driver archive bundles the 32-bit libraries
- `installer`: the unpacked installer archive the driver and kernel modules are built from
- `installer32`: the i686 installer archive, present only when the 32-bit libraries come from a separate archive
- `settings`: nvidia-settings, with `libXNVCtrl` in its `passthru`; `null` on the `dc_*` branches
- `modprobe`: nvidia-modprobe
- `persistenced`: nvidia-persistenced
- `fabricmanager`: nv-fabricmanager, on the data center branches only
- `mod`, `open`: the kernel modules, only from `linuxPackages`

The branch also has `ibtSupport`, `useGLVND` and `useProfiles`.
`settingsVersion`, `persistencedVersion`, `fabricmanagerVersion` and `modprobeVersion` record the version each component was built from.

`out`, `bin`, `firmware` and `lib32` warn and return the driver's own output or `passthru` entry of that name when the branch has one.
`modsrc` always throws.
`legacy_340`, `legacy_390` and `legacy_470` have no `firmware`.
`lib32` is only present on hosts that build i686 (such as x86_64, where `legacy_340` and `legacy_390` have it, and not on aarch64).

These names exist only while `config.allowAliases` is on, which is the default.
The release and eval configurations turn it off, so the release walk never sees them.

Hydra builds the free components under `pkgs.nvidiaPackages` (such as `.modprobe` and `.persistenced`) and the open kernel modules under `linuxPackages.nvidiaModules`.
Unfree driver packages are excluded.
`linuxPackages.nvidiaModules` exists so the release walk finds the modules, while `linuxPackages.nvidiaPackages` is the interface and reuses the same userspace derivations.

`nvidiaPackages.mkDriver` builds a branch that is not in nixpkgs.

## Add or update a driver in nixpkgs

Add an entry to `default.nix`, or change the hashes of an existing one:

```nix
{
  production = mkBranch {
    branch = "production";
    version = "595.104.02";
    sha256_64bit = "sha256-...";
    sha256_aarch64 = "sha256-...";
    openSha256 = "sha256-...";
    settingsSha256 = "sha256-...";
    persistencedSha256 = "sha256-...";
    modprobeSha256 = "sha256-...";
  };
}
```

`version`, `sha256_64bit` and `modprobeSha256` are required.
Every branch has nvidia-modprobe because the NixOS module needs `cfg.package.modprobe` for its udev rules.
The rest are optional and select the sources a branch ships:

- `sha256_32bit` adds the i686 driver archive.
  Drivers older than 391 need it.
- `sha256_aarch64` adds the aarch64 driver archive.
- `openSha256` or `openSrc` enables the open kernel modules; set one or the other, not both.
  Use `openSha256` to fetch the matching tag through `fetchFromGithubOrNvidia`.
  Use `openSrc` to supply a pre-fetched source tree directly, as `legacy_580` does for the `580-linux-compat` branch.
  With `openSrc`, `patches` is not rewritten for `open`; pass open-module patches through `patchesOpen`.
- `settingsSha256` and `persistencedSha256` are needed unless `useSettings = false` or `usePersistenced = false`.
  Both tools are on by default.
  `fabricmanagerSha256` is only used with `useFabricmanager = true`, which the data center entries set.
  `settingsVersion`, `persistencedVersion`, `fabricmanagerVersion` and `modprobeVersion` default to `version` and need setting only when a component follows another version, as `vulkan_beta` does.
- `url` overrides the binary driver URL instead of deriving it from `version`.
  `vulkan_beta` and the data center drivers use it.

Unless a branch sets `openSrc`, the `open`, `modprobe`, `settings` and `persistenced` sources go through `fetchFromGithubOrNvidia`: the GitHub archive is tried first, the NVIDIA-hosted tarball is the fallback, and one hash covers both.
The open kernel module source removes `.github` and `CHANGELOG.md` in `postFetch` before hashing, because the two archives do not ship the same files.
The binary driver and fabricmanager archive use a plain `fetchurl`.

A version change changes the hashes.
Update them with the helper script in `maintainers/scripts/nvidia-source-hashes`, or by building and reading the mismatch error (see [Get and check hashes](#get-and-check-hashes)).

Adding a legacy driver also means adding a `nvidia_x11_legacy*` entry to the old-name map in `pkgs/top-level/linux-kernels.nix`, so the old name warns with the replacement.

## Get and check hashes

`maintainers/scripts/nvidia-source-hashes/verify.sh` covers every URL of every source in `linuxPackages.nvidiaPackages`.
Run it from the nixpkgs checkout.

The salt defeats caches and substituters, so the check runs against the network.
It does not defeat a previous run of this script on the same machine, so re-running it without changes reuses the cached result.

```sh
# print the hash that each URL serves, for the sources of one driver
./maintainers/scripts/nvidia-source-hashes/verify.sh --prefetch --path beta

# check the hashes already declared in nixpkgs
./maintainers/scripts/nvidia-source-hashes/verify.sh --path beta

# list the checks without downloading anything
./maintainers/scripts/nvidia-source-hashes/verify.sh --list
```

`--prefetch` downloads the selected URLs and prints the hash each yields, computed the way nixpkgs computes it: the unpacked tree for the `fetchzip` sources, after `postFetch` for the open kernel modules.
Paste the value into the matching hash field.
One hash covers all URLs of a source, so the values printed for those URLs must match.

Without `--prefetch` the script checks the declared hashes and reports mismatches.
`--path` filters by component path, such as `production` or `open`.
`--systems` restricts the platforms, and `--list` shows what would run without downloading.

Each URL is tested on its own.
A normal build stops at the first URL that works, so it never notices a hash that only matches one of them.

A URL that does not exist yet is reported separately and does not fail the run, because GitHub and NVIDIA publish the same release at different times.
Pass `--strict` to treat it as a failure.

## Use a custom driver version in your configuration

Call `mkDriver` from the kernel's own package set so that the kernel modules come from the same sources:

```nix
{ config, ... }:
{
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
    version = "595.104.02";
    sha256_64bit = "";
    sha256_aarch64 = "";
    openSha256 = "";
    settingsSha256 = "";
    persistencedSha256 = "";
    modprobeSha256 = "";
  };

  # `hardware.nvidia.kernelModules` follows automatically, looking the branch
  # up in `config.boot.kernelPackages.nvidiaPackages`.
}
```

Leave a hash you do not have as `""`, or set it to `lib.fakeHash` when `lib` is in scope.
Either way Nix fetches the source, fails the fixed-output check, and prints the hash it got:

```
error: hash mismatch in fixed-output derivation '...':
         specified: sha256-AAAA...=
            got:    sha256-...
```

Copy the `got` value into the matching argument and build again.
Repeat for each component your configuration builds.
`sha256_aarch64` is only used for aarch64 builds.
`sha256_32bit` is also used on x86_64 for drivers older than 391: their `lib32` is the i686 build of the `Linux-x86` archive, and `hardware.graphics.enable32Bit` puts that output into `extraPackages32`.

The single `openSha256` must match both the GitHub archive and the NVIDIA-hosted tarball.

`hardware.nvidia.open` selects the open kernel modules, which `hardware.nvidia.kernelModules` then picks up from the branch.
