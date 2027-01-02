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

    # included in debian/patches/0107-backport-fixes-by-comparing-n8.1.4-and-release-8.1.patch
    patches = lib.filter (p: p.name or "" != "vulkan-headers-1.4.370-compat.patch") old.patches;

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
