# shellcheck shell=bash

# Print, NUL-separated, every path under the given directories in the order
# they should be put into a nixpkgs tarball.
#
# The compressor finds more redundancy when similar files are close together:
# lockfiles of different packages share many dependencies (and hashes), but
# sorted by path they are too far apart for the compression window. So after
# the directories, sort files by extension, then everything but .nix files by
# name (putting e.g. all Cargo.lock files together), and then by path.

for dir in "$@"; do
  find "$dir" -type d -print0
done | LC_ALL=C sort -z

for dir in "$@"; do
  find "$dir" ! -type d -print0
done | awk -v RS='\0' -v ORS='\0' '{
  name = $0
  sub(/.*\//, "", name)
  ext = ""
  if (match(name, /.\.[^.]*$/)) ext = substr(name, RSTART + 1)
  print ext "/" (ext == ".nix" ? "" : name) "/" $0
}' | LC_ALL=C sort -z | sed -z 's|^[^/]*/[^/]*/||'
