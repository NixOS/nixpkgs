#!/usr/bin/env nix-shell
#!nix-shell -i bash -p curl jq nix-update gitMinimal diffutils gnused common-updater-scripts

set -x
set -eou pipefail

# check for updates
token_args=""
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  token_args="-H \"Authorization: Bearer $GITHUB_TOKEN\""
fi

latest_tag=$(curl ${token_args} -sL "https://api.github.com/repos/repath-studio/repath-studio/releases/latest" | jq -r '.tag_name')
version="${latest_tag#v}"

set +ue
if [[ "${UPDATE_NIX_OLD_VERSION:-}" == "$version" ]]; then
  echo "Already up-to-date, version: $version"
  exit 0
fi
set -ue

NIXPKGS_PATH="$(git rev-parse --show-toplevel)"
PACKAGE_DIR="$( cd -- "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"

PACKAGE_FILE="$PACKAGE_DIR/package.nix"
<<<<<<< HEAD
<<<<<<< HEAD
PATCH_CLJ_FILE="$PACKAGE_DIR/pin-clojure.patch"
=======
<<<<<<< HEAD
PATCH_CLJ_FILE="$PACKAGE_DIR/pin-clojure.patch"
=======
PATCH_CLJ_FILE="$PACKAGE_DIR/0002-pin-clojure.patch"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
PATCH_CLJ_FILE="$PACKAGE_DIR/0002-pin-clojure.patch"
=======
PATCH_CLJ_FILE="$PACKAGE_DIR/pin-clojure.patch"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

pushd $NIXPKGS_PATH
nix-update --version="$version" repath-studio
popd

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT
pushd "$TMPDIR"

src="$(nix-build --no-link "$NIXPKGS_PATH" -A repath-studio.src)"
cp "$src/deps.edn" deps.edn

# pin clojure from the upstream's pinned version
workflow_file="$src/.github/workflows/desktop-app.yml"
clj_version="$(
  grep -A 10 "uses:.*setup-clojure" "$workflow_file" |
    grep "cli:" |
    head -n1 |
    sed -E 's/.*cli:\s+([0-9]+\.[0-9]+\.[0-9]+).*/\1/'
)"

if [[ -z "$clj_version" ]]; then
  echo "Error: Could not parse clojure version from $workflow_file" >&2
  exit 1
fi

mkdir -p a b
cp deps.edn a/deps.edn
cp deps.edn b/deps.edn

# insert clojure dep at start of :deps map
sed -i "0,/:deps {/s|:deps {|:deps {org.clojure/clojure {:mvn/version \"$clj_version\"}\n        |" b/deps.edn
diff -u --label=a/deps.edn --label=b/deps.edn a/deps.edn b/deps.edn >"$PATCH_CLJ_FILE" || true

rm -rf a b

# pyodide dependencies

pyodide_version="$(jq -r '.devDependencies.pyodide // .dependencies.pyodide' "$src/package.json")"
pyodide_lock="$(curl -sL "https://registry.npmjs.org/pyodide/-/pyodide-${pyodide_version}.tgz" | tar -zxOf - package/pyodide-lock.json)"

update_pyodide_dep() {
  local repo="$1"
  local src_attr="$2"

  local version
  version="$(jq -r --arg r "$repo" '.packages[$r].version' <<<"$pyodide_lock")"
  local current_rev
  current_rev="$(nix-instantiate --eval -E "let pkgs = import $NIXPKGS_PATH {}; in pkgs.repath-studio.passthru.$src_attr.rev" | tr -d '"')"

  if [[ -n "$version" && "$version" != "null" && "$current_rev" != "v$version" ]]; then
    (cd "$NIXPKGS_PATH" && update-source-version repath-studio --source-key="passthru.$src_attr" --rev="v$version" --ignore-same-version)
  fi
}

update_pyodide_dep jedi jediSrc
update_pyodide_dep parso parsoSrc

# clojure home

dummy_hash="sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
sed -i "s|outputHash = \".*\";|outputHash = \"$dummy_hash\";|" "$PACKAGE_FILE"

# expect failure to get new hash
set +e
new_clj_home_hash="$(
  nix-build --no-link -A repath-studio.passthru.clojureHome "$NIXPKGS_PATH" 2>&1 >/dev/null |
    grep "got:" | cut -d':' -f2 | sed 's| ||g'
)"
set -e

if [[ -z "$new_clj_home_hash" ]]; then
  echo "Failed to get new clojure home hash." >&2
  exit 1
fi

sed -i "s|\"$dummy_hash\"|\"$new_clj_home_hash\"|g" "$PACKAGE_FILE"

echo "Update to $version complete."
