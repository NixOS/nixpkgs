{
  # Deps
  lib,
  stdenv,
  retroarch-bare,
  unstableGitUpdater,
  writeShellScriptBin,
  zlib,
}:

lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;

  excludeDrvArgNames = [
    "core"
    "extraBuildInputs"
    "extraNativeBuildInputs"
    "libretroCore"
    "normalizeCore"
  ];

  extendDrvArgs =
    finalAttrs:
    {
      core,
      enableParallelBuilding ? true,
      extraBuildInputs ? [ ],
      extraNativeBuildInputs ? [ ],
      makeFlags ? [ ],
      makefile ? "Makefile.libretro",
      meta ? { },
      passthru ? { },
      strictDeps ? true,
      ## Location of resulting RetroArch core on $out
      libretroCore ? "/lib/retroarch/cores",
      ## The core filename is derived from the core name
      ## Setting `normalizeCore` to `true` will convert `-` to `_` on the core filename
      normalizeCore ? true,
      ...
    }:
    let
      d2u = if normalizeCore then (lib.replaceStrings [ "-" ] [ "_" ]) else (x: x);
      coreDir = placeholder "out" + libretroCore;
      coreFilename = "${d2u core}_libretro${stdenv.hostPlatform.extensions.sharedLibrary}";
    in
    {
      pname = "libretro-${core}";

      buildInputs = [ zlib ] ++ extraBuildInputs;
      nativeBuildInputs = extraNativeBuildInputs;

      inherit
        enableParallelBuilding
        makefile
        strictDeps
        ;

      makeFlags = [
        "platform=${
          {
            linux = "unix";
            darwin = "osx";
            windows = "win";
          }
          .${stdenv.hostPlatform.parsed.kernel.name} or stdenv.hostPlatform.parsed.kernel.name
        }"
        "ARCH=${
          {
            armv7l = "arm";
            armv6l = "arm";
            aarch64 = "arm64";
            i686 = "x86";
          }
          .${stdenv.hostPlatform.parsed.cpu.name} or stdenv.hostPlatform.parsed.cpu.name
        }"
      ]
      ++ makeFlags;

      installPhase = ''
        runHook preInstall

        install -Dt ${coreDir} ${coreFilename}

        runHook postInstall
      '';

      passthru = {
        inherit core libretroCore;
        # Launches only this core. Kept out of the core itself, so that it does
        # not rebuild with every retroarch-bare update
        standalone = writeShellScriptBin "retroarch-${core}" ''
          exec ${lib.getExe retroarch-bare} -L ${finalAttrs.finalPackage}${libretroCore}/${coreFilename} "$@"
        '';
        # libretro repos sometimes has a fake tag like "Current", ignore
        # it by setting hardcodeZeroVersion
        updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };
      }
      // passthru;

      meta = {
        inherit (retroarch-bare.meta) platforms;
        teams = [ lib.teams.libretro ];
      }
      // meta;
    };
}
