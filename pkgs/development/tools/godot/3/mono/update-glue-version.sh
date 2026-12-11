#! /usr/bin/env nix-shell
#! nix-shell -i bash -p unzip wget godot3.patch-godot-bin -I nixpkgs=.
# shellcheck shell=bash

# This script updates the hard-coded glue_version in:
#
#    patches/gen_cs_glue_version.py/hardcodeGlueVersionFor.patch
#
# It does so by pulling it from the official build.

set -e

if [[ -z "$1" ]]; then
  gdversion=$(nix-instantiate --eval --raw -A ${UPDATE_NIX_ATTR_PATH:-godot3}.version)
else
  gdversion=$1
fi

<<<<<<< HEAD
<<<<<<< HEAD
# Download and extract the official stable 64-bit X11 mono build of Godot.
=======
<<<<<<< HEAD
# Download and extract the official stable 64-bit X11 mono build of Godot.
=======
# Download and extract the official stable 64-bit headless mono build of Godot.
# Unlike the X11 build, it can run without a display.
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
# Download and extract the official stable 64-bit headless mono build of Godot.
# Unlike the X11 build, it can run without a display.
=======
# Download and extract the official stable 64-bit X11 mono build of Godot.
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
tmpdir="$(mktemp -d)"
trap 'rm -rf -- "$tmpdir"' EXIT
gddir="$tmpdir"/gd
gluedir="$tmpdir"/glue
mkdir -p "$gddir" "$gluedir"

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
wget -O "$gddir"/Godot_v$gdversion-stable_mono_x11_64.zip "https://downloads.godotengine.org/?version=$gdversion&flavor=stable&slug=mono_x11_64.zip&platform=linux.64"
unzip "$gddir"/Godot_v$gdversion-stable_mono_x11_64.zip -d "$gddir"

# Generate the mono glue from the official build.
patch-godot-bin "$gddir"/Godot_v$gdversion-stable_mono_x11_64/Godot_v$gdversion-stable_mono_x11.64
"$gddir"/Godot_v$gdversion-stable_mono_x11_64/Godot_v$gdversion-stable_mono_x11.64 --generate-mono-glue "$gluedir"
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
wget -O "$gddir"/Godot_v$gdversion-stable_mono_linux_headless_64.zip "https://downloads.godotengine.org/?version=$gdversion&flavor=stable&slug=mono_linux_headless_64.zip&platform=linux.64"
unzip "$gddir"/Godot_v$gdversion-stable_mono_linux_headless_64.zip -d "$gddir"

# Generate the mono glue from the official build.
patch-godot-bin "$gddir"/Godot_v$gdversion-stable_mono_linux_headless_64/Godot_v$gdversion-stable_mono_linux_headless.64
"$gddir"/Godot_v$gdversion-stable_mono_linux_headless_64/Godot_v$gdversion-stable_mono_linux_headless.64 --generate-mono-glue "$gluedir"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
wget -O "$gddir"/Godot_v$gdversion-stable_mono_x11_64.zip "https://downloads.godotengine.org/?version=$gdversion&flavor=stable&slug=mono_x11_64.zip&platform=linux.64"
unzip "$gddir"/Godot_v$gdversion-stable_mono_x11_64.zip -d "$gddir"

# Generate the mono glue from the official build.
patch-godot-bin "$gddir"/Godot_v$gdversion-stable_mono_x11_64/Godot_v$gdversion-stable_mono_x11.64
"$gddir"/Godot_v$gdversion-stable_mono_x11_64/Godot_v$gdversion-stable_mono_x11.64 --generate-mono-glue "$gluedir"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

# Extract the glue version.
glueversion=$(grep -Po '(?<=get_cs_glue_version\(\) \{ return )[0-9]+(?=; \})' "$gluedir"/mono_glue.gen.cpp)

patch="$(dirname "${BASH_SOURCE[0]}")"/patches/gen_cs_glue_version.py/hardcodeGlueVersion.patch

# Update the patch with the obtained glue version.
sed -i "s/^+    glue_version = [0-9]\+$/+    glue_version = $glueversion/" "$patch"

echo "Updated $patch with glue_version: $glueversion"
