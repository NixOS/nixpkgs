{
  lib,
  wine64Packages,
  fetchFromGitHub,
  gitMinimal,
  sources ? lib.importJSON ./sources.json,
  configureFlags ? import ./configure-flags.nix,
}:

let
  kombuchaPatches = fetchFromGitHub {
    owner = "vinegarhq";
    repo = "kombucha";
    tag = sources.kombucha.version;
    inherit (sources.kombucha) hash;
  };

  wine = wine64Packages.unstable.override {
    embedInstallers = true;
    alsaSupport = false;
  };
in
wine.overrideAttrs (
  finalAttrs: oldAttrs: {
    pname = "kombucha";
    inherit (sources.kombucha) version;

    src = fetchFromGitHub {
      owner = "wine-mirror";
      repo = "wine";
      inherit (sources.wine) rev hash;
    };

    __structuredAttrs = true;

    nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [
      gitMinimal
    ];

    configureFlags = lib.remove "--enable-win64" oldAttrs.configureFlags ++ configureFlags;

    # Smart way to do the patches instead of needing to update them manually
    postPatch = (oldAttrs.postPatch or "") + ''
      git apply ${kombuchaPatches}/patches/*.patch
    '';

    passthru = {
      inherit kombuchaPatches;
      wineRev = sources.wine.rev;
      inherit (oldAttrs.passthru) pkgArches;

      updateScript = ./update.sh;
    };

    meta = {
      description = "Customized Wine builds for running Roblox Studio";
      homepage = "https://github.com/vinegarhq/kombucha";
      changelog = "https://github.com/vinegarhq/kombucha/releases/tag/${finalAttrs.version}";
      license = lib.licenses.lgpl21Plus;
      inherit (oldAttrs.meta) sourceProvenance;
      mainProgram = "wine";
      maintainers = with lib.maintainers; [
        HeitorAugustoLN
        jerryx77
      ];
      platforms = [ "x86_64-linux" ];
    };
  }
)
