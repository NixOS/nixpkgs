{
  ffmpeg_8-full,
  fetchFromGitHub,
  fetchurl,
  lib,
}:

let
  version = "8.1.3-2";
in

(ffmpeg_8-full.override {
  inherit version; # Important! This sets the ABI.
  source = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-ffmpeg";
    tag = "v${version}";
    hash = "sha256-m6A/d7WszBzAqRAVkzN0PL0do9vZlceucDBgwT5VILE=";
  };
  buildFfplay = false; # requires SDL2 which gets disabled
  buildFfprobe = true; # required by various programs like Immich

  # dependencies with big closure sizes that are not enabled by upstream in
  # https://github.com/jellyfin/jellyfin-ffmpeg/tree/jellyfin/builder/scripts.d
  withFrei0r = false;
  withRav1e = false;
  withSamba = false;
  withSdl2 = false;
  withWhisper = false;
}).overrideAttrs
  (old: {
    pname = "jellyfin-ffmpeg";

    patches = (old.patches or [ ]) ++ [
      # Backport jellyfin/jellyfin-ffmpeg#806 (merged, not yet released): keep the display matrix
      # (rotation) through the filter graph with -noautorotate. Remove on the next version bump.
      (fetchurl {
        url = "https://github.com/jellyfin/jellyfin-ffmpeg/raw/64bf9db0fcc51454f129eb6f8d817ad43f476695/debian/patches/0107-backport-fixes-to-preserve-display-matrix-in-filter-graph.patch";
        hash = "sha256-NbCjHoLk2r39+Gg/z3xQoqrsKaCpe8Wpc60kuDIR/1g=";
      })
    ];

    configureFlags = old.configureFlags ++ [
      "--extra-version=Jellyfin"
    ];

    postPatch = ''
      for file in $(cat debian/patches/series); do
        patch -p1 < debian/patches/$file
      done

      ${old.postPatch or ""}

      # Avoid a collision with libc++'s <version> on case-insensitive filesystems.
      mv VERSION{,.bak}
      substituteInPlace ffbuild/version.sh \
        --replace-fail "cat VERSION" "cat VERSION.bak"
    '';

    meta = {
      inherit (old.meta) license mainProgram;
      changelog = "https://github.com/jellyfin/jellyfin-ffmpeg/releases/tag/v${version}";
      description = "${old.meta.description} (Jellyfin fork)";
      homepage = "https://github.com/jellyfin/jellyfin-ffmpeg";
      maintainers = with lib.maintainers; [
        dotlambda
        justinas
      ];
      pkgConfigModules = [ "libavutil" ];
    };
  })
