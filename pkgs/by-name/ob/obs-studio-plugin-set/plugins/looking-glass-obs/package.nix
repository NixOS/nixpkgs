{
  lib,
  stdenv,
  cmake,
  libbfd,
  SDL2,
  libGL,
  obs-studio,
  looking-glass-client,
}:

stdenv.mkDerivation {
  pname = "looking-glass-obs";
  inherit (looking-glass-client) version;

  strictDeps = true;
  __structuredAttrs = true;

  inherit (looking-glass-client) src;

  sourceRoot = "${looking-glass-client.src.name}/obs";

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    obs-studio
    libbfd
    SDL2
    libGL
  ];

  env.NIX_CFLAGS_COMPILE = "-mavx";

  installPhase = ''
    mkdir -p $out/lib/obs-plugins/
    mv liblooking-glass-obs.so $out/lib/obs-plugins/
  '';

  meta = {
    description = "Plugin for OBS Studio for efficient capturing of looking-glass";
    homepage = "https://looking-glass.io/docs/stable/obs/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ babbaj ];
    # Hard coded x86_64 support
    platforms = [ "x86_64-linux" ];
  };
}
