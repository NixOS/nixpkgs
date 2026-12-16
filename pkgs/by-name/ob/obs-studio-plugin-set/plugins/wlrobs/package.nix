{
  lib,
  stdenv,
  fetchFromSourcehut,
  meson,
  pkg-config,
  ninja,
  wayland,
  obs-studio,
  libx11,
  writeShellScript,
  mercurial,
  common-updater-scripts,
  coreutils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wlrobs";
  version = "1.2-unstable-2026-08-16";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromSourcehut {
    vc = "hg";
    owner = "~scoopta";
    repo = "wlrobs";
    rev = "dfb08ebd23651abac8bd4aa179f1295ad3bc4fd5";
    hash = "sha256-cgP3APnH0ijAYI9QE0OTLEDjKTQD3nl0dSYfGrixuPg=";
  };

  nativeBuildInputs = [
    meson
    pkg-config
    ninja
  ];
  buildInputs = [
    wayland
    obs-studio
    libx11
  ];

  passthru.updateScript = writeShellScript "update-wlrobs" ''
    set -euo pipefail
    export PATH=${
      lib.makeBinPath [
        mercurial
        common-updater-scripts
        coreutils
      ]
    }

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT

    hg clone --noupdate --quiet ${finalAttrs.meta.homepage} "$tmp/repo"
    rev=$(hg log -R "$tmp/repo" -r default -T '{node}')
    date=$(hg log -R "$tmp/repo" -r default -T '{date|shortdate}')
    tag=$(hg log -R "$tmp/repo" -r default -T '{latesttag}')

    update-source-version "''${UPDATE_NIX_ATTR_PATH:-obs-studio-plugins.wlrobs}" "''${tag#v}-unstable-$date" --rev="$rev"
  '';

  meta = {
    description = "Obs-studio plugin that allows you to screen capture on wlroots based wayland compositors";
    homepage = "https://hg.sr.ht/~scoopta/wlrobs";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
})
