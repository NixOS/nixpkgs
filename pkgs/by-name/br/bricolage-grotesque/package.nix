{
  fetchFromGitHub,
  gftools,
  installFonts,
  lib,
  ninja,
  nix-update-script,
  python3,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bricolage-grotesque";
  version = "0-unstable-2023-07-19";
  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "ateliertriay";
    repo = "bricolage";
    rev = "84745e5b96261ae5f8c6c856e262fe78d1d6efdd";
    hash = "sha256-K79ojosZqVg3S9cfBzI3d7ny+90cLCJq7W4XNotsP14=";
  };

  postPatch = ''
    # remove prebuilt fonts
    rm -r fonts

    # we use a custom buildPhase and let installFonts handle the installPhase
    rm Makefile
  '';

  nativeBuildInputs = [
    gftools
    installFonts
    ninja
  ];

  dontUseNinjaBuild = true;
  dontUseNinjaInstall = true;

  buildPhase = ''
    runHook preBuild
    gftools builder sources/config.yaml
    runHook postBuild
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Expressive variable font with weight, width and optical size axis";
    homepage = "https://github.com/ateliertriay/bricolage";
    license = lib.licenses.ofl;
    maintainers = [ lib.maintainers.dotlambda ];
    platforms = lib.platforms.all;
  };
})
