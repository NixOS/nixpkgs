{
  lib,
  stdenv,
  fetchFromGitHub,
  testers,
  copyPkgconfigItems,
  makePkgconfigItem,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "stb";
  version = "0-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "nothings";
    repo = "stb";
    rev = "21866938dc8288aec83f31bb02e655a0d3847cd7";
    hash = "sha256-M6vqFKPF58KoQwroSbJUJ+2acjCyx7Fv3TtUmy+imtI=";
  };

  nativeBuildInputs = [ copyPkgconfigItems ];

  pkgconfigItems = [
    (makePkgconfigItem rec {
      name = "stb";
      version = "1";
      cflags = [ "-I${variables.includedir}/stb" ];
      variables = rec {
        prefix = "${placeholder "out"}";
        includedir = "${prefix}/include";
      };
      inherit (finalAttrs.meta) description;
    })
  ];

  dontBuild = true;

  strictDeps = true;
  __structuredAttrs = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/include/stb
    cp *.h $out/include/stb/
    cp *.c $out/include/stb/
    runHook postInstall
  '';

  passthru = {
    updateScript = unstableGitUpdater { };
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  meta = {
    description = "Single-file public domain libraries for C/C++";
    homepage = "https://github.com/nothings/stb";
    license =
      with lib.licenses;
      OR [
        mit
        unlicense
      ];
    platforms = lib.platforms.all;
    maintainers = [ ];
    pkgConfigModules = [ "stb" ];
  };
})
