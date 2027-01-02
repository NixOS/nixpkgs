# Bash scripts (shell scripts) {#sec-language-bash}

Shell scripts, most commonly written for Bash, are a quick way to create small programs and to glue
other programs together.
Nixpkgs offers two ways to package them:

- If you write the script inline in a Nix file, use
  [`writeShellApplication`](#trivial-builder-writeShellApplication).
- If you have the script as a dedicated file, for example `script.sh` from an upstream project, use
  [`runCommand`](#trivial-builder-runCommand) with [`wrapProgram`](#fun-wrapProgram) to package the
  file without changing its code.

Both ways solve the same problem: a script calls other programs, and these runtime dependencies are
not on the `PATH` of every user.
Nixpkgs adds them to the `PATH` of the script, so the script runs on any Nix system.

## Write a script inline with `writeShellApplication` {#sec-language-bash-writeShellApplication}

Use this for scripts you write and control yourself:

```nix
{
  writeShellApplication,
  # runtime deps (choose what you need)
  python3Minimal,
}:
writeShellApplication {
  name = "my-shell-script";

  # $PATH is generated from this.
  runtimeInputs = [ python3Minimal ];

  text = ''
    echo hello from script
    python3 --version
  '';
}
```

The result contains `bin/my-shell-script`.
The script uses Bash strict mode (`errexit`, `nounset`, and `pipefail`) and sees all its runtime
dependencies.
At build time, [ShellCheck](https://www.shellcheck.net/) checks the script for common mistakes.
Further, `writeShellApplication` sets [`meta.mainProgram`](#var-meta-mainProgram), so `nix run`
and `lib.getExe` work.

See [](#trivial-builder-writeShellApplication) for all arguments and more information.

### Without checks: `writeShellScriptBin` {#sec-language-bash-writeShellScriptBin}

`writeShellScriptBin` writes the script without any checks or Bash options.
Set the `PATH` yourself with [`lib.makeBinPath`](#function-library-lib.strings.makeBinPath):

```nix
{
  lib,
  writeShellScriptBin,
  # runtime deps (choose what you need)
  python3Minimal,
}:
writeShellScriptBin "my-shell-script" ''
  export PATH="${
    lib.makeBinPath ([
      python3Minimal
    ])
  }:$PATH"

  echo hello from script
  python3 --version
''
```

See [](#trivial-builder-writeShellScriptBin) for all arguments and more information.

## Wrap a script file with `wrapProgram` {#sec-language-bash-wrapProgram}

Use this for an existing script file that you want to package without changing its code, such as a
script from another project:

```nix
{
  lib,
  fetchurl,
  makeWrapper,
  runCommand,
  # runtime deps (depend on script)
  git,
  gnugrep,
}:
let
  # Your external shell script.
  src = fetchurl {
    url = "https://raw.githubusercontent.com/user/repository/v40.0.0/foo.sh";
    # Replace with the actual hash
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };
  binName = "foo";
  deps = [
    git
    gnugrep
  ];
in
runCommand binName
  {
    nativeBuildInputs = [ makeWrapper ];
    meta = {
      mainProgram = binName;
    };
  }
  ''
    install -Dm755 ${src} $out/bin/${binName}
    patchShebangs $out/bin/${binName}
    wrapProgram $out/bin/${binName} \
      --prefix PATH : ${lib.makeBinPath deps}
  ''
```

The build installs an executable copy of the script to `$out/bin` and wraps it so that it sees
the environment it needs.
[`patchShebangs`](#patch-shebangs.sh) replaces a shebang such as `#!/usr/bin/env bash` with a
store path, which `runCommand` does not do by itself because it skips the fixup phase.

`makeWrapper` is a setup hook, so it must be in `nativeBuildInputs`.
`wrapProgram` accepts the arguments of [`makeWrapper`](#fun-makeWrapper), except `--argv0` and
`--inherit-argv0`.
