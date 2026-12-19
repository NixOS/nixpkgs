#!/usr/bin/env nix-shell
#!nix-shell -i bash -p gnused nix nix-update

set -euo pipefail

package=$(dirname "$0")/package.nix
src=$(nix-build --no-out-link -A verus.src)

channel=$(grep '^channel' "$src/rust-toolchain.toml" | cut -d '"' -f 2)
IFS=. read -r major minor _ <<<"$channel"
rust=${major}_$minor

if ! nix-instantiate --eval -A "rustPackages_$rust.rustc.version" >/dev/null; then
  echo "verus needs rustPackages_$rust, which nixpkgs does not have" >&2
  exit 1
fi
sed -i "s/rustPackages_[0-9]*_[0-9]*/rustPackages_$rust/g" "$package"

for solver in z3 cvc5; do
  version=$(grep "^pub const ${solver^^}_VERSION" \
    "$src/source/cargo-verus-toolchains/src/external_deps.rs" | cut -d '"' -f 2)
  nix-update "verus.$solver" --version "$version" --override-filename "$package"
done
