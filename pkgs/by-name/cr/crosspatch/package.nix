{
  buildDotnetModule,
  copyDesktopItems,
  fetchFromGitHub,
  lib,
  dotnetCorePackages,
  makeDesktopItem,
  makeWrapper,
  python3,
  stdenv,
}:
let
  name = "crosspatch";
  version = "0-unstable-2026-07-31";

  src = fetchFromGitHub {
    owner = "nockcs";
    repo = "CrossPatch";
    hash = "sha256-ZOWj2BQXXzDexTg24MbCeZtzFGTfV1KaWjuufZGRbjo=";
    rev = "1e70e1e381f127844f75b1a459cf875220c12b1e";
  };

  python = python3.withPackages (ps: [
    ps.patool
    ps.py7zr
    ps.pyqtdarktheme
    ps.pyside6
    ps.rarfile
    ps.requests
  ]);

  parser = buildDotnetModule rec {
    inherit version src;
    pname = "crosspatch-parser";
    sourceRoot = "${src.name}/tools/CrossPatchParser";
    nugetDeps = ./deps.json;
    patchPhase = ''
      substituteInPlace CrossPatchParser.csproj \
        --replace-fail net8.0 net10.0
    '';
    dotnet-sdk = dotnetCorePackages.sdk_10_0;
    dotnet-runtime = dotnetCorePackages.runtime_10_0;
    meta.mainProgram = "CrossPatchParser";
  };
in
stdenv.mkDerivation {
  inherit version src;
  pname = name;
  buildInputs = [ makeWrapper ];
  nativeBuildInputs = [ copyDesktopItems ];

  postPatch = ''
    mkdir "$out"
    cp -r "$src/src" "$out/src"
    substituteInPlace "$out/src/PakInspector.py" --replace 'possible_paths = _possible_parser_paths()' 'possible_paths = ["${lib.getExe parser}"]'
  '';

  buildPhase = ''
    runHook preBuild
    mkdir -p "$out/bin"
    makeWrapper "${lib.getExe python}" "$out/bin/crosspatch" --add-flag "$out/src/CrossPatch.py"
    runHook postBuild
  '';

  desktopItems = lib.singleton (makeDesktopItem {
    inherit name;
    desktopName = "CrossPatch";
    exec = "crosspatch";
  });

  meta = {
    mainProgram = "crosspatch";
    description = "A mod Manager for Sonic Racing: CrossWorlds";
    homepage = "https://github.com/nockcs/CrossPatch";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ luna-the-tuna ];
  };
}
