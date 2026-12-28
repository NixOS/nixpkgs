{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  ninja,
  wayland,
  wayland-scanner,
  obs-studio,
  libffi,
  libx11,
  libxau,
  libxdmcp,
  libxcb,
  vulkan-headers,
  vulkan-loader,
  libGL,
  pkgsi686Linux,
  nix-update-script,
}:
let
  obs-vkcapture32 = pkgsi686Linux.obs-studio-plugins.obs-vkcapture;
in

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-vkcapture";
  version = "1.5.6";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nowrep";
    repo = "obs-vkcapture";
    tag = "v${finalAttrs.version}";
    hash = "sha256-G3nqr6bT27TfqmUp1RJ3+pnN2Nccb57u8hGMPslIQiI=";
  };

  cmakeFlags = lib.optionals stdenv.hostPlatform.isi686 [
    # We don't want to build the plugin for 32bit. The library integrates with
    # the 64bit plugin but it's necessary to be loaded into 32bit games.
    (lib.cmakeBool "BUILD_PLUGIN" false)
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    wayland-scanner
  ];
  buildInputs = [
    libGL
    libffi
    libx11
    libxau
    libxdmcp
    libxcb
    vulkan-headers
    vulkan-loader
    wayland
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isi686) [
    obs-studio
  ];

  postPatch = ''
    substituteInPlace src/glinject.c \
      --replace-fail "libGLX.so.0" "${lib.getLib libGL}/lib/libGLX.so.0" \
      --replace-fail "libX11.so.6" "${lib.getLib libx11}/lib/libX11.so.6" \
      --replace-fail "libX11-xcb.so.1" "${lib.getLib libx11}/lib/libX11-xcb.so.1" \
      --replace-fail "libxcb-dri3.so.0" "${lib.getLib libxcb}/lib/libxcb-dri3.so.0" \
      --replace-fail "libEGL.so.1" "${lib.getLib libGL}/lib/libEGL.so.1" \
      --replace-fail "libvulkan.so.1" "${lib.getLib vulkan-loader}/lib/libvulkan.so.1"
  '';

  # Support 32bit Vulkan applications by linking in the 32bit Vulkan layer and
  # the wrapper executables. Note that vkcapture and glcapture are themselves
  # wrapper scripts that simply exec gamecapture and print a warning but because
  # they take gamecapture from PATH, we must link them to the 32 bit gamecapture
  # directly.
  postInstall = lib.optionalString (stdenv.hostPlatform.system == "x86_64-linux") ''
    ln -s ${obs-vkcapture32}/share/vulkan/implicit_layer.d/obs_vkcapture_32.json \
      "$out/share/vulkan/implicit_layer.d/"
    for bin in ${obs-vkcapture32}/bin/* ; do
      ln -s ${obs-vkcapture32}/bin/obs-gamecapture "$out/bin/$(basename "$bin")32"
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Linux Vulkan/OpenGL game capture";
    homepage = "https://github.com/nowrep/obs-vkcapture";
    changelog = "https://github.com/nowrep/obs-vkcapture/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      pedrohlc
      mistyttm
    ];
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
})
