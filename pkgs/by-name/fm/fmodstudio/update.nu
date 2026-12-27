#!/usr/bin/env nix-shell
#!nix-shell -i nu -p nushell

# Skip releases labelled "Early Access" on https://www.fmod.com/download.
const early_access_versions = ["2.04.01"]

def parse-version []: string -> record<major: int, minor: int, patch: int> {
  split row "." | into int | {major: $in.0, minor: $in.1, patch: $in.2}
}

def is-newer [version: string, than: string]: nothing -> bool {
  $version != $than and ([$than $version] | latest) == $version
}

def latest []: list<string> -> oneof<string, nothing> {
  sort-by {|version| $version | parse-version | values } | last
}

def major-minor [major: int, minor: int]: nothing -> string {
  $"($major).($minor | fill --alignment right --character '0' --width 2)"
}

def latest-release [major_minor: string, --optional]: nothing -> oneof<string, nothing> {
  # www.fmod.com renders its docs with JavaScript. This host serves them as
  # static HTML.
  let url = $"https://d1s9dnlmdewoh1.cloudfront.net/($major_minor)/studio/welcome-to-fmod-studio-revision-history.html"
  let response = http get --full --allow-errors $url
  if $optional and $response.status == 404 {
    return null
  }
  if $response.status != 200 {
    error make { msg: $"GET ($url) returned ($response.status)" }
  }
  $response.body
    | parse --regex '(?<version>\d+\.\d+\.\d+) - Studio Tool'
    | get version
    | latest
}

def eval-attr [attr: string, path: string]: nothing -> string {
  ^nix eval --raw --file . $"($attr).($path)"
}

def ensure-early-access-versions-pruned [old_version: string]: nothing -> nothing {
  let stale = $early_access_versions | where not (is-newer $it $old_version)
  if ($stale | is-not-empty) {
    print --stderr $"Remove ($stale | str join ', ') from `early_access_versions` in update.nu. Only versions newer than ($old_version) belong there."
    exit 1
  }
}

def latest-version [version: string]: nothing -> string {
  let parts = $version | parse-version
  [
    (latest-release (major-minor $parts.major $parts.minor))
    (latest-release --optional (major-minor $parts.major ($parts.minor + 1)))
    (latest-release --optional (major-minor ($parts.major + 1) 0))
  ]
    | compact
    | where $it not-in $early_access_versions
    | latest
}

# update-source-version rejects requireFile sources with an SRI hash, because
# their `outputHashAlgo` is empty.
# TODO: switch to update-source-version once
# https://github.com/NixOS/nixpkgs/pull/600808 is merged.
def bump-version-with-fake-hash [attr: string, old_version: string, new_version: string]: nothing -> nothing {
  let old_hash = eval-attr $attr src.outputHash
  let file = eval-attr $attr meta.position | str replace --regex ':\d+$' ''
  open --raw $file
    | str replace $'version = "($old_version)";' $'version = "($new_version)";'
    | str replace $'"($old_hash)"' 'lib.fakeHash'
    | save --force $file
}

def main [] {
  let attr = $env.UPDATE_NIX_ATTR_PATH
  let old_version = $env.UPDATE_NIX_OLD_VERSION

  ensure-early-access-versions-pruned $old_version

  let new_version = latest-version $old_version

  if not (is-newer $new_version $old_version) {
    return
  }

  bump-version-with-fake-hash $attr $old_version $new_version

  let deb = eval-attr $attr src.name
  print --stderr $"Updated ($attr) to ($new_version) with `lib.fakeHash` as its hash.
Download ($deb) from https://www.fmod.com/download and run:
  nix store add --mode flat ($deb)
  nix hash file ($deb)
Then replace `lib.fakeHash` with the printed hash.
If the download page labels ($new_version) as Early Access, revert the changes to package.nix instead. Then add ($new_version) to `early_access_versions` in update.nu and run the update again."
  exit 1
}
