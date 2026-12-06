#!/usr/bin/env nix-shell
#!nix-shell -i bash -p gnused nix nix-update

set -euo pipefail

package=$(dirname "$0")/package.nix
src=$(nix-build --no-out-link -A verus.src)

rust=$(sed -n 's/^channel = "\([0-9]*\)\.\([0-9]*\)\..*"$/\1_\2/p' "$src/rust-toolchain.toml")
z3=$(sed -n 's/^pub const Z3_VERSION: &str = "\(.*\)";$/\1/p' \
  "$src/source/cargo-verus-toolchains/src/external_deps.rs")

if ! nix-instantiate --eval -A "rustPackages_$rust.rustc.version" >/dev/null; then
  echo "verus needs rustPackages_$rust, which nixpkgs does not have" >&2
  exit 1
fi
sed -i "s/rustPackages_[0-9]*_[0-9]*/rustPackages_$rust/g" "$package"

nix-update verus.z3 --version "$z3" --override-filename "$package"
