{
  lib,
  stdenvNoCC,
  desktopToDarwinBundle,
  libretro,
  ludo,
  ludo-unwrapped,
  makeBinaryWrapper,
  cores ? [ ],
}:

stdenvNoCC.mkDerivation {
  pname = "ludo";
  inherit (ludo-unwrapped) version;

  __structuredAttrs = true;
  strictDeps = true;

  dontUnpack = true;

  nativeBuildInputs = [
    makeBinaryWrapper
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/ludo $out/share
    ln -s ${ludo-unwrapped}/share/{applications,icons} $out/share
    ${lib.concatMapStringsSep "\n" (core: "ln -s ${core}${core.libretroCore}/* $out/lib/ludo") cores}

    makeWrapper ${lib.getExe ludo-unwrapped} $out/bin/ludo \
      --set-default LUDO_ASSETS_DIR ${ludo-unwrapped}/share/ludo/assets \
      --set-default LUDO_CORES_DIR $out/lib/ludo \
      --set-default LUDO_DATABASE_DIR ${ludo-unwrapped}/share/ludo/database

    runHook postInstall
  '';

  passthru = {
    inherit cores;
    unwrapped = ludo-unwrapped;
    # Example: ludo.withCores (cores: [ cores.mgba cores.snes9x ])
    # The cores' RetroArch launchers are of no use here
    withCores =
      selectCores:
      ludo.override {
        cores = map (core: core.overrideAttrs { includeRetroArch = false; }) (selectCores libretro);
      };
  };

  meta = {
    inherit (ludo-unwrapped.meta)
      changelog
      description
      homepage
      license
      mainProgram
      teams
      platforms
      ;
  };
}
