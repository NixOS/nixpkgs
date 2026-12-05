#!/usr/bin/env nix-shell
#!nix-shell -i bash -p bash coreutils curl gnugrep gnused jq nix

set -euo pipefail

pkg=gvisor
repo=gvisor/gvisor
package_file=pkgs/by-name/gv/gvisor/package.nix
fake_hash="sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="

curl_args=(--fail --silent --show-error --location)
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  curl_args+=(--user ":$GITHUB_TOKEN")
fi

# Releases are tagged `release-<YYYYMMDD>.<n>`.
latest_version=$(
  curl "${curl_args[@]}" "https://api.github.com/repos/$repo/releases/latest" \
    | jq -r '.tag_name | sub("^release-"; "")'
)
current_version=$(grep -oP '(?<=version = ")[^"]*' "$package_file")

if [[ "$current_version" == "$latest_version" ]]; then
  echo "$pkg is up to date: $current_version"
  exit 0
fi

echo "Updating $pkg $current_version -> $latest_version"

# Builds the given fixed-output attribute, whose hash must be wrong, and
# prints the hash that Nix reports for it. Fails if the build fails for any
# other reason; call it in a plain assignment so that `set -e` applies.
reported_hash() {
  local log hash
  log=$(nix-build --no-out-link -A "$1" 2>&1 || true)
  hash=$(grep -oP '(?<=got:)\s*sha256-\S+' <<< "$log" | tr -d '[:space:]' || true)
  if [[ -z "$hash" ]]; then
    tail -n 30 <<< "$log" >&2
    echo "Error: could not compute the hash of $1" >&2
    exit 1
  fi
  echo "$hash"
}

# Replaces the hash on the line after the line matching the given pattern.
set_hash_after() {
  sed -i "/$1/{n;s|hash = \"[^\"]*\";|hash = \"$2\";|}" "$package_file"
}

src_anchor='tag = "release-\${version}";'

sed -i "s|^\([[:space:]]*version = \"\)[^\"]*\(\";\)|\1$latest_version\2|" "$package_file"

# Module resolution reads MODULE.bazel files from a pinned snapshot of the
# Bazel Central Registry, which must contain every module version that the
# new release requires.
registry_rev=$(
  curl "${curl_args[@]}" "https://api.github.com/repos/bazelbuild/bazel-central-registry/commits/main" \
    | jq -r '.sha'
)
sed -i "/repo = \"bazel-central-registry\";/{n;s|rev = \"[0-9a-f]*\";|rev = \"$registry_rev\";|}" "$package_file"
registry_anchor="rev = \"$registry_rev\";"
set_hash_after "$registry_anchor" "$fake_hash"
registry_hash=$(reported_hash "$pkg.registry")
set_hash_after "$registry_anchor" "$registry_hash"

set_hash_after "$src_anchor" "$fake_hash"
src_hash=$(reported_hash "$pkg.src")
set_hash_after "$src_anchor" "$src_hash"

# The dependency archive is the same on every system, so this machine's
# result is valid for all of them. Fetching uses the patched build
# configuration, so this fails if use-nixpkgs-toolchains.patch no longer
# applies.
set_deps_hash() {
  sed -i "/^  fetchAttrs = {/,/^  };/s|hash = \"[^\"]*\";|hash = \"$1\";|" "$package_file"
}
set_deps_hash "$fake_hash"
deps_hash=$(reported_hash "$pkg.deps")
set_deps_hash "$deps_hash"
