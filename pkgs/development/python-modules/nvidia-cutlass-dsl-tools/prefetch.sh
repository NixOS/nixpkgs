#! /usr/bin/env nix-shell
#! nix-shell -i sh -p curl jq

# Abort on the first failure: without this, a 404 would silently emit an empty hash.
set -eu

pname="nvidia-cutlass-dsl-tools"
outfile="${pname}-hashes.nix"
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
nixpkgs_root=$(CDPATH= cd -- "$script_dir/../../../.." && pwd)
version=$(NIX_PATH="nixpkgs=$nixpkgs_root" nix-instantiate --eval -E \
  "(import <nixpkgs> { config.allowUnfree = true; }).python3Packages.${pname}.version" | jq -r)

# Clear file
rm -f "$outfile"

json=$(curl -fsSL "https://pypi.org/pypi/$pname/$version/json")

prefetch() {
  filename=$1
  url=$(printf '%s' "$json" | jq -r --arg filename "$filename" \
    '.urls[] | select(.filename == $filename) | .url')
  if [ -z "$url" ]; then
    echo "error: no wheel named $filename in the PyPI release for version $version" >&2
    exit 1
  fi

  sha256=$(nix-prefetch-url "$url")
  nix-hash --to-sri --type sha256 "$sha256"
}

for system in "x86_64-linux" "aarch64-linux"; do
  case "$system" in
    "x86_64-linux") platform="manylinux_2_28_x86_64" ;;
    "aarch64-linux") platform="manylinux_2_28_aarch64" ;;
  esac
  echo "${system} = {" >>"$outfile"
  for abi_version in "311" "312" "313" "314" "314t"; do
    python_version=${abi_version%t}
    filename="nvidia_cutlass_dsl_tools-${version}-cp${python_version}-cp${abi_version}-${platform}.whl"
    echo "Fetching $filename"
    hash=$(prefetch "$filename")
    echo "  cp${abi_version} = \"${hash}\";" >>"$outfile"
  done
  echo "};" >>"$outfile"
done
