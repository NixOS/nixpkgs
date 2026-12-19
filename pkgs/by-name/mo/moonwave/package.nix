{
  lib,
  buildNpmPackage,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  nodejs,
  git,
}:

buildNpmPackage (finalAttrs: {
  pname = "moonwave";
  version = "1.4.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "evaera";
    repo = "moonwave";
    tag = "v${finalAttrs.version}";
    hash = "sha256-aaNNHvvoJ3SKIiT48iJ7aNdBiNadpM/aOBjyiitjJzQ=";
  };

  sourceRoot = "${finalAttrs.src.name}/cli";

  npmDepsHash = "sha256-i8AWDjrSMIMaHRM7nDiQwf703M1i0BZepRE3Occ5i8g=";
  npmBuildScript = "tsc";

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  # Fix for moonwave copied templates from nix store being read-only due to nature of nix
  patches = [ ./nix-runtime-paths-and-permissions.patch ];

  postFixup = ''
    wrapProgram "$out/bin/moonwave" \
      --set MOONWAVE_EXTRACTOR_PATH "${lib.getExe finalAttrs.passthru.extractor}" \
      --prefix PATH : ${
        lib.makeBinPath [
          nodejs
          git
        ]
      }
  '';

  passthru.extractor = rustPlatform.buildRustPackage {
    pname = "moonwave-extractor";
    inherit (finalAttrs) version src;
    __structuredAttrs = true;

    sourceRoot = "${finalAttrs.src.name}/extractor";

    cargoHash = "sha256-AX6otL0rJKlHWSz0hEtw/7Oy1rfywqHuZRaPx5jX/TA=";

    meta = {
      description = "Extractor for moonwave to extract documentation from Lua source comments";
      license = lib.licenses.mpl20;
      mainProgram = "moonwave-extractor";
    };
  };

  meta = {
    description = "Generate documentation from comments in Lua source code";
    # Source repo has two different licenses, mpl20 and mit.
    license = [
      lib.licenses.mpl20
      lib.licenses.mit
    ];
    homepage = "https://eryn.io/moonwave/";
    changelog = "https://github.com/evaera/moonwave/releases/tag/${finalAttrs.src.tag}";
    mainProgram = "moonwave";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    maintainers = with lib.maintainers; [ jerryx77 ];
  };
})
