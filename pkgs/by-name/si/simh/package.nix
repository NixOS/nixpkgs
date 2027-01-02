{
  lib,
  stdenv,
  fetchzip,
  SDL2,
  SDL2_ttf,
  libpcap,
  vde2,
  pcre2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "simh";
  version = "3.12-5";

  src = fetchzip {
    url = "https://simh.trailing-edge.com/sources/simhv${
      lib.replaceStrings [ "." ] [ "" ] finalAttrs.version
    }.zip";
    hash = "sha256-Ack+Zj5H6Dc9OOqYtdk0pR449BiVuofrkD1B6ShHUnA=";
  };

  buildInputs = [
    SDL2
    SDL2_ttf
    libpcap
    vde2
    pcre2
  ];

  dontConfigure = true;

  # Workaround to build against upstream gcc-10 and clang-11.
  # Can be removed when next release contains
  #    https://github.com/simh/simh/issues/794
  env.NIX_CFLAGS_COMPILE = toString [
    "-fcommon"
    # PDP11/pdp11_ch.c passes uint8 ** where const uint8 ** is expected
    "-Wno-error=incompatible-pointer-types"
  ];

  env.NIX_LDFLAGS = toString [
    "-lm"
    "-lpcap"
  ];

  makeFlags = [
    "GCC=${stdenv.cc.targetPrefix}cc"
    "CC_STD=-std=c99"
  ];

  preInstall = ''
    install -d ${placeholder "out"}/bin
    install -d ${placeholder "out"}/share/simh
  '';

  installPhase = ''
    runHook preInstall
    for i in BIN/*; do
      [ -f "$i" ] && install -D $i ${placeholder "out"}/bin
    done
    for i in VAX/*bin; do
      install -D $i ${placeholder "out"}/share/simh
    done
    runHook postInstall
  '';

  postInstall = ''
    (cd $out/bin; for i in *; do ln -s $i simh-$i; done)
  '';

  meta = {
    homepage = "http://simh.trailing-edge.com/";
    description = "Collection of simulators of historic hardware";
    longDescription = ''
      SimH (History Simulator) is a collection of simulators for historically
      significant or just plain interesting computer hardware and software from
      the past. The goal of the project is to create highly portable system
      simulators and to publish them as freeware on the Internet, with freely
      available copies of significant or representative software.
    '';
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.unix;
  };
})
# TODO: install documentation
