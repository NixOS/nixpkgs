{
  lib,
  callPackage,
  glslang,
  meson,
  ninja,
  pkgsCross,
  stdenv,
  wine,
}:

let
  sources = callPackage ./sources.nix { };

  mingw64 = pkgsCross.mingw-ucrt-x86_64;

  dll-build = mkVkd3dProton mingw64.stdenv;

  mkVkd3dProton =
    stdenv':
    let
      isWindows = stdenv'.hostPlatform.isWindows;
    in
    stdenv'.mkDerivation {
      inherit (sources.vkd3d-proton) pname version src;

      outputs = [
        "out"
        "dev"
      ];

      nativeBuildInputs = [
        glslang
        meson
        ninja
        wine
      ]
      # The dll-build is not used to build the Linux library. This is added, so
      # that Hydra builds and caches it.
      ++ lib.optionals (!isWindows) [ dll-build ];

      buildInputs = lib.optionals isWindows [ mingw64.windows.pthreads ];

      strictDeps = true;

      mesonBuildType = "release";

      postPatch = ''
        substituteInPlace meson.build \
          --replace-fail "vkd3d_build = vcs_tag(" \
                         "vkd3d_build = vcs_tag( fallback : '$(cat .nixpkgs-auxfiles/vkd3d_build)'", \
          --replace-fail "vkd3d_version = vcs_tag(" \
                         "vkd3d_version = vcs_tag( fallback : '$(cat .nixpkgs-auxfiles/vkd3d_version)'",
      '';

      passthru = {
        inherit sources;
      }
      // lib.optionalAttrs (!isWindows) {
        # Real d3d12.dll / d3d12core.dll PE binaries
        dll = dll-build;
      };

      meta = {
        homepage = "https://github.com/HansKristian-Work/vkd3d-proton";
        description = "Fork of VKD3D, which aims to implement the full Direct3D 12 API on top of Vulkan";
        license = lib.licenses.lgpl21Plus;
        maintainers = with lib.maintainers; [ borgvall ];
        platforms = if isWindows then lib.platforms.windows else wine.meta.platforms;
      };
    };
in
mkVkd3dProton stdenv
