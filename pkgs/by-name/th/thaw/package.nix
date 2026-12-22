{
  lib,
  stdenvNoCC,
  unzip,
  fetchurl,
  nix-update-script,
  majorVersion ? "3",
}:
let
  release =
    {
      "2" = {
        version = "2.1.0";
        hash = "sha256-I/6FDda24/girwCi2nbG1GE1wvqKDe746PoJ0e/T7sE=";
        requirements = "Thaw 2.1 requires macOS 26.";
      };
      "3" = {
        version = "3.0.1";
        hash = "sha256-YYEQwczkUIVE0lmaThbInic4BOqRLssqUyHwaUWfzHs=";
        requirements = ''
          Thaw 3 requires macOS 27 and works best on macOS 27.2 or later.
          On macOS 26, use thaw_2.
        '';
      };
    }
    .${majorVersion};
in

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "thaw";
  inherit (release) version;

  src = fetchurl {
    url = "https://github.com/thaw-app/Thaw/releases/download/${finalAttrs.version}/Thaw_${finalAttrs.version}.zip";
    inherit (release) hash;
  };

  __structuredAttrs = true;
  strictDeps = true;
  sourceRoot = ".";

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications"
    cp -r Thaw.app "$out/Applications"
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=^(${majorVersion}\\.[0-9]+\\.[0-9]+)$" ];
  };

  meta = {
    description = "Open source menu bar manager for macOS";
    longDescription = finalAttrs.meta.description + "\n\n" + release.requirements;
    homepage = "https://github.com/thaw-app/Thaw";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ Br1ght0ne ];
    platforms = lib.platforms.darwin;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
