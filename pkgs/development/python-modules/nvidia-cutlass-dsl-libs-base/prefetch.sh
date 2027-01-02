#! /usr/bin/env nix-shell
#! nix-shell -i bash -p curl jq

set -euo pipefail

pname="nvidia-cutlass-dsl-libs-base"
version=$(nix-instantiate --eval --json "$(dirname "$0")/../../../.." \
  -A "python3Packages.${pname}.version" | jq -er .)

wheelHash() {
  local filename="${package//-/_}-${version}-$1.whl" sha256
  sha256=$(jq -er --arg filename "$filename" \
    '.urls[] | select(.filename == $filename and (.yanked | not)) | .digests.sha256' <<< "$release")
  nix-hash --to-sri --type sha256 "$sha256"
}

for flavor in base core cu12 cu13; do
  package="nvidia-cutlass-dsl-libs-${flavor}"
  release=$(curl -fsSL "https://pypi.org/pypi/${package}/${version}/json")
  case "$flavor" in
    base|core)
      hash=$(wheelHash py3-none-any)
      echo "    $flavor = \"$hash\";"
      ;;
    cu*)
      echo "    $flavor = {"
      for arch in x86_64 aarch64; do
        echo "      $arch-linux = {"
        for abi in cp311 cp312 cp313 cp314 cp314t; do
          hash=$(wheelHash "${abi%t}-${abi}-manylinux_2_28_${arch}")
          echo "        $abi = \"$hash\";"
        done
        echo "      };"
      done
      echo "    };"
      ;;
  esac
done > "${pname}-hashes.nix"
