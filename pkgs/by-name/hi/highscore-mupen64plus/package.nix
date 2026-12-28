{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libGL,
  libhighscore,
  highscore-mupen64plus-core,

  # Emulation mode: Performance
  gliden64,
  highscore-mupen64plus-rsp-hle,

  # Emulation mode: Accuracy
  highscore-mupen64plus-rsp-parallel,
  highscore-mupen64plus-video-parallel,

  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "highscore-mupen64plus";
  version = "0-unstable-2026-10-28";

  src = fetchFromGitHub {
    owner = "highscore-emu";
    repo = "mupen64plus-highscore";
    rev = "2a9b0fc2fb7a570ea6ffe88ed44640f2f53e07dd";
    hash = "sha256-mh5lqz6+NWeOe62RVjng8plp+K4AgutynY+T2ORSjS0=";
  };

  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail "run_command('git', 'describe', '--always', '--dirty', check: false).stdout().strip()" \
        "'${finalAttrs.src.rev}'"
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libGL
    libhighscore
    highscore-mupen64plus-core
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  postInstall = ''
    mkdir -p $out/lib/mupen64plus $out/share
    ln -s ${highscore-mupen64plus-core}/share/mupen64plus $out/share/
    ln -s ${highscore-mupen64plus-core}/lib/*.so* $out/lib/
    ln -s ${highscore-mupen64plus-rsp-hle}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
    ln -s ${gliden64}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
    ln -s ${highscore-mupen64plus-rsp-parallel}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
    ln -s ${highscore-mupen64plus-video-parallel}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
  '';

  meta = {
    description = "Port of Mupen64Plus to Highscore";
    homepage = "https://github.com/highscore-emu/mupen64plus-highscore";
    license = lib.licenses.gpl2Plus;
    inherit (libhighscore.meta) maintainers;
    inherit (highscore-mupen64plus-core.meta) platforms;
  };
})
