{
  lib,
  fetchFromGitHub,
  stdenv,
  ensureNewerSourcesForZipFilesHook,
  python3,
  pkg-config,
  wafHook,
  SDL2,
  libx11,
  freetype,
  opusfile,
  libopus,
  libogg,
  libvorbis,
  bzip2,
  hlsdk-portable,
  makeWrapper,

  # Options
  buildSdk ? stdenv.buildPlatform.is64bit,
  buildServer ? false,
}:
let
  exe = if buildServer then "xash" else "xash3d";
in
stdenv.mkDerivation {
  pname = "xash3d-fwgs";
  version = "0-unstable-2026-12-19";

  src = fetchFromGitHub {
    owner = "FWGS";
    repo = "xash3d-fwgs";
    fetchSubmodules = true;
    rev = "34ed1e23016aded606f7b9f3f0da0554f8861e47";
    hash = "sha256-yF8l2g0s81cdcXVXZONnDU8hlYpVjGPybKcSXL54XZ0=";
  };

  nativeBuildInputs = [
    ensureNewerSourcesForZipFilesHook
    python3
    pkg-config
    wafHook
    makeWrapper
  ];

  buildInputs =
    lib.optionals (!buildServer) [
      freetype
      opusfile
      libopus
      libogg
      libvorbis
      bzip2
      SDL2
    ]
    ++ lib.optionals (!buildServer && stdenv.hostPlatform.isLinux) [
      libx11
    ];

  dontAddPrefix = true;

  wafConfigureFlags = [
    "-T release"
  ]
  ++ lib.optionals buildServer [
    "-d"
  ]
  ++ lib.optionals (!buildServer) [
    "--sdl-use-pkgconfig"
  ]
  ++ lib.optionals stdenv.buildPlatform.is64bit [ "-8" ];

  wafInstallFlags = [ "--destdir=${placeholder "out"}/lib" ];

  postInstall = ''
    mkdir -p $out/bin
    mv $out/lib/${exe} $out/bin/${exe}-unwrapped
    makeWrapper $out/bin/${exe}-unwrapped $out/bin/${exe} \
      --set XASH3D_RODIR $out/lib/valve \
      --run "export XASH3D_BASEDIR=\$HOME/.xash3d/" \
      --prefix ${
        if stdenv.hostPlatform.isDarwin then "DYLD_LIBRARY_PATH" else "LD_LIBRARY_PATH"
      } : "$out/lib"
  ''
  + lib.optionalString buildSdk "cp -TR ${hlsdk-portable}/valve $out/lib/valve";

  meta = {
    homepage = "https://github.com/FWGS/xash3d-fwgs";
    description = "Xash3D FWGS engine";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      r4v3n6101
      reylak
    ];
    mainProgram = exe;
  };
}
