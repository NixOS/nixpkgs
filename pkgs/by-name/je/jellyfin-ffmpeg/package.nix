{
  ffmpeg_8-full,
  fetchFromGitHub,
  lib,
}:

let
  version = "8.1.4-1";
in

(ffmpeg_8-full.override {
  inherit version; # Important! This sets the ABI.
  source = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-ffmpeg";
    tag = "v${version}";
    hash = "sha256-KuGYWDbpXewB2GoUaK1DSugSeUxj7Phvta9M/BOFf74=";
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

    configureFlags = old.configureFlags ++ [
      "--extra-version=Jellyfin"
    ];

    patches = old.patches ++ [
      # revert vulkan-headers change we already apply to all ffmpegs
      ./revert-duplicate-change.patch
    ];

    postPatch = ''
      for file in $(cat debian/patches/series); do
        echo "applying Jellyfin patch $file"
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
