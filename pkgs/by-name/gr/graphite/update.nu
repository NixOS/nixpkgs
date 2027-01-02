#!/usr/bin/env nix-shell
#!nix-shell -i nu -p nushell nix-update nix

def archives [rev: string, lock: string] {
  http get --raw $"https://raw.githubusercontent.com/GraphiteEditor/Graphite/($rev)/($lock)"
  | lines
  | where $it != ""
  | chunks 2
  | each {|archive|
    {
      url: $archive.0
      hash: (^nix hash convert --hash-algo sha256 --to sri $archive.1 | str trim)
    }
  }
}

^nix-update graphite

let version = ^nix-instantiate --eval --raw --attr graphite.version
let rev = http get $"https://api.github.com/repos/GraphiteEditor/Graphite/commits/v($version)" | get sha

{
  rev: $rev
  branding: (archives $rev ".branding")
  uiAssets: (archives $rev "desktop/ui-egui/.assets")
}
| to json --indent 2
| $in + "\n"
| save --force ./pkgs/by-name/gr/graphite/sources.json
