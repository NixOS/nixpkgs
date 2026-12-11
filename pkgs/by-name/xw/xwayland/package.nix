{
  dri-pkgconfig-stub,
  egl-wayland,
  epoll-shim,
  evdev-proto,
  bash,
  libepoxy,
  fetchurl,
  font-util,
  lib,
  libdecor,
  libgbm,
  libei,
  libGL,
  libGLU,
  libx11,
  libxau,
  libxaw,
  libxdmcp,
  libxext,
  libxfixes,
  libxfont_2,
  libxmu,
  libxpm,
  libxrender,
  libxres,
  libxt,
  libdrm,
  libtirpc,
  # Disable withLibunwind as LLVM's libunwind will conflict and does not support the right symbols.
  withLibunwind ? !(stdenv.hostPlatform.useLLVM or false),
  libunwind,
  libxcb,
  libxkbfile,
  libxshmfence,
  libxcvt,
  mesa-gl-headers,
  meson,
  ninja,
  openssl,
  pkg-config,
  pixman,
  stdenv,
  systemdLibs,
  wayland,
  wayland-protocols,
  wayland-scanner,
  xkbcomp,
  xkeyboard_config,
  xorgproto,
  xtrans,
  zlib,
  defaultFontPath ? "",
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xwayland";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "24.1.15";

  src = fetchurl {
    url = "mirror://xorg/individual/xserver/xwayland-${finalAttrs.version}.tar.xz";
    hash = "sha256-cxG0vNoiz8GcuZaA6xw1z8HqiFmBMQY58EKf4pSMEi4=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "26.1.0";

  src = fetchurl {
    url = "mirror://xorg/individual/xserver/xwayland-${finalAttrs.version}.tar.xz";
    hash = "sha256-OuCMIB3X/NtrtPNKndpQJDGztBWfpffdxd14r0NEWFA=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "24.1.15";

  src = fetchurl {
    url = "mirror://xorg/individual/xserver/xwayland-${finalAttrs.version}.tar.xz";
    hash = "sha256-cxG0vNoiz8GcuZaA6xw1z8HqiFmBMQY58EKf4pSMEi4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace os/utils.c \
      --replace-fail '/bin/sh' '${lib.getExe' bash "sh"}'
  '';

  depsBuildBuild = [
    pkg-config
  ];
  nativeBuildInputs = [
    pkg-config
    meson
    ninja
    wayland-scanner
  ];
  buildInputs = [
    dri-pkgconfig-stub
    egl-wayland
    libdecor
    libgbm
    libepoxy
    libei
    font-util
    libGL
    libGLU
    libx11
    libxau
    libxaw
    libxdmcp
    libxext
    libxfixes
    libxfont_2
    libxmu
    libxpm
    libxrender
    libxres
    libxt
    libdrm
    libxcb
    libxkbfile
    libxshmfence
    libxcvt
    mesa-gl-headers
    openssl
    pixman
    wayland
    wayland-protocols
    xkbcomp
    xorgproto
    xtrans
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libtirpc
    systemdLibs
  ]
  ++ lib.optionals stdenv.hostPlatform.isFreeBSD [
    epoll-shim
    evdev-proto
  ]
  ++ lib.optionals withLibunwind [
    libunwind
  ];
  mesonFlags = [
    (lib.mesonBool "xcsecurity" true)
    (lib.mesonOption "default_font_path" defaultFontPath)
    (lib.mesonOption "xkb_bin_dir" "${xkbcomp}/bin")
    (lib.mesonOption "xkb_dir" "${xkeyboard_config}/etc/X11/xkb")
    (lib.mesonOption "xkb_output_dir" "${placeholder "out"}/share/X11/xkb/compiled")
    (lib.mesonBool "libunwind" withLibunwind)
  ];

  passthru.updateScript = gitUpdater {
    # No nicer place to find latest release.
    url = "https://gitlab.freedesktop.org/xorg/xserver.git";
    rev-prefix = "xwayland-";
  };

  meta = {
    description = "X server for interfacing X11 apps with the Wayland protocol";
    homepage = "https://gitlab.freedesktop.org/xorg/xserver";
    license = lib.licenses.mit;
    mainProgram = "Xwayland";
    maintainers = with lib.maintainers; [
      emantor
      k900
    ];
    platforms = lib.platforms.linux ++ lib.platforms.freebsd;
  };
})
