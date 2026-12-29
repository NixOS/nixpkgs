# buildNpmPackage {#build-npm-package}
Is a function that builds Node.js packages using npm.
It extends `stdenv.mkDerivation` so `buildNpmPackage` passes attributes it doesn't consume to `stdenv.mkDerivation`.


It takes an attribute-set and extends it with Node.js/npm-specific inputs to generate a derivation.
`buildNpmPackage` includes the following hooks:
* [`npmConfigHook`](#npm-config-hook): installs dependencies from `npmDeps` attribute
* [`npmBuildHook`](#npm-config-hook): provides a default build phase
* [`npmInstallHook`](#npm-install-hook): provides a default install phase

<!-- TODO: link to reference pages of hooks -->

## Usage {#build-npm-package-usage}

Create a file with the following contents:

```nix
# package.nix
{
  buildNpmPackage,
  fetchFromGitHub,
}:
buildNpmPackage (finalAttrs: {
  pname = "yaml-language-server";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "redhat-developer";
    repo = "yaml-language-server";
    tag = finalAttrs.version;
    hash = "sha256-tahzUtzi+p8SPivvVl5txUjnVCGTjGT6nuS+kLMAuEw=";
  };

  npmDepsHash = "sha256-firOmhVhj0vc3MI8gC5Yq/cx2WYTIjzExhbN5bH8vKg=";

  # the `build` script of this project also does linting and other unnecessary steps
  npmBuildScript = "compile";

  meta.mainProgram = "yaml-language-server";
})
```

Instantiate and build the derivation using the following command:

```ShellSession
$ nix-build --expr "(import <nixpkgs> { }).callPackage ./package.nix { }"
```

Run the result

```ShellSession
# result/bin/yaml-language-server --help

Usage: yaml-language-server [transport]

LSP transport options:
  --stdio            communicate using standard input/output (stdin/stdout)
  --node-ipc         communicate using Node IPC
  --socket=<number>  listen on a TCP socket on the given port number

Other:
  --version | -version   print product version to the output stream and exit
  --help | -help | -h    print this help message to the output stream and exit
```

## Attributes {#build-npm-package-attributes}

* `npmDepsHash`: See [`fetchNpmDeps` arguments](#fetch-npm-deps-attributes)
  This is passed to `fetchNpmDeps` as `hash`.
  This is ignored if `npmDeps` is passed explicitly.
  Defaults to `""`.
* `npmDepsFetcherVersion`: See [`fetchNpmDeps` arguments](#fetch-npm-deps-attributes)
  This is passed to `fetchNpmDeps` as `fetcherVersion`.
  This is ignored if `npmDeps` is passed explicitly.
  Defaults to `1`.
* `forceGitDeps`: See [`fetchNpmDeps` arguments](#fetch-npm-deps-attributes)
  This is passed to `fetchNpmDeps` as `forceGitDeps`.
  This is ignored if `npmDeps` is passed explicitly.
  Defaults to `false`.
* `forceEmptyCache`: See [`fetchNpmDeps` arguments](#fetch-npm-deps-attributes)
  This is passed to `fetchNpmDeps` as `forceEmptyCache`.
  This is ignored if `npmDeps` is passed explicitly.
  Defaults to `false`.
* `npmBuildScript`: Chooses the npm script as defined in the project's `package.json` to run during build phase.
  See [`npmBuildHook` variables](#npm-build-hook-script).
  Defaults to `"build"`.
* `nodejs`: The Node.js package to use during build.
  This is useful if the project needs a certain major version.
  Defaults to `pkgs.nodejs`.
* `npmDeps`: Derivation containing npm dependencies of the project.
  May be set to use a fetcher other than `fetchNpmDeps` that produces a compatible output, such as [`importNpmLock`](#javascript-buildNpmPackage-importNpmLock).
  Defaults to `fetchNpmDeps { ... }`, which is called with various attributes from this function.

All additional attributes will be passed to the derivation as is.
