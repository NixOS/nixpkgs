{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  systemdLibs,
  libxkbcommon,
  libdrm,
  libGL,
  freetype,
  fontconfig,
  zlib,
  rustPlatform,
  rustc,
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
let
  compilerName =
    if stdenv.cc.isClang then
      "clang"
    else if stdenv.cc.isGNU then
      "gcc"
    else
      "unknown";
  ar =
    stdenv.cc.bintools.targetPrefix
    + {
      "clang" = "llvm-ar";
      "gcc" = "gcc-ar";
      "unknown" = "ar";
    }
    ."${compilerName}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "kmscon";
  version = "10.1.3-unstable-2026-12-12";

  src = fetchFromGitHub {
    owner = "kmscon";
    repo = "kmscon";
    # tag = "v${finalAttrs.version}";
    rev = "8f6af4273d01b77ca3b5b955118cd75bf2ea36ce";
    hash = "sha256-y5XXc77IWSUbZVwwfreYki71xsVl6WduIGmaq9j2RvU=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    hash = "sha256-qU//O4b4F790cP2Dtae72/0CP7I0ilgBYig7OdIHzD8=";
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

  preConfigure = ''
    export AR="${ar}"
    export AR_FOR_BUILD="${ar}"
  '';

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
