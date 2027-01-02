{
  lib,
  writeShellApplication,
  cargo,
  coreutils,
  gnugrep,
  gnused,
  rustc,
}:

{
  # Directory containing the Cargo.toml and Cargo.lock
  crateDir,
  # Nix file containing the version of the package as a literal string
  packageFile,
}:

let
  updateScript = writeShellApplication {
    name = "in-tree-cargo-update-script";
    runtimeInputs = [
      cargo
      coreutils
      gnugrep
      gnused
      rustc
    ];
    text = ''
      crate_dir="$1"
      package_file="$2"
      manifest="$crate_dir/Cargo.toml"
      lockfile="$crate_dir/Cargo.lock"

      old_version="$UPDATE_NIX_OLD_VERSION"
      if [[ ! "$old_version" =~ ^([0-9]+\.[0-9]+)\.([0-9]+)$ ]]; then
        echo "Version '$old_version' is not of the form x.y.z" >&2
        exit 1
      fi
      new_version="''${BASH_REMATCH[1]}.$(( BASH_REMATCH[2] + 1 ))"

      version_line="^\s*version = \"''${old_version//./\\.}\";?$"
      for file in "$manifest" "$package_file"; do
        if [[ "$(grep --extended-regexp --count "$version_line" "$file")" != 1 ]]; then
          echo "Expected exactly one line setting version $old_version in $file" >&2
          echo "Hint: does $file include a literal "'`version = "..."`'"?" >&2
          exit 1
        fi
      done

      cargo_update=(
        cargo update
        --config 'registry.global-min-publish-age="7 days"'
        --manifest-path "$manifest"
      )

      old_lock="$(sha256sum "$lockfile")"
      "''${cargo_update[@]}"
      if [[ "$(sha256sum "$lockfile")" == "$old_lock" ]]; then
        echo "No dependency updates available" >&2
        exit 0
      fi

      sed --in-place --regexp-extended \
        "/$version_line/s/\"[^\"]+\"/\"$new_version\"/" \
        "$manifest" "$package_file"
      "''${cargo_update[@]}" --workspace
    '';
  };
in
[
  (lib.getExe updateScript)
  crateDir
  packageFile
]
