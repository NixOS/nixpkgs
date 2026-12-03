{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libGL,
  libhighscore,
  mupen64plus,

  # Emulation mode: Performance
  gliden64,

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
    mupen64plus
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  postInstall = ''
    mkdir -p $out/lib/mupen64plus $out/share
    ln -s ${mupen64plus}/share/mupen64plus $out/share/
    ln -sf ${mupen64plus}/lib/*.so* $out/lib/
    ln -sf ${mupen64plus}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
    ln -sf ${gliden64}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
    ln -sf ${highscore-mupen64plus-rsp-parallel}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
    ln -sf ${highscore-mupen64plus-video-parallel}/lib/mupen64plus/*.so* $out/lib/mupen64plus/
  '';

  meta = {
    description = "Port of Mupen64Plus to Highscore";
    homepage = "https://github.com/highscore-emu/mupen64plus-highscore";
    license = lib.licenses.gpl2Plus;
    inherit (libhighscore.meta) maintainers;
    inherit (mupen64plus.meta) platforms broken;
  };
})
