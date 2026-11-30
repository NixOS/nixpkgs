{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  systemdLibs,
  libxkbcommon,
  libdrm,
  libGLU,
  libGL,
  freetype,
  fontconfig,
  zlib,
  rustPlatform,
  cargo,
  rustc,
  pango,
  pkg-config,
  docbook_xsl,
  docbook_xml_dtd_42,
  python3,
  ncurses,
  libxslt,
  libgbm,
  seatd,
  dbus,
  pam,
  ninja,
  check,
  bash,
  inotify-tools,
  buildPackages,
  nix-update-script,
  nixosTests,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "kmscon";
  version = "10.1.2-unstable-2026-11-27";

  src = fetchFromGitHub {
    owner = "kmscon";
    repo = "kmscon";
    # tag = "v${finalAttrs.version}";
    rev = "5abbc3d5dba90b5e33f5276db716c319134c4943";
    hash = "sha256-4yVbDSyTl5X1g4CvcrojHB7wtG5K1pxMaeas01fXv20=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    hash = "sha256-Rk693whXfIS71A5Xg+kodQNILr0bf9Dnta0rq94iulg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  depsBuildBuild = [
    buildPackages.stdenv.cc
  ];

  buildInputs = [
    libGL
    libdrm
    libxkbcommon
    freetype
    fontconfig
    zlib
    pango
    systemdLibs
    libgbm
    seatd
    dbus
    pam
    check
    # Needed for autoPatchShebangs when strictDeps = true
    bash
  ];

  nativeBuildInputs = [
    meson
    ninja
    docbook_xsl
    pkg-config
    libxslt # xsltproc
    docbook_xml_dtd_42
    python3
    ncurses
    zlib
    rustc
  ];

  outputs = [
    "out"
    "man"
  ];

  mesonFlags = [
    (lib.mesonEnable "libseat" true)
    (lib.mesonEnable "dracut" false)
  ];

  env = {
    PKG_CONFIG_SYSTEMD_SYSTEMDSYSTEMUNITDIR = "${placeholder "out"}/lib/systemd/system";
    MESON_PACKAGE_CACHE_DIR = "${finalAttrs.cargoDeps}/source-registry-0";
  };

  postPatch = ''
    patchShebangs scripts/terminfo
  '';

  postFixup = ''
    substituteInPlace $out/bin/kmscon-launch-gui \
      --replace-fail "inotifywait" "${lib.getExe' inotify-tools "inotifywait"}"
  '';

  passthru = {
    tests.kmscon = nixosTests.kmscon;
    updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };
  };

  meta = {
    description = "KMS/DRM based System Console";
    mainProgram = "kmscon";
    homepage = "https://www.freedesktop.org/wiki/Software/kmscon/";
    # changelog = "https://github.com/kmscon/kmscon/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      lgpl21Plus
      ofl
    ];
    maintainers = with lib.maintainers; [ ccicnce113424 ];
    platforms = lib.platforms.linux;
  };
})
